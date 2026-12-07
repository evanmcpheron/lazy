local M = {}
local function map(key, action, label, mode)
  vim.keymap.set(mode or "n", key, action, { desc = label, silent = true })
end

local function git(buf)
  local gs = require("gitsigns")
  local function bind(key, action, label, mode)
    vim.keymap.set(mode or "n", key, action, { buffer = buf, silent = true, desc = label })
  end
  for key, direction in pairs({ ["]h"] = "next", ["[h"] = "prev", ["]H"] = "last", ["[H"] = "first" }) do
    bind(key, function()
      if vim.wo.diff and (direction == "next" or direction == "prev") then
        vim.cmd.normal({ direction == "next" and "]c" or "[c", bang = true })
      else
        gs.nav_hunk(direction)
      end
    end, direction:gsub("^%l", string.upper) .. " hunk")
  end
  for key, item in pairs({
    s = { gs.stage_hunk, "Stage hunk" }, r = { gs.reset_hunk, "Reset hunk" },
    S = { gs.stage_buffer, "Stage buffer" }, R = { gs.reset_buffer, "Reset buffer" },
    u = { gs.undo_stage_hunk, "Undo stage hunk" }, p = { gs.preview_hunk_inline, "Preview hunk inline" },
    b = { function() gs.blame_line({ full = true }) end, "Blame line" },
    B = { gs.blame, "Blame buffer" }, d = { gs.diffthis, "Diff index" },
    D = { function() gs.diffthis("~") end, "Diff previous commit" },
  }) do
    bind("<leader>gh" .. key, item[1], item[2])
    if key == "s" or key == "r" then
      bind("<leader>gh" .. key, function() item[1]({ vim.fn.line("v"), vim.fn.line(".") }) end, item[2], "x")
    end
  end
  bind("ih", gs.select_hunk, "Git hunk", { "o", "x" })
end

local function objects()
  local ai = require("mini.ai")
  local ts = ai.gen_spec.treesitter
  ai.setup({ n_lines = 500, custom_textobjects = {
    f = ts({ a = "@function.outer", i = "@function.inner" }),
    c = ts({ a = "@class.outer", i = "@class.inner" }),
    o = ts({ a = { "@block.outer", "@conditional.outer", "@loop.outer" }, i = { "@block.inner", "@conditional.inner", "@loop.inner" } }),
    u = ai.gen_spec.function_call(), U = ai.gen_spec.function_call({ name_pattern = "[%w_]" }),
    d = { "%f[%d]%d+" },
    t = { "<([%w:_.-]+)[^>]*>.-</%1>", "^<[^>]+>().*()</[^>]+>$" },
    e = { { "%u%l+%d*", "%u+%f[%U]", "%l+%d*", "%d+" } },
    g = function(kind)
      local first, last = 1, vim.api.nvim_buf_line_count(0)
      if kind == "i" then
        while first < last and vim.fn.getline(first):match("^%s*$") do first = first + 1 end
        while last > first and vim.fn.getline(last):match("^%s*$") do last = last - 1 end
      end
      return { from = { line = first, col = 1 }, to = { line = last, col = math.max(1, #vim.fn.getline(last)) }, vis_mode = "V" }
    end,
  } })
end

function M.setup()
  require("mini.pairs").setup({ modes = { insert = true, command = true } })
  require("ts-comments").setup({})
  objects()
  require("flash").setup({})
  local flash = require("flash")
  map("s", flash.jump, "Flash", { "n", "x", "o" })
  map("S", flash.treesitter, "Flash Tree-sitter", { "n", "x", "o" })
  map("r", flash.remote, "Remote Flash", "o")
  map("R", flash.treesitter_search, "Tree-sitter search", { "x", "o" })
  map("<C-s>", flash.toggle, "Toggle Flash search", "c")
  require("gitsigns").setup({ on_attach = git, signs = {
    add = { text = "▎" }, change = { text = "▎" }, delete = { text = vim.g.work_text_icons and "-" or "" },
    changedelete = { text = "▎" }, topdelete = { text = vim.g.work_text_icons and "-" or "" }, untracked = { text = "▎" },
  } })
  local grug = require("grug-far")
  grug.setup({ headerMaxWidth = 80, icons = { enabled = not vim.g.work_text_icons } })
  map("<leader>sr", function()
    local ext = vim.fn.expand("%:e")
    grug.open({ transient = true, prefills = { filesFilter = ext ~= "" and "*." .. ext or nil } })
  end, "Search and replace", { "n", "x" })

  local trouble = require("trouble")
  local icons
  if vim.g.work_text_icons then
    icons = { indent = { fold_open = "- ", fold_closed = "+ " }, folder_closed = "+ ", folder_open = "- ", kinds = {} }
    for _, kind in ipairs(vim.lsp.protocol.SymbolKind) do icons.kinds[kind] = kind:sub(1, 1) .. " " end
  end
  trouble.setup({ icons = icons })
  for key, spec in pairs({
    xx = { "diagnostics", "Diagnostics" }, xX = { "diagnostics toggle filter.buf=0", "Buffer diagnostics" },
    cs = { "symbols", "Symbols" }, cS = { "lsp", "LSP references and definitions" },
    xL = { "loclist", "Location list (Trouble)" }, xQ = { "qflist", "Quickfix list (Trouble)" },
    xt = { "todo", "TODO list" }, xT = { "todo toggle filter = {tag = {TODO,FIX,FIXME}}", "TODO and FIXME list" },
  }) do
    local cmd = spec[1]:find(" toggle", 1, true) and spec[1] or (spec[1] .. " toggle")
    map("<leader>" .. key, "<cmd>Trouble " .. cmd .. "<cr>", spec[2])
  end
  local keywords = {}
  if vim.g.work_text_icons then
    for _, word in ipairs({ "FIX", "TODO", "HACK", "WARN", "PERF", "NOTE", "TEST" }) do
      keywords[word] = { icon = word:sub(1, 1) }
    end
  end
  require("todo-comments").setup({ keywords = keywords })
  map("]t", function() require("todo-comments").jump_next() end, "Next TODO")
  map("[t", function() require("todo-comments").jump_prev() end, "Previous TODO")
  map("<leader>st", function() Snacks.picker.todo_comments() end, "Search TODOs")
  map("<leader>sT", function() Snacks.picker.todo_comments({ keywords = { "TODO", "FIX", "FIXME" } }) end, "Search TODO and FIXME")

  local session = require("persistence")
  session.setup({})
  map("<leader>qs", function() session.load() end, "Restore session")
  map("<leader>qS", session.select, "Select session")
  map("<leader>ql", function() session.load({ last = true }) end, "Restore last session")
  map("<leader>qd", session.stop, "Stop saving this session")
end

return M
