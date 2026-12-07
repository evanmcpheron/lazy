-- Invoked by the isolated launcher; defer until all native startup scripts ran.
local function run()
  local api = vim.api
  local function pass(s) print("PASS " .. s) end
  local function keys(input) api.nvim_feedkeys(vim.keycode(input), "mxt", false) end
  local function eventually(f, label) assert(vim.wait(4000, f, 30), label) end
  local config = vim.fs.normalize(vim.fn.stdpath("config"))
  assert(vim.uv.fs_realpath(vim.env.MYVIMRC) == vim.uv.fs_realpath(config .. "/init.lua"), "Unexpected init")
  local plugins = vim.json.decode(table.concat(vim.fn.readfile(config .. "/tools/plugins.json"), "\n"))
  for pkg, spec in pairs(plugins) do
    assert(vim.tbl_contains(vim.tbl_map(vim.fs.normalize, api.nvim_list_runtime_paths()), config .. "/" .. spec.directory), pkg)
  end
  pass("real init and native packages in " .. config)
  assert(vim.v.errmsg == "", vim.v.errmsg)
  assert(vim.g.colors_name == "tokyonight-moon" and vim.g.mapleader == " ")
  vim.cmd.colorscheme("catppuccin")
  assert(vim.g.colors_name:match("catppuccin"))
  vim.cmd.colorscheme("tokyonight")
  pass("TokyoNight and alternate Catppuccin")
  local fixture = vim.fn.tempname() .. " editing fixture"
  vim.fn.mkdir(fixture, "p")
  vim.cmd.cd(vim.fn.fnameescape(fixture))
  vim.fn.writefile({ "local quantity = 1234", "-- TODO: replenish", "return quantity" }, "sample.lua")
  vim.cmd.edit("sample.lua")
  local buf = api.nvim_get_current_buf()
  keys("gg0f1did")
  assert(api.nvim_get_current_line() == "local quantity = ", api.nvim_get_current_line())
  keys("A(<Esc>")
  assert(api.nvim_get_current_line():match("%(%)$"), "pair insertion")
  keys("gg0]t")
  assert(vim.fn.line(".") == 2, "TODO jump")
  keys("gg0gcc")
  assert(api.nvim_get_current_line():match("^%-%-"), "comment toggle")
  pass("mini.ai digits, mini.pairs, native gcc, TODO jump")
  keys("gg0squantity<CR>")
  assert(vim.fn.expand("<cword>") == "quantity", "Flash jump")
  pass("Flash jump")
  local path = require("plenary.path"):new(fixture, "sample.lua")
  assert(path:exists() and path:read():match("replenish"))
  pass("Plenary local I/O")
  vim.diagnostic.set(api.nvim_create_namespace("smoke"), buf, {
    { lnum = 0, col = 0, message = "Fixture warning", severity = vim.diagnostic.severity.WARN },
  })
  keys(" xx")
  eventually(function() return require("trouble").is_open({ mode = "diagnostics" }) end, "Trouble")
  require("trouble").close()
  pass("Trouble diagnostics")
  keys(" sr")
  eventually(function() return require("grug-far").is_instance_open(0) end, "grug-far")
  require("grug-far").get_instance(0):close()
  pass("grug-far search/replace panel")
  vim.api.nvim_set_current_buf(buf)
  vim.cmd("split")
  vim.cmd.write()
  local session = require("persistence")
  session.save()
  assert(vim.fn.filereadable(session.current()) == 1)
  vim.cmd("only")
  keys(" qs")
  assert(#api.nvim_tabpage_list_wins(0) >= 2, "session did not restore split")
  session.stop()
  pass("session write and Space qs restore")
  vim.cmd("help mini.ai")
  assert(vim.bo.filetype == "help" and api.nvim_buf_get_name(0):match("mini%-ai.txt"))
  pass("vendored help index")
  for k in pairs(package.loaded) do
    assert(k ~= "lazy" and k ~= "lazyvim" and not k:match("^lazy%.") and not k:match("^lazyvim%."), k)
  end
  for _, dir in ipairs(api.nvim_list_runtime_paths()) do
    local name = vim.fs.basename(dir):lower()
    assert(name ~= "lazy.nvim" and name ~= "lazyvim", dir)
  end
  assert(not _G.LazyVim and api.nvim_get_commands({}).Lazy == nil)
  pass("runtime/module isolation")
end

vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = function()
  vim.schedule(function()
    local ok, err = xpcall(run, debug.traceback)
    if not ok then io.stderr:write("\nFAIL " .. err .. "\n") end
    vim.cmd(ok and "qa!" or "cquit! 1")
  end)
end })
