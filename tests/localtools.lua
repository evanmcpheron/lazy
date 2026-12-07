-- Run after init.lua in an isolated test profile. The calling process owns exit status.
local api = vim.api
local function keys(input)
  api.nvim_feedkeys(vim.keycode(input), "mxt", false)
end

local root = vim.fn.tempname() .. " parser fixture"
assert(vim.fn.mkdir(root, "p") == 1)
local function edit(name, lines, lang)
  local path = root .. "/" .. name
  vim.fn.writefile(lines, path)
  vim.cmd.edit({ args = { path }, bang = true })
  local buf = api.nvim_get_current_buf()
  assert(vim.treesitter.highlighter.active[buf], lang .. " highlighter unavailable")
  local parser = vim.treesitter.get_parser(buf)
  assert(parser:lang() == lang and #parser:parse() > 0, "unexpected syntax tree for " .. name)
  local query = assert(vim.treesitter.query.get(lang, "highlights"))
  assert(query:iter_captures(parser:trees()[1]:root(), buf)(), "empty highlight captures for " .. name)
  print("PASS " .. lang .. " parsed and highlighted by " .. api.nvim_get_runtime_file("parser/" .. lang .. ".*", false)[1])
end

edit("library.ts", { "export const n = 12", "", "export function bump(a: number) {", "  return a + 1", "}" }, "typescript")
keys("gg0]f")
assert(api.nvim_win_get_cursor(0)[1] == 3, "next function motion")
assert(vim.bo.indentexpr:find("nvim%-treesitter") and vim.wo.foldmethod == "expr", "indent/fold setup")
print("PASS ]f and Tree-sitter fold/indent settings")

edit("component.tsx", { "const app = <View" }, "tsx")
keys("A><Esc>")
assert(api.nvim_get_current_line() == "const app = <View></View>", "JSX autoclose: " .. api.nvim_get_current_line())
print("PASS mapped JSX closing tag")
edit("javascript.js", { "export const total = 17" }, "javascript")
edit("plugin.lua", { "return { value = 13 }" }, "lua")

local registry = require("mason-registry")
local installs = registry.get_installed_package_names()
keys("<Space>cm")
assert(vim.wait(2000, function()
  return vim.bo.ft == "mason" and api.nvim_buf_line_count(0) > 8
end), "Mason panel")
local screen = table.concat(api.nvim_buf_get_lines(0, 0, -1, false), "\n")
assert(screen:find("mason.nvim", 1, true) and screen:find("Installed", 1, true), "Mason header")
assert(not screen:find("Uninstalled registries", 1, true), "Mason prompted to install registry")
for _, name in ipairs(installs) do
  assert(screen:find(name, 1, true), "Missing receipt in Mason UI: " .. name)
end
assert(not registry.sources.install_channel and not registry.system_sources.install_channel, "Mason has an active installer")
assert(not require("mason.settings").current.registry_cache.refresh, "Mason refresh enabled")
assert(not require("mason-lspconfig.settings").current.automatic_enable, "Mason LSP automatic activation enabled")
assert(#require("mason-lspconfig.settings").current.ensure_installed == 0, "Mason LSP automatic installation enabled")
assert(not package.loaded["nvim-treesitter.install"], "Tree-sitter installer loaded")
print(("PASS Mason UI %d local packages, %d installed server mappings"):format(#installs, #require("mason-lspconfig").get_installed_servers()))
