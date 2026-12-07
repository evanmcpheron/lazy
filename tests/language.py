"""Embedded UI acceptance test. Requires Python 3, pynvim and configured editor tools."""
import os
import shutil
import tempfile
import sys
import time
from pathlib import Path

import pynvim

CONFIG = Path(__file__).resolve().parents[1]


def wait(check, label, seconds=15):
    deadline = time.monotonic() + seconds
    while time.monotonic() < deadline:
        result = check()
        if result:
            return result
        time.sleep(0.07)
    raise AssertionError("Timed out: " + label)


def run(folder):
    profile = folder / "config" / "nvim"
    shutil.copytree(CONFIG, profile)
    for var in ("HOME", "XDG_DATA_HOME", "XDG_STATE_HOME", "XDG_CACHE_HOME", "XDG_CONFIG_DIRS", "XDG_DATA_DIRS"):
        location = folder / var.lower()
        location.mkdir()
        os.environ[var] = str(location)
    os.environ.update(XDG_CONFIG_HOME=str(profile.parent), NVIM_APPNAME="nvim")
    for var in ("VIMINIT", "EXINIT", "MYVIMRC", "VIM", "VIMRUNTIME", "NODE_PATH", "NODE_OPTIONS", "LUA_PATH", "LUA_CPATH", "NVIM_WORK_MASON"):
        os.environ.pop(var, None)
    project = folder / "projects" / "client app"
    project.mkdir(parents=True)
    os.chdir(project.parent)
    (project.parent / ".git").mkdir()
    (project / "tsconfig.json").write_text('{"compilerOptions":{"strict":true,"jsx":"preserve","allowJs":true}}')
    # Hoisted workspace SDK with an inner tsconfig. projectInfo below proves it was loaded.
    sdk = project.parent / "node_modules" / "typescript"
    shutil.copytree(CONFIG / "vendor/vtsls/node_modules/typescript", sdk)
    (project / "catalog.ts").write_text(
        "export const catalog: { /** Inventory serial */ stellarBeacon: number } = { stellarBeacon: 7 };\n"
        "export function lookup(serial: number): string { return String(serial); }\n")
    consumer = project / "view.tsx"
    consumer.write_text('import { catalog, lookup } from "./catalog";\nconst bad: number = "wrong";\nlookup(7);\n')
    n = pynvim.attach("child", argv=["nvim", "--embed"])
    n.ui_attach(110, 34, rgb=True)
    lua = n.exec_lua

    def edit(path):
        lua("vim.cmd.edit({args={...},bang=true})", str(path))

    def key(keys):
        n.input(keys)

    def client(name):
        def attached():
            return lua("local c=vim.lsp.get_clients({name=...,bufnr=0})[1]; return c and c.initialized and c.root_dir", name)
        root = Path(wait(attached, name + " attach")).resolve()
        print(name, root, flush=True)
        return root

    def request(method, params):
        return lua("""
          local response,err=vim.lsp.get_clients({bufnr=0})[1]:request_sync(...);
          assert(response,err); assert(not response.err,vim.inspect(response.err)); return response.result
        """, method, params, 10000, 0)

    def item(label, source_id):
        return lua("""
          local label,id=...; local cmp=require('blink.cmp')
          if not cmp.is_menu_visible() then return end
          for i,item in ipairs(cmp.get_items()) do
            if item.label==label and item.source_id==id then return i end
          end
        """, label, source_id)

    def choose(label, source):
        index = wait(lambda: item(label, source), label + " from " + source)
        for _ in range(index + 2):
            selected = lua("local i=require('blink.cmp').get_selected_item();return i and {i.label,i.source_id}")
            if selected == [label, source]:
                return
            key("<C-n>")
        raise AssertionError("Could not select " + label)

    try:
        wait(lambda: lua("return vim.v.vim_did_enter==1"), "startup")
        assert Path(n.funcs.stdpath("config")).resolve() == profile.resolve()
        lua("vim.lsp.set_log_level('debug')")
        edit(consumer)
        print("Loaded:", lua("return {vim.env.MYVIMRC,vim.bo.filetype,vim.fn.exepath('node'),vim.lsp.is_enabled('vtsls'),vim.v.errmsg}"),flush=True)
        assert client("vtsls") == project.resolve()
        wait(lambda: lua("for _,d in ipairs(vim.diagnostic.get(0)) do if tonumber(d.code)==2322 then return true end end"),
             "TS2322 diagnostic")
        document = {"uri": consumer.as_uri()}
        info = request("workspace/executeCommand", {"command": "typescript.tsserverRequest", "arguments": [
            "projectInfo", {"file": str(consumer), "needFileNameList": True}]})
        assert Path(info["body"]["configFileName"]).resolve() == (project / "tsconfig.json").resolve()
        assert any(Path(f).resolve().is_relative_to(sdk.resolve()) for f in info["body"]["fileNames"]), info
        if sys.platform.startswith("linux"):
            # Inspect only this embedded editor and its descendant processes.
            todo = [str(n.funcs.getpid())]
            workers = []
            while todo:
                pid = todo.pop()
                proc = Path("/proc") / pid
                try:
                    todo.extend((proc / "task" / pid / "children").read_text().split())
                    argv = (proc / "cmdline").read_bytes().decode().split("\0")
                except FileNotFoundError:
                    continue
                if str(sdk / "lib" / "tsserver.js") in argv:
                    workers.append(argv)
            assert workers, "No workspace tsserver workers"
            for argv in workers:
                assert "--disableAutomaticTypingAcquisition" in argv, argv
        print("Workspace SDK, disabled automatic acquisition, tsconfig and TS2322 confirmed", flush=True)
        assert "stellarBeacon" not in "\n".join(n.current.buffer[:])
        key("Gocatalog.")
        choose("stellarBeacon", "lsp")
        wait(lambda: lua("return require('blink.cmp').is_documentation_visible()"), "completion documentation")
        key("<CR>")
        wait(lambda: "catalog.stellarBeacon" in n.current.buffer[:], "accepted LSP property")
        key("<Esc>")
        print("Automatic Blink LSP menu, documentation and Enter insertion passed", flush=True)
        prop = {"textDocument": document, "position": {"line": 3, "character": 10}}
        assert request("textDocument/hover", prop)["contents"]
        call = {"textDocument": document, "position": {"line": 2, "character": 7}}
        assert request("textDocument/signatureHelp", call)["signatures"]
        assert len(request("textDocument/references", dict(prop, context={"includeDeclaration": True}))) >= 2
        code_action = request("textDocument/codeAction", {"textDocument": document,
            "range": {"start": {"line": 0, "character": 0}, "end": {"line": 0, "character": 5}},
            "context": {"diagnostics": [], "only": ["source.organizeImports"]}})
        assert code_action, "expected organize imports code action"
        # Jump on the imported variable, which has a single definition.
        n.current.window.cursor = (4, 2)
        key("gd")
        wait(lambda: Path(n.current.buffer.name).name == "catalog.ts", "gd across files")
        key("<C-o>")
        wait(lambda: Path(n.current.buffer.name) == consumer, "jump back to consumer")
        changes = request("textDocument/rename", dict(prop, newName="catalogueNumber"))
        lua("vim.lsp.util.apply_workspace_edit(...)", changes, "utf-16")
        for file in (consumer, project / "catalog.ts"):
            assert "catalogueNumber" in lua("return table.concat(vim.api.nvim_buf_get_lines(vim.fn.bufnr(...),0,-1,false),'\\n')", str(file))
        print("Hover, signature, references, code action, gd and two-module rename passed", flush=True)
        key("Goconst   count=1;<Esc>")
        n.command("write")
        assert "const count = 1;" in n.current.buffer[:], n.current.buffer[:]
        js = project / "snippet.js"
        js.touch()
        edit(js)
        key("iapm")
        choose("apm", "snippets")
        key("<CR>")
        wait(lambda: lua("return vim.snippet.active()"), "snippet expansion")
        key("<Tab>")
        wait(lambda: lua("return vim.fn.expand('<cword>')=='value'"), "second snippet stop")
        key("<S-Tab>")
        wait(lambda: lua("return vim.fn.expand('<cword>')=='array'"), "previous snippet stop")
        key("<Esc>")
        print("TypeScript save formatting, indexed friendly snippet, Tab and Shift-Tab passed", flush=True)
        standalone = folder / "plain jsx"
        standalone.mkdir()
        jsx = standalone / "app.jsx"
        jsx.write_text("export const view = <header />;\n")
        edit(jsx)
        assert client("vtsls") == standalone.resolve()
        fallback = request("workspace/executeCommand", {"command": "typescript.tsserverRequest", "arguments": [
            "projectInfo", {"file": str(jsx), "needFileNameList": True}]})
        bundled = profile / "vendor/vtsls/node_modules/typescript"
        assert any(Path(f).resolve().is_relative_to(bundled) for f in fallback["body"]["fileNames"])
        assert lua("return #vim.lsp.get_clients({bufnr=0})")==1
        print("Plain JSX uses file directory and bundled TypeScript SDK", flush=True)
        luafile = profile / "lua/config/probe.lua"
        luafile.write_text("local   number=1\n")
        edit(luafile)
        assert client("lua_ls") == profile.resolve()
        key("Govim.api.nvim_get_current_b")
        def lua_api_completion():
            label = lua("""
              local cmp=require('blink.cmp')
              for _,v in ipairs(cmp.get_items() or {}) do
                if cmp.is_menu_visible() and v.source_id=='lsp' and v.label:gsub('%(.*$','')=='nvim_get_current_buf' then
                  return v.label
                end
              end
              if not cmp.is_menu_visible() then cmp.show() end
            """)
            return label
        print("Lua completion:", wait(lua_api_completion, "LuaLS Neovim API completion", 35), flush=True)
        assert lua("return require('conform').list_formatters_to_run(0)[1].name")=='stylua'
        key("<Esc>")
        n.command("1,$delete _")
        n.current.buffer[:] = ["local   number=1"]
        n.command("write")
        assert n.current.buffer[:] == ["local number = 1"], n.current.buffer[:]
        print("Lua Neovim API LSP completion and Lua save formatting passed", flush=True)
        sh = project / "script.sh"
        sh.write_text('#!/bin/sh\necho $1\n')
        edit(sh)
        buf = n.funcs.bufnr(str(sh))
        print("Linter:",lua("return {vim.bo.filetype,vim.fn.exepath('shellcheck'),require('lint').get_running()}"),flush=True)
        wait(lambda: lua("for _,d in ipairs(vim.diagnostic.get(...)) do if d.source=='shellcheck' and d.code==2086 then return true end end",buf), "ShellCheck SC2086")
        print("ShellCheck SC2086 via nvim-lint passed", flush=True)
    except BaseException:
        print("Messages:", n.command_output("messages"), flush=True)
        print("Buffer:", n.current.buffer.name, n.current.buffer[:10], flush=True)
        print("LSP log tail:", str(lua("local p=vim.lsp.log.get_filename();return vim.fn.filereadable(p)==1 and vim.fn.readfile(p,'',-5)"))[-2000:], flush=True)
        print("Completion menu:", lua("return vim.tbl_map(function(v) return {v.label,v.source_id} end,require('blink.cmp').get_items() or {})")[:15],flush=True)
        print("Notifications:",lua("return vim.inspect(Snacks.notifier.get_history())")[-3000:], flush=True)
        raise
    finally:
        try:
            n.command("qa!")
        except (EOFError, OSError):
            pass


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(prefix="nvim language checks ") as folder:
        run(Path(folder))
