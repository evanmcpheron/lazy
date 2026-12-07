local o = vim.opt
o.termguicolors = true
o.background = "dark"
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.laststatus = 3
o.showmode = false
o.showtabline = 2
o.sidescrolloff = 8
o.scrolloff = 4
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.shiftround = true
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.inccommand = "nosplit"
o.grepprg = "rg --vimgrep"
o.grepformat = "%f:%l:%c:%m"
o.completeopt = { "menu", "menuone", "noselect" }
o.splitbelow = true
o.splitright = true
o.splitkeep = "screen"
o.wrap = false
o.linebreak = true
o.foldlevel = 99
o.list = true
o.listchars = { tab = "> ", trail = "·", nbsp = "+" }
o.fillchars:append({ eob = " " })
o.shortmess:append("Ics")
o.mouse = "a"
o.updatetime = 200
o.timeoutlen = 350
o.undofile = true
o.undolevels = 10000
o.confirm = true
o.virtualedit = "block"
o.smoothscroll = true
o.pumheight = 10
o.conceallevel = 2
o.winminwidth = 5
o.winborder = "rounded"
o.wildmode = "longest:full,full"
o.formatoptions = "jcroqlnt"
o.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }
if vim.fn.has("win32") == 1 or vim.env.DISPLAY or vim.env.WAYLAND_DISPLAY then o.clipboard = "unnamedplus" end

local group = vim.api.nvim_create_augroup("work_editing", {})
local function on(event, opts)
  opts.group = group
  vim.api.nvim_create_autocmd(event, opts)
end
on("TextYankPost", { callback = function() vim.highlight.on_yank() end })
on("BufReadPost", { callback = function(ev)
  local row = vim.api.nvim_buf_get_mark(ev.buf, '"')[1]
  if row > 1 and row <= vim.api.nvim_buf_line_count(ev.buf) and vim.bo[ev.buf].buftype == "" then
    vim.cmd.normal({ 'g`"', bang = true })
  end
end })
on("FileType", { pattern = { "help", "qf", "checkhealth", "startuptime", "lspinfo" }, callback = function(ev)
  vim.bo[ev.buf].buflisted = false
  vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true, desc = "Close window" })
end })
on("FileType", { pattern = { "markdown", "gitcommit" }, callback = function() vim.wo.wrap = true end })
on("BufWritePre", { callback = function(ev)
  if vim.bo[ev.buf].buftype == "" and not ev.match:match("^%w+://") then
    local dir = vim.fs.dirname(ev.match)
    if dir and dir ~= "" then vim.fn.mkdir(dir, "p") end
  end
end })
