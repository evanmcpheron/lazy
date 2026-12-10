-- This file is embedded in afterInitConfig by build.py. <leader> is Space.
local code = require("vscode")
local nx = { "n", "x" }
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.timeoutlen = 350
vim.opt.clipboard = "unnamedplus"
-- --clean disables ShaDa. Keep editor history separate from terminal Neovim.
local state_dir = vim.fn.stdpath("state") .. "/vscode"
vim.fn.mkdir(state_dir, "p")
vim.o.shadafile = state_dir .. "/main.shada"
if vim.fn.filereadable(vim.o.shadafile) == 1 then
  vim.cmd("silent! rshada")
end

local function map(keys, label, callback, modes)
  for key in keys:gmatch("%S+") do
    vim.keymap.set(modes or "n", key, callback, { desc = label, silent = true })
  end
end
local function action(keys, cmd, label, modes, args)
  map(keys, label, function()
    code.action(cmd, args and { args = args } or nil)
  end, modes)
end
local function js(keys, label, script, modes)
  map(keys, label, function()
    code.eval_async(script)
  end, modes)
end
local function toggle(keys, setting, on, off, label)
  map(keys, label, function()
    code.update_config(setting, code.get_config(setting) == on and off or on, "global")
  end)
end
local function search(keys, label, options, modes)
  action(keys, "workbench.action.findInFiles", label, modes, { options })
end

action(
  "<leader>e <leader>E <leader>fe <leader>fE",
  "workbench.files.action.focusFilesExplorer",
  "Open or focus file tree"
)
action("<leader>fF", "workbench.action.quickOpen", "Find workspace files")
action("<leader>, <leader>fb <leader>fB", "workbench.action.showAllEditorsByMostRecentlyUsed", "Open editors")
action(
  "<leader>fp <leader>qs <leader>ql <leader>qS",
  "workbench.action.openRecent",
  "Open a recent project or workspace"
)
action("<leader>fr <leader>fR", "workbench.action.quickOpen", "Quick Open with recent files first")

action("<leader>fn <leader>.", "workbench.action.files.newUntitledFile", "New untitled editor")
action("<leader>S", "workbench.action.showAllEditors", "Select an open editor, including scratch files")
action("<leader>sG", "workbench.action.findInFiles", "Find in workspace")
action("<leader>sb", "actions.find", "Find in current file")
search("<leader>sB", "Search open editors", { onlyOpenEditors = true })
map("<leader>sW", "Search for word or selection", function()
  local visual = vim.fn.mode():match("[vV\22]")
  local term = visual
      and table.concat(
        vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() }),
        "\n"
      )
    or vim.fn.expand("<cword>")
  code.action("workbench.action.findInFiles", { args = { { query = term, isRegex = false } } })
end, nx)
search("<leader>sr", "Search and replace", { replace = "", triggerSearch = false }, nx)
search(
  "<leader>st <leader>xt",
  "Search TODO annotations",
  { query = "\\b(TODO|FIX|FIXME|HACK|WARN|PERF|NOTE|TEST)\\b", isRegex = true }
)
search("<leader>sT <leader>xT", "Search TODO and FIXME", { query = "\\b(TODO|FIX|FIXME)\\b", isRegex = true })
for _, key in ipairs({ "]t", "[t" }) do
  map(key, "Jump to TODO in this buffer", function()
    vim.fn.search([[\v<(TODO|FIX|FIXME|HACK|WARN|PERF|NOTE|TEST)>]], key == "[t" and "b" or "")
  end)
end

