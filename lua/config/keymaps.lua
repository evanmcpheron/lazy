local function map(key, action, label, mode, opts)
  vim.keymap.set(mode or "n", key, action, vim.tbl_extend("force", { silent = true, desc = label }, opts or {}))
end

for _, key in ipairs({ "h", "j", "k", "l" }) do
  map("<C-" .. key .. ">", "<C-w>" .. key, "Focus " .. ({ h = "left", j = "lower", k = "upper", l = "right" })[key] .. " window")
end
for key, action in pairs({ Up = "resize +2", Down = "resize -2", Left = "vertical resize -2", Right = "vertical resize +2" }) do
  map("<C-" .. key .. ">", "<cmd>" .. action .. "<cr>", "Resize window " .. key:lower())
end
for _, key in ipairs({ "j", "k" }) do
  map(key, function() return vim.v.count == 0 and ("g" .. key) or key end, "Move by display line", { "n", "x" }, { expr = true })
end
map("<A-j>", "<cmd>move .+1<cr>==", "Move line down")
map("<A-k>", "<cmd>move .-2<cr>==", "Move line up")
map("<A-j>", ":move '>+1<cr>gv=gv", "Move selection down", "x")
map("<A-k>", ":move '<-2<cr>gv=gv", "Move selection up", "x")
map("<", "<gv", "Indent left", "x")
map(">", ">gv", "Indent right", "x")
map("<C-s>", "<Esc><cmd>update<cr>", "Save file", { "i", "n", "x", "s" })
map("<Esc>", "<cmd>nohlsearch<cr><Esc>", "Clear search highlighting")
map("<leader>ur", "<cmd>nohlsearch | diffupdate | redraw!<cr>", "Redraw and update diff")
map("<leader>fn", "<cmd>enew<cr>", "New file")
map("<leader>bb", "<C-^>", "Other buffer")
map("<leader>`", "<C-^>", "Other buffer")
map("<leader>bd", function() Snacks.bufdelete() end, "Delete buffer")
map("<leader>bo", function() Snacks.bufdelete.other() end, "Delete other buffers")
map("<leader>bD", "<cmd>bdelete<cr>", "Delete buffer and window")
map("<leader>qq", "<cmd>qa<cr>", "Quit all")
map("<leader>xl", "<cmd>lopen<cr>", "Location list")
map("<leader>xq", "<cmd>copen<cr>", "Quickfix list")
for key, cmd in pairs({ ["[q"] = "cprev", ["]q"] = "cnext" }) do
  map(key, function()
    if require("trouble").is_open() then
      require("trouble")[cmd == "cnext" and "next" or "prev"]({ jump = true })
    else
      local ok, msg = pcall(vim.cmd, cmd)
      if not ok then vim.notify(msg, vim.log.levels.WARN) end
    end
  end, cmd == "cnext" and "Next quickfix" or "Previous quickfix")
end
map("<leader>-", "<C-w>s", "Split window below")
map("<leader>|", "<C-w>v", "Split window right")
map("<leader>wd", "<C-w>c", "Close window")
map("<leader>w-", "<C-w>s", "Split window below")
map("<leader>w|", "<C-w>v", "Split window right")
map("<leader>ww", "<C-w>p", "Previous window")
for key, cmd in pairs({ ["<tab>"] = "tabnew", ["]"] = "tabnext", ["["] = "tabprevious", f = "tabfirst", l = "tablast", d = "tabclose", o = "tabonly" }) do
  map("<leader><tab>" .. key, "<cmd>" .. cmd .. "<cr>", cmd)
end
for key, direction in pairs({ n = 1, N = 0 }) do
  map(key, function() return (vim.v.searchforward == direction and "n" or "N") .. (vim.fn.mode() == "n" and "zv" or "") end,
    key == "n" and "Next search result" or "Previous search result", { "n", "x", "o" }, { expr = true })
end
map("gco", "o<Esc>VgcA", "Add comment below", "n", { remap = true })
map("gcO", "O<Esc>VgcA", "Add comment above", "n", { remap = true })

local severity = vim.diagnostic.severity
vim.diagnostic.config({
  severity_sort = true, underline = true, update_in_insert = false,
  virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
  float = { border = "rounded", source = "if_many" },
  signs = { text = { [severity.ERROR] = "E", [severity.WARN] = "W", [severity.HINT] = "H", [severity.INFO] = "I" } },
})
map("<leader>cd", vim.diagnostic.open_float, "Line diagnostics")
for key, filter in pairs({ d = false, w = severity.WARN, e = severity.ERROR }) do
  for bracket, count in pairs({ ["["] = -1, ["]"] = 1 }) do
    map(bracket .. key, function() vim.diagnostic.jump({ count = count, severity = filter or nil, float = true }) end,
      (count == 1 and "Next " or "Previous ") .. ({ d = "diagnostic", w = "warning", e = "error" })[key])
  end
end

local toggle = Snacks.toggle
for key, option in pairs({ us = "spell", uw = "wrap", uL = "relativenumber" }) do
  toggle.option(option):map("<leader>" .. key)
end
for key, name in pairs({ ul = "line_number", ud = "diagnostics", uh = "inlay_hints", uT = "treesitter", ug = "indent",
  uD = "dim", ua = "animate", uS = "scroll", wm = "zoom", z = "zen", Z = "zoom", dpp = "profiler", dph = "profiler_highlights" }) do
  toggle[name]():map("<leader>" .. key)
end
toggle.option("conceallevel", { on = 2, off = 0 }):map("<leader>uc")
toggle.option("background", { on = "dark", off = "light", global = true }):map("<leader>ub")
toggle({ name = "Autoformat (global)", get = function() return vim.g.autoformat end,
  set = function(value) vim.g.autoformat = value end }):map("<leader>uf")
toggle({ name = "Autoformat (buffer)", get = function()
  if vim.b.autoformat == nil then return vim.g.autoformat end
  return vim.b.autoformat
end, set = function(value) vim.b.autoformat = value end }):map("<leader>uF")
map("<leader>.", function() Snacks.scratch() end, "Toggle scratch buffer")
map("<leader>S", function() Snacks.scratch.select() end, "Select scratch buffer")
map("<leader>dps", function() Snacks.profiler.scratch() end, "Profiler scratch buffer")
map("<leader>ui", vim.show_pos, "Inspect position")
map("<leader>uI", "<cmd>InspectTree<cr>", "Inspect syntax tree")
