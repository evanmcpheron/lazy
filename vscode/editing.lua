-- The terminal init starts its own UI and language servers. Load only the
-- vendored editing modules here, after vscode-neovim has initialized its API.
local root = vim.fn.stdpath("config")
local packages = root .. "/pack/work/start/"
local enabled = {}
local errors = {}
for _, name in ipairs({
  "mini.ai",
  "mini.surround",
  "Comment.nvim",
  "ts-comments.nvim",
  "dial.nvim",
  "yanky.nvim",
  "rocketlog.nvim",
  "flash.nvim",
  "nvim-treesitter",
  "nvim-treesitter-textobjects",
}) do
  if vim.fn.isdirectory(packages .. name) == 1 then
    enabled[name] = true
    vim.opt.runtimepath:append(packages .. name)
  end
end
if vim.env.NVIM_WORK_SITE and vim.fn.isdirectory(vim.env.NVIM_WORK_SITE) == 1 then
  vim.opt.runtimepath:append(vim.env.NVIM_WORK_SITE)
end
local function setup(name, fn)
  if not enabled[name] then
    errors[#errors + 1] = name .. " missing"
    return
  end
  local ok, err = pcall(fn)
  if not ok then
    errors[#errors + 1] = name .. ": " .. tostring(err)
  end
end
local function objects()
  local ai = require("mini.ai")
  local ts = ai.gen_spec.treesitter
  ai.setup({
    n_lines = 500,
    custom_textobjects = {
      f = ts({ a = "@function.outer", i = "@function.inner" }),
      c = ts({ a = "@class.outer", i = "@class.inner" }),
      o = ts({
        a = { "@block.outer", "@conditional.outer", "@loop.outer" },
        i = { "@block.inner", "@conditional.inner", "@loop.inner" },
      }),
      u = ai.gen_spec.function_call(),
      U = ai.gen_spec.function_call({ name_pattern = "[%w_]" }),
      d = { "%f[%d]%d+" },
      t = { "<([%w:_.-]+)[^>]*>.-</%1>", "^<[^>]+>().*()</[^>]+>$" },
      e = { { "%u%l+%d*", "%u+%f[%U]", "%l+%d*", "%d+" } },
      g = function(kind)
        local first, last = 1, vim.api.nvim_buf_line_count(0)
        if kind == "i" then
          while first < last and vim.fn.getline(first):match("^%s*$") do
            first = first + 1
          end
          while last > first and vim.fn.getline(last):match("^%s*$") do
            last = last - 1
          end
        end
        return {
          from = { line = first, col = 1 },
          to = { line = last, col = math.max(1, #vim.fn.getline(last)) },
          vis_mode = "V",
        }
      end,
    },
  })
end

local function setup_comments()
  require("Comment").setup({
    extra = { above = "gcO", below = "gco", eol = "gcl" },
    pre_hook = function(ctx)
      -- ts-comments supplies Neovim's context-sensitive commentstring, including
      -- JSX elements inside TSX. Comment.nvim has a separate blockwise table.
      local format = vim.filetype.get_option(vim.bo.filetype, "commentstring")
      if ctx.ctype == require("Comment.utils").ctype.linewise or format == "{/* %s */}" then
        if format and format:find("%%s") then
          return format
        end
      end
    end,
  })
end

local function setup_dial()
  local aug = require("dial.augend")
  local function sequence(words, word)
    return aug.constant.new({ elements = vim.split(words, " "), word = word ~= false, cyclic = true })
  end
  local base = {
    aug.integer.alias.decimal_int,
    aug.integer.alias.hex,
    aug.date.alias["%Y/%m/%d"],
    sequence("first second third fourth fifth sixth seventh eighth ninth tenth", false),
    sequence("Monday Tuesday Wednesday Thursday Friday Saturday Sunday"),
    sequence("January February March April May June July August September October November December"),
    sequence("True False"),
    aug.constant.alias.bool,
    sequence("&& ||", false),
  }
  local ts = { sequence("let const") }
  local css = { aug.hexcolor.new({ case = "lower" }), aug.hexcolor.new({ case = "upper" }) }
  local boolean = { sequence("and or") }
  local groups = {
    typescript = ts,
    javascript = ts,
    typescriptreact = ts,
    javascriptreact = ts,
    css = css,
    scss = css,
    sass = css,
    vue = { ts[1], css[1], css[2] },
    json = { aug.semver.alias.semver },
    lua = boolean,
    python = boolean,
    markdown = {
      aug.misc.alias.markdown_header,
      aug.constant.new({ elements = { "[ ]", "[x]" }, word = false, cyclic = true }),
    },
  }
  for ft, extra in pairs(groups) do
    groups[ft] = vim.list_extend(vim.list_extend({}, extra), base)
  end
  local config = require("dial.config").augends
  config:register_group({ default = base })
  config:on_filetype(groups)
  for _, mode in ipairs({ "n", "x" }) do
    for key, direction in pairs({ ["<C-a>"] = "increment", ["<C-x>"] = "decrement" }) do
      for _, prefix in ipairs({ "", "g" }) do
        local action = prefix .. (mode == "n" and "normal" or "visual")
        vim.keymap.set(mode, prefix .. key, function()
          require("dial.map").manipulate(direction, action)
        end, { desc = (prefix == "g" and "Sequential " or "") .. direction })
      end
    end
  end
end

local function setup_yanky()
  require("yanky").setup({
    system_clipboard = {
      sync_with_ring = vim.o.clipboard == "unnamedplus" and not vim.env.SSH_CONNECTION and vim.fn.has(
        "clipboard"
      ) == 1,
    },
    highlight = { timer = 150 },
  })
  for key, action in pairs({
    y = "Yank",
    p = "PutAfter",
    P = "PutBefore",
    gp = "GPutAfter",
    gP = "GPutBefore",
    ["[y"] = "CycleForward",
    ["]y"] = "CycleBackward",
    ["]p"] = "PutIndentAfterLinewise",
    ["]P"] = "PutIndentAfterLinewise",
    ["[p"] = "PutIndentBeforeLinewise",
    ["[P"] = "PutIndentBeforeLinewise",
    [">p"] = "PutIndentAfterShiftRight",
    ["<p"] = "PutIndentAfterShiftLeft",
    [">P"] = "PutIndentBeforeShiftRight",
    ["<P"] = "PutIndentBeforeShiftLeft",
    ["=p"] = "PutAfterFilter",
    ["=P"] = "PutBeforeFilter",
  }) do
    local modes = key:find("^[gyPp]+$") and { "n", "x" } or "n"
    vim.keymap.set(modes, key, "<Plug>(Yanky" .. action .. ")", { desc = "Yanky " .. action })
  end
end

setup("mini.ai", objects)
setup("ts-comments.nvim", function()
  require("ts-comments").setup({})
end)
setup("Comment.nvim", function()
  dofile(packages .. "Comment.nvim/plugin/Comment.lua")
  setup_comments()
end)
setup("dial.nvim", setup_dial)
setup("yanky.nvim", function()
  require("yanky").register_plugs()
  setup_yanky()
  map("<leader>p", "Pick from yank ring", function()
    local entries = {}
    for _, item in ipairs(require("yanky.history").all()) do
      table.insert(entries, { label = item.regcontents:gsub("\n", " ↵ "), item = item })
    end
    local put = require("yanky.picker").actions.put("p", vim.fn.mode():match("[vV\22]") ~= nil)
    choose("Yank history", entries, function(entry)
      put(entry.item)
    end)
  end, nx)
end)
setup("mini.surround", function()
  require("mini.surround").setup({
    mappings = {
      add = "gsa",
      delete = "gsd",
      find = "gsf",
      find_left = "gsF",
      highlight = "gsh",
      replace = "gsr",
    },
  })
  map("gsn", "Set surround search range", MiniSurround.update_n_lines)
end)
setup("flash.nvim", function()
  local flash = require("flash")
  flash.setup({})
  map("s", "Flash jump", flash.jump, { "n", "x", "o" })
  map("S", "Flash syntax node", flash.treesitter, { "n", "x", "o" })
  map("r", "Remote Flash", flash.remote, "o")
  map("R", "Flash syntax search", flash.treesitter_search, { "x", "o" })
  map("<C-s>", "Toggle Flash search", flash.toggle, "c")
end)
setup("rocketlog.nvim", function()
  require("rocketlog").setup({ keymaps = { find = false, dashboard = false } })
  search(
    "<leader>rf <leader>rr",
    "Search marked RocketLog entries",
    { query = "🚀[ROCKETLOG]", isRegex = false }
  )
end)
setup("nvim-treesitter-textobjects", function()
  local moves = require("nvim-treesitter-textobjects.move")
  local function attach(buf)
    local ft = vim.bo[buf].filetype
    if ft == "" then
      return
    end
    local lang = vim.treesitter.language.get_lang(ft)
    local ok, query = pcall(vim.treesitter.query.get, lang or ft, "textobjects")
    if not ok or not query then
      return
    end
    for key, capture in pairs({ f = "function.outer", c = "class.outer", a = "parameter.inner" }) do
      for bracket, direction in pairs({ ["["] = "previous", ["]"] = "next" }) do
        for letter, edge in pairs({ [key] = "start", [key:upper()] = "end" }) do
          local lhs = bracket .. letter
          vim.keymap.set({ "n", "x", "o" }, lhs, function()
            if key == "c" and vim.wo.diff then
              return vim.cmd.normal({ args = { vim.v.count1 .. lhs }, bang = true })
            end
            moves["goto_" .. direction .. "_" .. edge]("@" .. capture)
          end, { buffer = buf, desc = direction .. " " .. capture .. " " .. edge })
        end
      end
    end
  end
  vim.api.nvim_create_autocmd("FileType", {
    callback = function(ev)
      attach(ev.buf)
    end,
  })
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) then
      attach(buf)
    end
  end
end)
vim.api.nvim_create_user_command("PortHealth", function()
  local status = #errors == 0 and "All vendored editing modules loaded" or table.concat(errors, "\n")
  code.notify(root .. "\n" .. status)
end, { force = true })
if vim.fn.isdirectory(packages .. "mini.pairs") == 1 then
  vim.opt.runtimepath:append(packages .. "mini.pairs")
  require("mini.pairs").setup({ modes = { insert = false, command = true } })
end