action("H [b", "workbench.action.previousEditor", "Previous editor")
action("L ]b", "workbench.action.nextEditor", "Next editor")
action("[B", "workbench.action.moveEditorLeftInGroup", "Move tab left")
action("]B", "workbench.action.moveEditorRightInGroup", "Move tab right")
action("<leader>bb <leader>`", "workbench.action.openPreviousRecentlyUsedEditorInGroup", "Alternate editor")
action("<leader>bd <leader>bD", "workbench.action.closeActiveEditor", "Close current tab")
action("<leader>bo", "workbench.action.closeOtherEditors", "Close other tabs in group")
action("<leader>br", "workbench.action.closeEditorsToTheRight", "Close tabs to right")
action("<leader>bl", "workbench.action.closeEditorsToTheLeft", "Close tabs to left")
js(
  "<leader>bp",
  "Toggle pinned tab",
  [[
  const tab = vscode.window.tabGroups.activeTabGroup.activeTab;
  if (tab) await vscode.commands.executeCommand(tab.isPinned ? "workbench.action.unpinEditor" : "workbench.action.pinEditor");
]]
)
js(
  "<leader>bP",
  "Close unpinned tabs in group",
  [[
  const tabs = vscode.window.tabGroups.activeTabGroup.tabs.filter(tab => !tab.isPinned);
  if (tabs.length) await vscode.window.tabGroups.close(tabs);
]]
)
action("<leader>- <leader>w-", "workbench.action.splitEditorDown", "Split below")
action("<leader>| <leader>w|", "workbench.action.splitEditorRight", "Split right")
action("<leader>wd", "workbench.action.closeGroup", "Close editor group")
action("<leader>ww", "workbench.action.focusPreviousGroup", "Focus previous group in layout")
action("<leader>wm <leader>Z", "workbench.action.toggleMaximizeEditorGroup", "Maximize or restore group")
action("<leader>z", "workbench.action.toggleZenMode", "Toggle Zen Mode")
action("<leader>qq", "workbench.action.closeWindow", "Close this VS Code window")
action("<leader><Tab><Tab>", "workbench.action.newGroupRight", "New editor group on right")
action("<leader><Tab>]", "workbench.action.focusNextGroup", "Next group")
action("<leader><Tab>[", "workbench.action.focusPreviousGroup", "Previous group")
action("<leader><Tab>f", "workbench.action.focusFirstEditorGroup", "First group")
action("<leader><Tab>l", "workbench.action.focusLastEditorGroup", "Last group")
action("<leader><Tab>d", "workbench.action.closeGroup", "Close group")
action("<leader><Tab>o", "workbench.action.joinAllGroups", "Keep one group and retain open files")
action("<C-Up>", "workbench.action.increaseViewHeight", "Increase pane height")
action("<C-Down>", "workbench.action.decreaseViewHeight", "Decrease pane height")
action("<C-Left>", "workbench.action.decreaseViewWidth", "Decrease pane width")
action("<C-Right>", "workbench.action.increaseViewWidth", "Increase pane width")
action("<M-j>", "editor.action.moveLinesDownAction", "Move line or selection down", nx)
action("<M-k>", "editor.action.moveLinesUpAction", "Move line or selection up", nx)
map("<", "Indent left and reselect", "<gv", "x")
map(">", "Indent right and reselect", ">gv", "x")
for _, key in ipairs({ "j", "k" }) do
  vim.keymap.set(nx, key, function()
    return vim.v.count == 0 and "g" .. key or key
  end, { expr = true, desc = "Move by display line", remap = true })
end
for _, key in ipairs({ "n", "N" }) do
  vim.keymap.set({ "n", "x", "o" }, key, function()
    return vim.v.searchforward == (key == "n" and 1 or 0) and "n" or "N"
  end, { expr = true, desc = key == "n" and "Next search result" or "Previous search result" })
end
map("<Esc>", "Clear search highlight", "<Cmd>nohlsearch<CR><Esc>")
map("<leader>ur", "Clear search and redraw", "<Cmd>nohlsearch | redraw!<CR>")

action("gd", "editor.action.revealDefinition", "Go to definition")
action("gr grr", "editor.action.goToReferences", "Find references")
action("gI gri", "editor.action.goToImplementation", "Go to implementation")
action("gy grt", "editor.action.goToTypeDefinition", "Go to type definition")
map("gD", "Go to source definition (JS/TS) or declaration", function()
  local ts =
    vim.tbl_contains({ "javascript", "javascriptreact", "typescript", "typescriptreact" }, vim.bo.filetype)
  code.action(ts and "typescript.goToSourceDefinition" or "editor.action.revealDeclaration")
end)
action("gR", "typescript.findAllFileReferences", "Find TS/JS file references")
action("K <leader>cd", "editor.action.showHover", "Show hover and line diagnostics")
action("gK", "editor.action.triggerParameterHints", "Show signature help")
action("<leader>cr grn", "editor.action.rename", "Rename symbol")
js(
  "<leader>cR",
  "Rename current file in Explorer",
  [[
  const uri = vscode.window.activeTextEditor?.document.uri;
  if (uri) {await vscode.commands.executeCommand("revealInExplorer", uri); await vscode.commands.executeCommand("renameFile");}
]]
)
action("<leader>ca gra", "editor.action.quickFix", "Code actions", nx)
action("<leader>cA", "editor.action.sourceAction", "Source actions")
action("<leader>co", "editor.action.organizeImports", "Organize imports")
for key, kind in pairs({
  cM = "source.addMissingImports.ts",
  cu = "source.removeUnused.ts",
  cD = "source.fixAll.ts",
}) do
  action("<leader>" .. key, "editor.action.codeAction", kind, "n", { { kind = kind, apply = "first" } })
