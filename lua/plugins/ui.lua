local M = {}
local root = require("config.root")
local function map(lhs, rhs, desc, mode)
  vim.keymap.set(mode or "n", lhs, rhs, { silent = true, desc = desc })
end

local function picker(source, base, options)
  return function()
    local opts = vim.deepcopy(options or {})
    if base == "root" then opts.cwd = root.get(0)
    elseif base == "config" then opts.cwd = vim.fn.stdpath("config")
    elseif base == "cwd" then opts.cwd = vim.fn.getcwd() end
    Snacks.picker.pick(source, opts)
  end
end

local function dashboard(text)
  local keys = {
    { key = "f", icon = " ", desc = "Find file", action = picker("files", "root") },
    { key = "n", icon = " ", desc = "New file", action = ":enew | startinsert" },
    { key = "g", icon = " ", desc = "Find text", action = picker("grep", "root") },
    { key = "r", icon = " ", desc = "Recent files", action = picker("recent") },
    { key = "c", icon = " ", desc = "Config", action = picker("files", "config") },
    { key = "s", icon = " ", desc = "Restore session", action = function() require("persistence").load() end },
    { key = "q", icon = " ", desc = "Quit", action = ":qa" },
  }
  if text then for _, entry in ipairs(keys) do entry.icon = "" end end
  return {
    preset = { keys = keys },
    sections = { { section = "header" }, { section = "keys", gap = 1 } },
  }
end

local function setup_snacks(text)
  local options = {
    bigfile = {}, quickfile = {}, explorer = {}, input = {}, indent = {},
    scope = {}, words = {}, scroll = {}, notifier = {}, statuscolumn = {},
    dashboard = dashboard(text),
    picker = {
      sources = require("plugins.search").sources(),
      actions = {
        toggle_base = function(p)
          local project = root.get(p.input.filter.current_buf)
          p:set_cwd(p:cwd() == project and vim.fn.getcwd() or project)
          p:find()
        end,
        trouble_open = function(...) require("trouble.sources.snacks").actions.trouble_open.action(...) end,
      },
      win = { input = { keys = {
        ["<M-c>"] = { "toggle_base", mode = { "n", "i" } },
        ["<M-t>"] = { "trouble_open", mode = { "n", "i" } },
      } } },
    },
  }
  if text then
    options.notifier.icons = { error = "E ", warn = "W ", info = "I ", debug = "D ", trace = "T " }
    options.input.icon = "> "
    options.picker.prompt = "> "
    options.picker.icons = {
      files = { dir = "+ ", dir_open = "- ", file = "  " },
      ui = { live = "* ", selected = "* ", unselected = "  " },
      git = { added = "+", staged = "S", modified = "~", renamed = "R", deleted = "-", ignored = "!", unmerged = "U", commit = "#" },
      diagnostics = { Error = "E ", Warn = "W ", Info = "I ", Hint = "H " },
      keymaps = { nowait = "*" }, undo = { saved = "S " },
      lsp = { unavailable = "-", enabled = "+", disabled = "-", attached = "*" },
    }
    options.statuscolumn.folds = { open = "-", close = "+" }
  end
  if vim.fn.has("win32") == 1 then
    local ps = vim.fn.exepath("pwsh")
    if ps == "" then ps = vim.fn.exepath("powershell") end
    if ps ~= "" then options.terminal = { shell = { ps, "-NoLogo", "-NoProfile" } } end
  end
  require("snacks").setup(options)
end

