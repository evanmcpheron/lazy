"""Offline UI smoke test. Requires Neovim, Git and Python with pynvim."""
import argparse
import os
import shutil
import subprocess
import tempfile
import time
from pathlib import Path

import pynvim

SOURCE = Path(__file__).resolve().parents[1]


def wait(title, predicate, timeout=12):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        value = predicate()
        if value:
            print("PASS", title, flush=True)
            return value
        time.sleep(0.04)
    raise AssertionError("Timed out: " + title)


def screen(nvim):
    nvim.command("redraw!")
    return nvim.exec_lua("""
        local rows = {}
        for row = 1, vim.o.lines do
          local cells = {}
          for col = 1, vim.o.columns do cells[#cells+1] = vim.fn.screenstring(row, col) end
          rows[row] = table.concat(cells):gsub("%s+$", "")
        end
        return table.concat(rows, "\\n")
    """)


def scenario(base, mode, screenshot_dir):
    fallback = mode == "fallback"
    repo = mode == "repo"
    base = base / mode
    base.mkdir()
    sub = base / ("repo with spaces" if repo else "plain non-git")
    sub.mkdir()
    project = sub / "nested package"
    project.mkdir()
    (project / "package.json").write_text("{}\n")
    (project / "alpha.txt").write_text("original content\n")
    (project / "beta file.txt").write_text("in the configured scope\nneedleForPicker\n")
    (project / ".gitignore").write_text("generated.txt\n")
    (project / "generated.txt").write_text("ignored\n")
    modules = project / "node_modules"
    modules.mkdir()
    (modules / "unwanted.txt").write_text("needleForPicker\n")
    (sub / "outer.txt").write_text("outer scope\n")
    git = shutil.which("git")
    if repo:
        for args in (["init", "-q"], ["add", "."], ["-c", "user.name=Smoke", "-c", "user.email=smoke@localhost",
                        "-c", "commit.gpgsign=false", "commit", "-qm", "Fixture"]):
            subprocess.run([git, *args], cwd=sub, check=True, capture_output=True)
        (project / "alpha.txt").write_text("changed content\n")

    executable = shutil.which("nvim")
    profile = base / ("fallback profile" if fallback else "normal profile")
    conf = profile / "config" / "nvim"
    conf.parent.mkdir(parents=True)
    if os.name == "nt":
        shutil.copytree(SOURCE, conf)
    else:
        conf.symlink_to(SOURCE, target_is_directory=True)
    env = os.environ.copy()
    for key in ("VIMINIT", "EXINIT", "VIM", "VIMRUNTIME", "LUA_PATH", "LUA_CPATH", "NVIM_LISTEN_ADDRESS"):
        env.pop(key, None)
    for key in ("DATA", "CONFIG", "CACHE", "STATE"):
        env["XDG_" + key + "_HOME"] = str(profile / key.lower())
    env["XDG_DATA_DIRS"] = env["XDG_CONFIG_DIRS"] = str(profile / "empty")
    env["NVIM_APPNAME"] = "nvim"
    env["NVIM_WORK_ICONS"] = "text"
    if not repo:
        # Preserve ordinary tools, remove rg/fd even when they live beside git/nvim.
        if os.name == "nt":
            bin_dir = profile / "bin"
            bin_dir.mkdir()
            if not fallback:
                shutil.copy2(shutil.which("rg"), bin_dir / "rg.exe")
            env["PATH"] = os.pathsep.join([str(bin_dir), str(Path(os.environ["SystemRoot"]) / "System32")])
        else:
            bin_dir = profile / "bin"
            bin_dir.mkdir()
            for name in ["sh", "git", "uname", "node"] + ([] if fallback else ["rg"]):
                if path := shutil.which(name):
                    (bin_dir / name).symlink_to(path)
            env["PATH"] = str(bin_dir)

    old_env = dict(os.environ)
    old_cwd = Path.cwd()
    os.chdir(sub)
    os.environ.clear()
    os.environ.update(env)
    try:
        nvim = pynvim.attach("child", argv=[executable, "--embed", "-i", "NONE"])
    finally:
        os.chdir(old_cwd)
        os.environ.clear()
        os.environ.update(old_env)

    lua = nvim.exec_lua
    current = lambda: Path(lua("return vim.api.nvim_buf_get_name(0)"))
    keys = nvim.input

    def items(source):
        return lua("""local p=Snacks.picker.get({source=...})[1]
            local names={}
            if p then for _,i in ipairs(p:items()) do names[#names+1]=i.file or i.text end end
            return names""", source)

    def pick_file(key, source, query, name):
        keys(key)
        wait(source + " opens via " + key, lambda: lua("return vim.bo.ft == 'snacks_picker_input' and vim.fn.mode() == 'i'"))
        keys(query)
        wait(query + " selected", lambda: lua("""local p=Snacks.picker.get({source=...})[1]
            local i=p and p:current()
            return i and vim.fs.basename(i.file or '') or ''""", source) == name)
        keys("<CR>")
        wait("focused file " + name, lambda: current().name == name)

    def snapshot(name):
        grid = screen(nvim)
        if screenshot_dir:
            (screenshot_dir / (mode + "-" + name + ".txt")).write_text(grid, encoding="utf-8")
        return grid

    try:
        nvim.ui_attach(120, 40, rgb=True)
        wait("cold dashboard", lambda: lua("return vim.bo.ft") == "snacks_dashboard")
        assert Path(lua("return vim.fn.stdpath('config')")) == conf
        assert Path(lua("return vim.env.MYVIMRC")).resolve() == (conf / "init.lua").resolve()
        assert "Find file" in snapshot("dashboard")
        assert lua("return vim.g.colors_name") == "tokyonight-moon"
        if fallback:
            assert not lua("return vim.fn.executable('rg') + vim.fn.executable('fd') + vim.fn.executable('fdfind')")
        elif mode == "rg-only":
            assert lua("return vim.fn.executable('rg') == 1 and vim.fn.executable('fd') + vim.fn.executable('fdfind') == 0")
        pick_file("f", "files", "alpha", "alpha.txt")
        keys(" ff")
        wait("root filename picker contains nested files", lambda: "alpha.txt" in items("files"))
        names = items("files")
        assert all("node_modules" not in name and "outer.txt" not in name for name in names), names
        assert ("generated.txt" in names) == fallback, names
        wait("filename input focused", lambda: lua("return vim.bo.ft == 'snacks_picker_input' and vim.fn.mode() == 'i'"))
        keys("<C-c>")
        wait("picker closes", lambda: current().name == "alpha.txt")
        pick_file(" fF", "files", "outer.txt", "outer.txt")
        pick_file("  ", "files", "alpha", "alpha.txt")
        keys(" e")
        wait("project explorer", lambda: lua("return vim.bo.ft") == "snacks_picker_list")
        wait("explorer directory expanded", lambda: any(Path(f).name == "beta file.txt" for f in items("explorer")))
        if repo:
            keys("a")
            wait("explorer create prompt", lambda: lua("return vim.bo.ft == 'snacks_input' and vim.fn.mode() == 'i'"))
            keys("new file.txt<CR>")
            wait("explorer creates file", lambda: (project / "new file.txt").is_file())
            wait("explorer selects new file", lambda: lua("local p=Snacks.picker.get({source='explorer'})[1]; return p:current() and vim.fs.basename(p:current().file)") == "new file.txt")
            keys("r")
            wait("explorer rename prompt", lambda: lua("return vim.bo.ft == 'snacks_input' and vim.fn.mode() == 'i'"))
            keys("<End><C-u>nested package/renamed file.txt<CR>")
            wait("explorer renames file", lambda: (project / "renamed file.txt").is_file() and not (project / "new file.txt").exists())
            keys("gg")
            time.sleep(0.08)
        for _ in range(20):
            if lua("return vim.fs.basename(Snacks.picker.get({source='explorer'})[1]:current().file)") == "beta file.txt":
                break
            keys("j")
            time.sleep(0.05)
        keys("<CR>")
        wait("explorer opens selected file in editing window", lambda: current().name == "beta file.txt")
        grid = snapshot("editor")
        assert "beta file.txt" in grid and "alpha.txt" in grid, grid
        assert lua("return vim.o.showtabline") == 2
        assert "lualine" in lua("return vim.o.statusline")
        keys(" e")
        wait("explorer toggles closed", lambda: not lua("return #Snacks.picker.get({source='explorer'}) > 0"))
        keys(" /")
        wait("grep input", lambda: lua("return vim.bo.ft") == "snacks_picker_input")
        keys("needleForPicker")
        wait("grep matches known text", lambda: any(Path(f).name == "beta file.txt" for f in items("grep")))
        assert all("node_modules" not in f for f in items("grep")), items("grep")
        keys("<CR>")
        wait("grep jumps to matching line", lambda: current().name == "beta file.txt" and nvim.current.window.cursor[0] == 2)
        pick_file(" fb", "buffers", "alpha.txt", "alpha.txt")
        if repo:
            wait("Gitsigns attached", lambda: lua("return vim.b.gitsigns_status_dict and vim.b.gitsigns_status_dict.changed == 1"))
            keys(" ghp")
            wait("Git hunk preview", lambda: "original content" in screen(nvim) and "changed content" in screen(nvim))
            snapshot("hunk")
            keys("<Esc>")
        keys(" ")
        wait("WhichKey groups rendered", lambda: "file / find" in screen(nvim))
        snapshot("key-hints")
        keys("<Esc>")
        nvim.command("lua vim.notify('ui smoke notification')")
        wait("notification rendered", lambda: "ui smoke notification" in screen(nvim))
        assert lua("return require('noice.config').is_running()")
        keys(":echo")
        wait("Noice command line with NUI", lambda: "echo" in screen(nvim) and lua("return package.loaded['nui.popup'] ~= nil"))
        keys("<Esc>")
        wait("command line closes", lambda: lua("return vim.fn.mode()") == "n")
        if repo:
            nvim.command("echomsg 'Retained smoke message'")
            keys(" snt")
            wait("Noice history picker", lambda: lua("return vim.bo.ft == 'snacks_picker_input' and vim.fn.mode() == 'i'") and
                 any("Retained smoke message" in msg for msg in items("noice")))
            keys("<C-c>")
            wait("leave message picker", lambda: current().name == "alpha.txt")
            assert "snacks.statuscolumn" in lua("return vim.o.statuscolumn")
            nvim.command("colorscheme catppuccin-mocha")
            assert lua("return vim.g.colors_name") == "catppuccin-mocha"
            nvim.command("colorscheme tokyonight")
            assert lua("return vim.g.colors_name") == "tokyonight-moon"
            print("PASS alternative theme")
        assert lua("return require('mini.icons').get('file','example.lua')") != ""
        assert lua("return vim.tbl_isempty(vim.tbl_filter(function(k) return k=='lazy' or k:match('^lazy%.') or k=='lazyvim' or k:match('^lazyvim%.') end,vim.tbl_keys(package.loaded)))")
        errors = lua("return vim.tbl_map(function(n) return n.msg end, vim.tbl_filter(function(n) return n.level=='error' end,Snacks.notifier.get_history()))")
        assert not errors, errors
        print("PASS", mode)
    except Exception:
        print(screen(nvim), flush=True)
        print(nvim.command_output("messages"), flush=True)
        print(lua("return Snacks and vim.tbl_map(function(n) return n.msg end, Snacks.notifier.get_history())"), flush=True)
        raise
    finally:
        try:
            nvim.command("qa!")
        except (EOFError, OSError):
            pass
        nvim.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--screens", type=Path, help="save UTF-8 captures of the attached UI")
    args = parser.parse_args()
    if args.screens:
        args.screens.mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory(prefix="Neovim UI ") as tmp:
        for mode in ("repo", "rg-only", "fallback"):
            scenario(Path(tmp), mode, args.screens)