end
action("<leader>cV", "typescript.selectTypeScriptVersion", "Select TypeScript SDK")
action("<leader>ss <leader>cs gO", "workbench.action.gotoSymbol", "Document symbols")
action("<leader>sS", "workbench.action.showAllSymbols", "Workspace symbols")
action("<leader>cS", "editor.action.referenceSearch.trigger", "Peek references")
action(
  "<leader>cl",
  "workbench.action.showRuntimeExtensions",
  "Inspect running extensions and language providers"
)
action("[[", "editor.action.wordHighlight.prev", "Previous highlighted reference")
action("]]", "editor.action.wordHighlight.next", "Next highlighted reference")
action("<leader>cf", "editor.action.formatDocument", "Format document")
action(
  "<leader>cf <leader>cF",
  "editor.action.formatSelection",
  "Format selection using the active provider",
  "x"
)
action("<leader>cF", "editor.action.formatSelection", "Format a range using the active provider")
action(
  "<leader>xq <leader>xQ <leader>xl <leader>xL <leader>sq <leader>sl <leader>xx <leader>sd",
  "workbench.actions.view.problems",
  "Workspace Problems"
)
action("]q", "editor.action.marker.nextInFiles", "Next problem across files")
action("[q", "editor.action.marker.prevInFiles", "Previous problem across files")
action("]d", "editor.action.marker.next", "Next problem in file")
action("[d", "editor.action.marker.prev", "Previous problem in file")
local function diagnostics(severity, backwards)
  return function()
    code.eval_async(
      [[
      const e = vscode.window.activeTextEditor;
      if (!e) return;
      let items = vscode.languages.getDiagnostics(e.document.uri)
        .filter(d => args.severity < 0 || d.severity === args.severity)
        .sort((a,b) => a.range.start.compareTo(b.range.start));
      if (!items.length) {vscode.window.setStatusBarMessage("No matching diagnostics in this file", 2000); return;}
      let item;
      if (args.pick) {
        item = (await vscode.window.showQuickPick(items.map(d => ({label:d.message, description:"Line " + (d.range.start.line+1), d}))))?.d;
      } else {
        if (args.backwards) items.reverse();
        item = items.find(d => args.backwards ? d.range.start.isBefore(e.selection.active) : d.range.start.isAfter(e.selection.active)) || items[0];
      }
      if (item) {e.selection = new vscode.Selection(item.range.start,item.range.start); e.revealRange(item.range);}
    ]],
      { args = { severity = severity, backwards = backwards == true, pick = severity == -1 } }
    )
  end
end
map("<leader>xX <leader>sD", "Pick diagnostics for current file", diagnostics(-1))
for key, severity in pairs({ e = 0, w = 1 }) do
  map("[" .. key, "Previous " .. (key == "e" and "error" or "warning"), diagnostics(severity, true))
  map("]" .. key, "Next " .. (key == "e" and "error" or "warning"), diagnostics(severity, false))
end