local function setup_lines(text)
  local close = function(buf) Snacks.bufdelete(buf) end
  require("bufferline").setup({ options = {
    always_show_bufferline = false, diagnostics = "nvim_lsp",
    offsets = { { filetype = "snacks_layout_box" } },
    close_command = close, right_mouse_command = close,
    buffer_close_icon = text and "x" or nil, modified_icon = text and "*" or nil,
    left_trunc_marker = text and "<" or nil, right_trunc_marker = text and ">" or nil,
    close_icon = text and "x" or nil, indicator = { style = "underline" },
    separator_style = text and "thin" or nil,
  } })
  local function git_diff()
    local st = vim.b.gitsigns_status_dict
    if st then return { added = st.added, modified = st.changed, removed = st.removed } end
  end
  require("lualine").setup({
    options = {
      theme = "auto", globalstatus = true, icons_enabled = not text,
      section_separators = text and "" or nil, component_separators = text and "|" or nil,
      disabled_filetypes = { statusline = { "snacks_dashboard" } },
    },
    sections = {
      lualine_a = { "mode" }, lualine_b = { "branch" },
      lualine_c = {
        { function() return vim.fs.basename(root.get(0)) end },
        { "diagnostics", symbols = text and { error = "E:", warn = "W:", info = "I:", hint = "H:" } or nil },
        { "filename", path = 1, shorting_target = 32 },
      },
      lualine_x = { "filetype", { "diff", source = git_diff, symbols = text and { added = "+", modified = "~", removed = "-" } or nil } },
      lualine_y = { "progress", "location" }, lualine_z = { function() return os.date("%H:%M") end },
    },
  })
  local commands = {
    { "<S-h>", "CyclePrev", "Previous buffer" }, { "[b", "CyclePrev", "Previous buffer" },
    { "<S-l>", "CycleNext", "Next buffer" }, { "]b", "CycleNext", "Next buffer" },
    { "[B", "MovePrev", "Move buffer left" }, { "]B", "MoveNext", "Move buffer right" },
    { "<leader>bp", "TogglePin", "Toggle pin" }, { "<leader>bP", "GroupClose ungrouped", "Close unpinned buffers" },
    { "<leader>br", "CloseRight", "Close buffers to the right" }, { "<leader>bl", "CloseLeft", "Close buffers to the left" },
  }
  for _, cmd in ipairs(commands) do map(cmd[1], "<cmd>BufferLine" .. cmd[2] .. "<cr>", cmd[3]) end
end

local function picker_maps()
  local specs = {
    { "e", "explorer", "Explorer (root)", "root" }, { "E", "explorer", "Explorer (cwd)", "cwd" },
    { "fe", "explorer", "Explorer (root)", "root" }, { "fE", "explorer", "Explorer (cwd)", "cwd" },
    { "<space>", "files", "Find files (root)", "root" }, { "ff", "files", "Find files (root)", "root" },
    { "fF", "files", "Find files (cwd)", "cwd" }, { "fc", "files", "Find config file", "config" },
    { ",", "buffers", "Buffers" }, { "fb", "buffers", "Buffers" },
    { "fB", "buffers", "All buffers", nil, { hidden = true, nofile = true } },
    { "fg", "git_files", "Git files" }, { "fr", "recent", "Recent files" },
    { "fR", "recent", "Recent files (cwd)", "cwd", { filter = { cwd = true } } },
    { "fp", "projects", "Projects" },
    { "gd", "git_diff", "Git diff (hunks)" }, { "gD", "git_diff", "Git diff (origin)", nil, { base = "origin", group = true } },
    { "gl", "git_log", "Git history", "root" }, { "gL", "git_log", "Git history (cwd)", "cwd" },
    { "gf", "git_log_file", "File history" }, { "gb", "git_log_line", "Line history" },
    { "gs", "git_status", "Git status" }, { "gS", "git_stash", "Git stash" },
    { "/", "grep", "Grep (root)", "root" }, { "sg", "grep", "Grep (root)", "root" }, { "sG", "grep", "Grep (cwd)", "cwd" },
    { "sw", "grep_word", "Word or selection (root)", "root", nil, { "n", "x" } },
    { "sW", "grep_word", "Word or selection (cwd)", "cwd", nil, { "n", "x" } },
    { "sb", "lines", "Buffer lines" }, { "sB", "grep_buffers", "Search open buffers" },
    { "s\"", "registers", "Registers" }, { "s/", "search_history", "Search history" },
    { "sa", "autocmds", "Autocommands" }, { ":", "command_history", "Command history" },
    { "sc", "command_history", "Command history" }, { "sC", "commands", "Commands" },
    { "sd", "diagnostics", "Workspace diagnostics" }, { "sD", "diagnostics_buffer", "Buffer diagnostics" },
    { "sh", "help", "Help tags" }, { "sH", "highlights", "Highlights" }, { "si", "icons", "Icons" },
    { "sj", "jumps", "Jump list" }, { "sk", "keymaps", "Keymaps" }, { "sl", "loclist", "Location list" },
    { "sm", "marks", "Marks" }, { "sM", "man", "Manual pages" }, { "sq", "qflist", "Quickfix list" },
    { "su", "undo", "Undo tree" }, { "uC", "colorschemes", "Colorschemes" }, { "n", "notifications", "Notification history" },
  }
  for _, spec in ipairs(specs) do map("<leader>" .. spec[1], picker(spec[2], spec[4], spec[5]), spec[3], spec[6]) end
  map("<leader>gY", function()
    Snacks.gitbrowse({ open = function(url) vim.fn.setreg("+", url) end, notify = false })
  end, "Copy Git URL", { "n", "x" })
  local function terminal(project)
    return function()
      local active = vim.b.snacks_terminal
      local cwd = active and active.cwd or (project and root.get(0) or vim.fn.getcwd())
      Snacks.terminal(nil, { cwd = cwd })
    end
  end
  map("<leader>ft", terminal(true), "Terminal (root)")
  map("<leader>fT", terminal(false), "Terminal (cwd)")
  map("<c-/>", terminal(true), "Terminal (root)", { "n", "t" })
  map("<c-_>", terminal(true), "Terminal (root)", { "n", "t" })
  local function lazygit(project)
    return function()
      if vim.fn.executable("lazygit") == 0 then
        vim.notify_once("The Git terminal requires an approved lazygit executable. Use Space g s for local status.", vim.log.levels.INFO)
        return
      end
      local config = vim.fs.joinpath(vim.fn.stdpath("config"), "tools", "lazygit.yml")
      Snacks.lazygit({ configure = false, args = { "--use-config-file", config }, cwd = project and root.get(0) or vim.fn.getcwd() })
    end
  end
  map("<leader>gg", lazygit(true), "Lazygit (root)")
  map("<leader>gG", lazygit(false), "Lazygit (cwd)")
  map("<leader>sR", function() Snacks.picker.resume() end, "Resume picker")
  map("<leader>un", function() Snacks.notifier.hide() end, "Dismiss notifications")
