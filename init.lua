-- Load the same local package set even if the host has another Neovim profile.
if vim.fn.has("nvim-0.11.6") == 0 then
  error("This configuration requires Neovim 0.11.6")
end
local config = vim.fn.stdpath("config")
local runtime = { config, vim.env.VIMRUNTIME }
for _, dir in ipairs(vim.opt.runtimepath:get()) do
  if vim.fs.normalize(dir):match("/lib%d*/nvim$") then
    table.insert(runtime, dir) -- Neovim's compiled-in parser directory on Unix
  end
end
if vim.env.NVIM_WORK_SITE and vim.env.NVIM_WORK_SITE ~= "" then
  table.insert(runtime, vim.env.NVIM_WORK_SITE)
end
table.insert(runtime, config .. "/after")
vim.opt.runtimepath = runtime
vim.opt.packpath = { config, vim.env.VIMRUNTIME }
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.work_text_icons = vim.env.NVIM_WORK_ICONS ~= "nerd"
vim.g.autoformat = true
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0

-- :packadd! exposes modules and after/ directories without sourcing plugin/
-- twice. Neovim sources the startup scripts in its normal post-init phase.
for name, kind in vim.fs.dir(config .. "/pack/work/start") do
  if kind == "directory" then vim.cmd.packadd({ name, bang = true }) end
end
require("config.options")
require("plugins.localtools").setup()
require("plugins.ui").setup()
require("plugins.editing").setup()
require("plugins.language").setup()
require("config.keymaps")