action("<leader>gs", "workbench.view.scm", "Source Control")
action("<leader>gd <leader>ghd", "git.openChange", "Open file diff")
action("<leader>gl <leader>gL", "workbench.scm.history.focus", "Git graph; select commits or refs to compare")
action("<leader>gf <leader>gb <leader>ghB <leader>su", "timeline.focus", "File timeline and local history")
action("<leader>gS", "git.stashView", "View stash")
action("<leader>ghb", "git.blame.toggleEditorDecoration", "Toggle current-line blame")
action("]h", "workbench.action.editor.nextChange", "Next change")
action("[h", "workbench.action.editor.previousChange", "Previous change")
action("<leader>ghp", "editor.action.dirtydiff.next", "Open inline change peek")
action("<leader>ghS", "git.stageFile", "Stage current file")
action("<leader>ghs", "git.stageSelectedRanges", "Stage selected lines", nx)
action("<leader>ghr", "git.revertSelectedRanges", "Revert selected lines", nx)
action("<leader>ghu", "git.unstageSelectedRanges", "Unstage selected lines in staged diff")
js(
  "<leader>gY",
  "Copy Git file URL with line range",
  [[
  const e=vscode.window.activeTextEditor;
  const ext=vscode.extensions.getExtension("vscode.git");
  const repo=e && ext && (await ext.activate()).getAPI(1).getRepository(e.document.uri);
  const remote=repo && (repo.state.remotes.find(r=>r.name === "origin") || repo.state.remotes[0]);
  const url=remote?.fetchUrl?.replace(/^git@([^:]+):/,"https://$1/").replace(/^ssh:\/\/git@/,"https://").replace(/\.git$/,"");
  if (!url || !/^https?:\/\//.test(url) || !repo.state.HEAD?.commit)
    return vscode.window.showInformationMessage("A local Git commit and web remote are required.");
  const file=e.document.uri.path.slice(repo.rootUri.path.replace(/\/$/,"").length+1).split("/").map(encodeURIComponent).join("/");
  const start=e.selection.start.line+1, end=e.selection.end.line+1;
  const base=new URL(url); base.username="";base.password="";base.search="";base.hash="";
  await vscode.env.clipboard.writeText(base.href.replace(/\/$/,"") + "/blob/" + repo.state.HEAD.commit + "/" + file + "#L" + start + (end>start ? "-L"+end : ""));
]],
  nx
)

action("<leader>tt", "testing.runCurrentFile", "Run file tests")
action("<leader>tT", "testing.runAll", "Run workspace tests")
action("<leader>tr", "testing.runAtCursor", "Run nearest test")
action("<leader>tl", "testing.reRunLastRun", "Repeat last test run")
action("<leader>ts", "workbench.view.testing.focus", "Testing explorer")
action("<leader>to", "testing.openOutputPeek", "Peek test output")
action("<leader>tO", "workbench.panel.testResults.view.focus", "Test results panel")
action("<leader>ta", "testing.debugAtCursor", "Debug nearest test in a new run")
action("<leader>tS", "testing.cancelRun", "Cancel test run")
action(
  "<leader>tw",
  "testing.toggleContinuousRunForTest",
  "Continuous testing for selected test (provider dependent)"
)
action("<leader>um <leader>cp", "markdown.showPreviewToSide", "Open Markdown preview beside source")
action("<leader>uC <leader>ub", "workbench.action.selectTheme", "Select color theme")
action("<leader>ui <leader>uI <leader>sH", "editor.action.inspectTMScopes", "Inspect syntax token and scopes")
action("<leader>uw", "editor.action.toggleWordWrap", "Toggle word wrap")
action(
  "<leader>n <leader>snN <leader>snl <leader>snh <leader>sna <leader>snt",
  "notifications.showList",
  "Notification center"
)
action("<leader>un <leader>snd", "notifications.clearAll", "Dismiss notifications")
action("<leader>cm", "workbench.extensions.action.installedExtensions", "Installed extensions")
action("<leader>sC", "workbench.action.showCommands", "Command Palette")
action("<leader>sR", "workbench.action.quickOpen", "Reopen file picker")
action("<leader>si", "workbench.action.selectIconTheme", "Select file icon theme")
action("<leader>dph", "workbench.action.showRuntimeExtensions", "Inspect and profile extension host")
action("<leader>dps", "workbench.action.files.newUntitledFile", "New scratch editor")

toggle("<leader>uL", "editor.lineNumbers", "relative", "on", "Relative / absolute numbers")
toggle("<leader>ul", "editor.lineNumbers", "off", "relative", "Hide / show line numbers")
toggle("<leader>uh", "editor.inlayHints.enabled", "on", "off", "Toggle inlay hints")
toggle("<leader>ug", "editor.guides.indentation", true, false, "Toggle indent guides")
toggle("<leader>uG", "scm.diffDecorations", "all", "none", "Toggle SCM gutter marks")
toggle("<leader>ud", "editor.renderValidationDecorations", "on", "off", "Toggle diagnostic decorations")
toggle("<leader>uf", "editor.formatOnSave", true, false, "Toggle format on save for profile")
toggle("<leader>uS", "editor.smoothScrolling", true, false, "Toggle smooth scrolling")
toggle("<leader>ua", "editor.cursorSmoothCaretAnimation", "on", "off", "Toggle caret animation")
toggle("<leader>uT", "editor.semanticHighlighting.enabled", true, false, "Toggle semantic highlighting")
toggle("<leader>uD", "editor.showUnused", true, false, "Toggle dimming of unused code")
toggle("<leader>uc", "editor.renderControlCharacters", true, false, "Toggle visible control characters")
toggle("<leader>up", "editor.autoClosingBrackets", "languageDefined", "never", "Toggle bracket pairing")
for _, prefix in ipairs({ "n", "nw", "nt", "nb" }) do
  local start = "<leader>" .. prefix
  action(start .. (prefix == "n" and "m" or "t"), "editor.action.toggleMinimap", "Toggle minimap (profile)")
  for key, enabled in pairs({ o = true, c = false }) do
    map(start .. key, "Set minimap " .. (enabled and "on" or "off"), function()
      code.update_config("editor.minimap.enabled", enabled, "global")
    end)
  end
  map(start .. "r", "Refresh editor display", "<Cmd>redraw!<CR>")
end
action("<leader>nu", "workbench.action.focusActiveEditorGroup", "Return to editor")

local function choose(title, entries, accept)
  local items = {}
  for i, entry in ipairs(entries) do
    items[i] = { label = entry.label, description = entry.detail or "", index = i }
  end
  code.eval_async(
    [[
    const item = await vscode.window.showQuickPick(args.items, {title:args.title, matchOnDescription:true});
    return item ? item.index : 0;
  ]],
    {
      args = { title = title, items = items },
      callback = function(err, i)
        if err then
          return vim.notify(tostring(err), vim.log.levels.ERROR)
        end
        if i and entries[i] then
          accept(entries[i])
        end
      end,
    }
  )
end

map("<leader>sk <leader>?", "Browse active Neovim mappings", function()
  local entries = {}
  for _, binding in ipairs(vim.fn.maplist()) do
    if binding.desc and not binding.lhs:match("^<Plug>") then
      table.insert(
        entries,
        { label = binding.lhs:gsub("^ ", "Space "), detail = binding.mode .. "  " .. binding.desc }
      )
    end
  end
  table.sort(entries, function(a, b)
    return a.label < b.label
  end)
  choose("Neovim keybindings · key / mode / action", entries, function(item)
    code.notify(item.label .. "   " .. item.detail)
  end)
end)
local function history(key, kind)
  map(key, kind == ":" and "Command history" or "Search history", function()
    local entries = {}
    for i = vim.fn.histnr(kind), 1, -1 do
      local item = vim.fn.histget(kind, i)
      if item ~= "" then
        table.insert(entries, { label = item })
      end
    end
    choose("Edit history entry, then press Enter", entries, function(item)
      vim.api.nvim_feedkeys(kind .. item.label, "nt", false)
    end)
  end)
end
history("<leader>: <leader>sc", ":")
history("<leader>s/", "/")
map('<leader>s"', "Read registers", function()
  local entries = {}
  for name in ('"0123456789abcdefghijklmnopqrstuvwxyz+*-/'):gmatch(".") do
    local text = vim.fn.getreg(name)
    if text ~= "" then
      table.insert(entries, { label = name, detail = text:gsub("\n", " ↵ ") })
    end
  end
  choose("Registers", entries, function(item)
    code.notify(item.label .. "  " .. item.detail)
  end)
end)
map("<leader>sm", "Jump to mark", function()
  local entries = {}
  for _, scope in ipairs({ vim.fn.getmarklist(0), vim.fn.getmarklist() }) do
    for _, m in ipairs(scope) do
      table.insert(entries, { label = m.mark, detail = (m.file or "") .. "  line " .. m.pos[2] })
    end
  end
  choose("Marks", entries, function(item)
    vim.cmd.normal({ args = { "`" .. item.label:sub(2) }, bang = true })
  end)
end)
action("<leader>sj", "workbench.action.navigateBack", "Go back in VS Code navigation history")
map("<leader>sa", "Inspect Neovim autocommands", function()
  local entries = {}
  for _, a in ipairs(vim.api.nvim_get_autocmds({})) do
    table.insert(
      entries,
      { label = a.event .. "  " .. a.pattern, detail = a.desc or a.group_name or a.command }
    )
  end
  choose("Neovim autocommands", entries, function(item)
    code.notify(item.label .. "  " .. item.detail)
  end)
end)
map("<leader>uF", "Toggle format on Ctrl+S for this file", function()
  if vim.b.port_format_on_save == nil then
    vim.b.port_format_on_save = code.get_config("editor.formatOnSave")
  end
  vim.b.port_format_on_save = not vim.b.port_format_on_save
  code.notify("Format on Ctrl+S for this file: " .. tostring(vim.b.port_format_on_save))
end)
action(
  "<leader>qd",
  "workbench.action.openSettings",
  "Configure window session restoration",
  "n",
  { "@id:window.restoreWindows" }
)
map("<leader>us", "Toggle spelling (Code Spell Checker extension)", function()
  code.eval_async([[
    if (!vscode.extensions.getExtension("streetsidesoftware.code-spell-checker")) {
      await vscode.commands.executeCommand("workbench.extensions.search","@id:streetsidesoftware.code-spell-checker"); return;
    }
    const config=vscode.workspace.getConfiguration("cSpell");
    await config.update("enabled",!config.get("enabled",true),vscode.ConfigurationTarget.Global);
  ]])
end)
local function lazygit(at_root)
  return function()
    local exe = vim.fn.exepath("lazygit")
    if exe == "" then
      return code.notify("Install lazygit on PATH, or press Space g s for Source Control.")
    end
    local path = code.eval("return vscode.window.activeTextEditor?.document.uri.fsPath || ''")
    local dir = vim.fs.dirname(path) or vim.fn.getcwd()
    if at_root then
      dir = vim.fs.root(dir, ".git") or dir
    end
    local cfg = vim.fn.stdpath("config") .. "/tools/lazygit.yml"
    code.eval_async(
      [[
      const name="lazygit · " + args.cwd;
      const term=vscode.window.terminals.find(t => t.name === name) ||
        vscode.window.createTerminal({name, cwd:args.cwd, shellPath:args.exe, shellArgs:args.flags});
      term.show();
    ]],
      {
        args = {
          exe = exe,
          cwd = dir,
          flags = vim.fn.filereadable(cfg) == 1 and { "--use-config-file", cfg } or {},
        },
      }
    )
  end
end
map("<leader>gg", "Lazygit in worktree", lazygit(true))
map("<leader>gG", "Lazygit in file directory", lazygit(false))

-- Compare the editor contents to Git's index, including unsaved lines.
local function index_text()
  local path = code.eval("return vscode.window.activeTextEditor?.document.uri.fsPath || ''")
  if path == "" or vim.fn.executable("git") == 0 then
    return nil
  end
  local dir = vim.fs.dirname(path)
  local result = vim
    .system({ "git", "-C", dir, "show", ":./" .. vim.fs.basename(path) }, { text = true })
    :wait()
  return result.code == 0 and result.stdout or nil
end
map("<leader>ghR", "Restore buffer from Git index", function()
  local original = index_text()
  if not original then
    return code.notify("No tracked version in the Git index.")
  end
  code.eval_async(
    [[
    const editor = vscode.window.activeTextEditor;
    if (!editor) return;
    const doc = editor.document, version = doc.version;
    const answer = await vscode.window.showWarningMessage("Replace the current buffer with its Git index version?", {modal:true}, "Restore buffer");
    if (answer !== "Restore buffer") return;
    if (vscode.window.activeTextEditor !== editor || doc.version !== version) {
      return vscode.window.showInformationMessage("The editor changed. Run the restore again.");
    }
    const range = new vscode.Range(new vscode.Position(0, 0), doc.lineAt(doc.lineCount - 1).range.end);
    await editor.edit(edit => edit.replace(range, args));
    ]],
    { args = original }
  )
end)
local function hunks()
  local original = index_text()
  if not original then
    return {}
  end
  -- VS Code represents a final newline with an explicit empty last line.
  local buf = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
  return vim.diff(original, buf, { result_type = "indices", algorithm = "histogram" })
end
local function hunk_range(h)
  local first = math.max(1, h[3])
  return first, math.min(vim.api.nvim_buf_line_count(0), first + math.max(1, h[4]) - 1)
end
for key, index in pairs({ ["[H"] = 1, ["]H"] = -1 }) do
  map(key, "Jump to " .. (index == 1 and "first" or "last") .. " Git hunk", function()
    local list = hunks()
    local h = list[index == 1 and 1 or #list]
    if h then
      vim.api.nvim_win_set_cursor(0, { hunk_range(h), 0 })
    end
  end)
end
local function current_hunk()
  local row = vim.fn.line(".")
  for _, h in ipairs(hunks()) do
    local first, last = hunk_range(h)
    if first <= row and row <= last then
      return first, last, h[4]
    end
  end
end
map("ih", "Select current Git hunk", function()
  local first, last = current_hunk()
  if first then
    vim.cmd.normal({ args = { first .. "GV" .. last .. "G" }, bang = true })
  end
end, { "o", "x" })
for key, cmd in pairs({ s = "git.stageSelectedRanges", r = "git.revertSelectedRanges" }) do
  map("<leader>gh" .. key, key == "s" and "Stage hunk" or "Revert hunk", function()
    local first, last, count = current_hunk()
    if not first or count == 0 then
      return code.notify("Place the cursor in a changed hunk. Use the diff editor for deleted-only hunks.")
    end
    code.action(cmd, { range = { first - 1, last - 1 } })
  end)
end

local function open_local_file(file)
  code.eval_async(
    "await vscode.commands.executeCommand('vscode.open',vscode.Uri.file(args));",
    { args = file }
  )
end
map("<leader>fc", "Find file in Neovim configuration", function()
  local root = vim.fn.stdpath("config")
  local entries = {}
  for name, kind in
    vim.fs.dir(root, {
      depth = 8,
      skip = function(path)
        return not vim.tbl_contains({ ".git", "pack", "vendor" }, path)
      end,
    })
  do
    if kind == "file" then
      table.insert(entries, { label = name })
    end
  end
  choose("Neovim configuration", entries, function(entry)
    open_local_file(root .. "/" .. entry.label)
  end)
end)
map("<leader>l", "Browse installed Neovim packages", function()
  local entries = {}
  local root = vim.fn.stdpath("config") .. "/pack/work/start"
  if vim.fn.isdirectory(root) == 0 then
    return code.action("workbench.extensions.action.installedExtensions")
  end
  for name, kind in vim.fs.dir(root) do
    if kind == "directory" then
      table.insert(entries, { label = name })
    end
  end
  choose("Local Neovim packages", entries, function(entry)
    local dir = root .. "/" .. entry.label
    local file = vim.fn.globpath(dir, "doc/*.txt", false, true)[1]
      or vim.fn.globpath(dir, "LICENSE*", false, true)[1]
    if file then
      open_local_file(file)
    else
      code.notify("No local help file for " .. entry.label)
    end
  end)
end)
map("<leader>sh", "Look up a Neovim help tag", function()
  code.eval_async(
    "return await vscode.window.showInputBox({prompt:'Neovim help topic',placeHolder:'text-objects'}) || ''",
    {
      callback = function(err, topic)
        if not err and topic ~= "" then
          vim.cmd.help({ args = { topic } })
        end
      end,
    }
  )
end)
map("<leader>sM", "Look up a manual page where man is installed", function()
  if vim.fn.executable("man") == 0 then
    return code.notify("No man executable on PATH. Space s h searches Neovim help.")
  end
  code.eval_async("return await vscode.window.showInputBox({prompt:'Manual page'}) || ''", {
    callback = function(err, topic)
      if not err and topic:match("^[%w_.+-]+$") then
        vim.cmd.Man({ args = { topic } })
      end
    end,
  })
end)
map("<leader>fg", "Find tracked Git files", function()
  local file = code.eval("return vscode.window.activeTextEditor?.document.uri.fsPath || ''")
  local dir = vim.fs.root(vim.fs.dirname(file) or vim.fn.getcwd(), ".git")
  if not dir or vim.fn.executable("git") == 0 then
    return code.notify("Open a Git worktree with git on PATH.")
  end
  vim.system(
    { "git", "-C", dir, "ls-files", "-z" },
    {},
    vim.schedule_wrap(function(res)
      if res.code ~= 0 then
        return code.notify(res.stderr)
      end
      local entries = {}
      for name in res.stdout:gmatch("[^%z]+") do
        table.insert(entries, { label = name })
      end
      choose("Git tracked files", entries, function(entry)
        open_local_file(dir .. "/" .. entry.label)
      end)
    end)
  )
end)
local function terminal(project)
  return function()
    local file = code.eval("return vscode.window.activeTextEditor?.document.uri.fsPath || ''")
    local dir = vim.fs.dirname(file) or vim.fn.getcwd()
    if project then
      dir = vim.fs.root(dir, { "tsconfig.json", "jsconfig.json", "package.json", ".luarc.json", ".git" })
        or dir
    end
    code.eval_async(
      [[
      const name="Shell · " + args;
      const term=vscode.window.terminals.find(t=>t.name===name) || vscode.window.createTerminal({name,cwd:args});
      term.show();
    ]],
      { args = dir }
    )
  end
end
map("<leader>ft", "Shell in nearest project", terminal(true))
map("<leader>fT", "Shell in file directory", terminal(false))

-- VS Code minimaps have no keyboard focus. Navigate by line, then return to the text.
action("<leader>nf <leader>ns", "workbench.action.gotoLine", "Navigate file by line")

local function project_root()
  local file = code.eval("return vscode.window.activeTextEditor?.document.uri.fsPath || ''")
  if file == "" then
    return nil
  end
  return vim.fs.root(
    vim.fs.dirname(file),
    { "tsconfig.json", "jsconfig.json", "package.json", ".luarc.json", ".git" }
  )
end
map("<leader><Space> <leader>ff", "Find files in nearest project", function()
  local root = project_root()
  code.eval_async(
    [[
    const uri = args && vscode.Uri.file(args), folder=uri && vscode.workspace.getWorkspaceFolder(uri);
    if (!uri || !folder || (folder.uri.fsPath===uri.fsPath && vscode.workspace.workspaceFolders?.length===1))
      return vscode.commands.executeCommand("workbench.action.quickOpen");
    const files = await vscode.workspace.findFiles(new vscode.RelativePattern(uri,"**/*"),"**/{node_modules,.git}/**");
    const item=await vscode.window.showQuickPick(files.map(f=>({label:vscode.workspace.asRelativePath(f),uri:f})),{title:"Project files"});
    if(item) await vscode.window.showTextDocument(item.uri);
  ]],
    { args = root or "" }
  )
end)
local function project_search(word)
  return function()
    local root = project_root()
    local query = ""
    if word then
      local mode = vim.fn.mode()
      query = mode:match("[vV\22]")
          and table.concat(vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode }), "\n")
        or vim.fn.expand("<cword>")
    end
    code.eval_async(
      [[
    const uri=args.root && vscode.Uri.file(args.root),folder=uri && vscode.workspace.getWorkspaceFolder(uri);
    const include=folder ? (uri.fsPath!==folder.uri.fsPath || vscode.workspace.workspaceFolders.length>1 ?
      "./"+vscode.workspace.asRelativePath(uri, vscode.workspace.workspaceFolders.length>1)+"/**" : "") : "";
    await vscode.commands.executeCommand("workbench.action.findInFiles",{query:args.query,filesToInclude:include,isRegex:false});
  ]],
      { args = { root = root or "", query = query } }
    )
  end