end

local function setup_hints(text)
  local wk = require("which-key")
  wk.setup({ preset = "helix", icons = { mappings = not text, separator = text and ">" or nil,
    keys = text and { C = "Ctrl-", M = "Alt-", D = "Cmd-", S = "Shift-", CR = "Enter", Esc = "Esc", Space = "Space",
      Tab = "Tab", BS = "BS", Up = "Up", Down = "Down", Left = "Left", Right = "Right" } or nil } })
  local groups = { b = "buffer", c = "code", f = "file / find", g = "git", gh = "hunks", q = "quit / session",
    s = "search", sn = "messages", u = "UI", w = "windows", x = "diagnostics / quickfix", ["<tab>"] = "tabs" }
  local hints = {}
  for key, group in pairs(groups) do hints[#hints + 1] = { "<leader>" .. key, group = group } end
  wk.add(hints)
  map("<leader>?", function() wk.show({ global = false }) end, "Buffer-local keymaps")
end

function M.setup()
  local text = vim.g.work_text_icons == true or vim.g.work_text_icons == 1
  require("mini.icons").setup({ style = text and "ascii" or "glyph" })
  MiniIcons.mock_nvim_web_devicons()
  require("tokyonight").setup({ style = "moon", plugins = {
    all = false, auto = false, blink = true, bufferline = true, flash = true, gitsigns = true,
    ["grug-far"] = true, mini_icons = true, noice = true, snacks = true, trouble = true, ["which-key"] = true,
  } })
  require("catppuccin").setup({
    auto_integrations = false,
    integrations = {
      flash = true, gitsigns = true, grug_far = true, lsp_trouble = true, noice = true,
      snacks = { enabled = true }, which_key = true, mini = { enabled = true },
    },
    lsp_styles = { underlines = {
      errors = { "undercurl" }, warnings = { "undercurl" }, hints = { "undercurl" }, information = { "undercurl" },
    } },
  })
  vim.cmd.colorscheme("tokyonight")
  setup_snacks(text)
  setup_lines(text)
  setup_hints(text)
  picker_maps()
  require("noice").setup({
    routes = {
      { filter = { event = "msg_show", any = {
        { find = "%d+L, %d+B" }, { find = "after #%d+" }, { find = "before #%d+" },
      } }, view = "mini" },
    },
    presets = { bottom_search = true, command_palette = true, long_message_to_split = true },
    lsp = { override = { ["vim.lsp.util.convert_input_to_markdown_lines"] = true, ["vim.lsp.util.stylize_markdown"] = true } },
    cmdline = text and { format = { cmdline = { icon = ":" }, search_down = { icon = "/" }, search_up = { icon = "?" },
      filter = { icon = "!" }, lua = { icon = "Lua" }, help = { icon = "?" }, input = { icon = ">" } } } or nil,
  })
  map("<S-Enter>", function() require("noice").redirect(vim.fn.getcmdline()) end, "Redirect command output", "c")
  for key, delta in pairs({ ["<C-f>"] = 4, ["<C-b>"] = -4 }) do
    vim.keymap.set({ "n", "i", "s" }, key, function()
      if not require("noice.lsp").scroll(delta) then return key end
    end, { expr = true, silent = true, desc = "Scroll LSP documentation" })
  end
  for key, command in pairs({ l = "last", h = "history", a = "all", d = "dismiss", t = "pick" }) do
    map("<leader>sn" .. key, function() require("noice").cmd(command) end, "Messages: " .. command)
  end
end

return M