end
map("<leader>/ <leader>sg", "Search nearest project", project_search(false))
map("<leader>sw", "Search word or selection in nearest project", project_search(true), nx)
js(
  "<leader>gD",
  "Pick a diff against the local origin ref",
  [[
  const e=vscode.window.activeTextEditor, ext=vscode.extensions.getExtension("vscode.git");
  const api=ext && (await ext.activate()).getAPI(1), repo=e && api?.getRepository(e.document.uri);
  if(!repo) return vscode.window.showInformationMessage("Open a file in a Git repository.");
  const ref="origin";
  let changes;
  try { changes=await repo.diffWith(ref); } catch {return vscode.window.showInformationMessage("No local origin/HEAD ref. Use the Git graph to choose a revision.");}
  const item=await vscode.window.showQuickPick(changes.map(c=>({label:vscode.workspace.asRelativePath(c.uri),uri:c.uri})),{title:"Changes against local origin"});
  if(item) await vscode.commands.executeCommand("vscode.diff",api.toGitUri(item.uri,ref),item.uri,item.label + " (origin ↔ working tree)");
]]
)
js(
  "<leader>ghD",
  "Compare file with previous commit",
  [[
  const e=vscode.window.activeTextEditor, ext=vscode.extensions.getExtension("vscode.git");
  const api=ext && (await ext.activate()).getAPI(1);
  if(e && api?.getRepository(e.document.uri))
    await vscode.commands.executeCommand("vscode.diff",api.toGitUri(e.document.uri,"HEAD~1"),e.document.uri,"HEAD~1 ↔ working tree");
]]
)
action(
  "<leader>dpp",
  "workbench.extensions.action.extensionHostProfile",
  "Start extension-host CPU profiling"
)
vim.keymap.set("c", "<S-CR>", function()
  if vim.fn.getcmdtype() ~= ":" then
    return "<CR>"
  end
  local command = vim.fn.getcmdline()
  vim.schedule(function()
    local ok, out = pcall(vim.api.nvim_exec2, command, { output = true })
    code.notify(ok and (out.output ~= "" and out.output or "Command completed") or tostring(out))
  end)
  return "<C-c>"
end, { expr = true, desc = "Display Ex command output" })
