local M = {}

local function setup_mason()
  local root = vim.env.NVIM_WORK_MASON or (vim.fn.stdpath("data") .. "/mason")
  local regs = {}
  -- Only expose catalog metadata if both parts of an existing snapshot are present.
  -- Pinning the snapshot also makes upstream's explicit update check a local no-op.
  local dir = root .. "/registries/github/mason-org/mason-registry/"
  if vim.fn.filereadable(dir .. "registry.json") == 1 and vim.fn.filereadable(dir .. "info.json") == 1 then
    local ok, info = pcall(vim.json.decode, table.concat(vim.fn.readfile(dir .. "info.json"), "\n"))
    if ok and type(info) == "table" and type(info.version) == "string" and info.version:match("^[%w_.%-]+$") then
      regs = { "github:mason-org/mason-registry@" .. info.version }
    end
  end
  local keys = {}
  for _, action in ipairs({
    "install_package", "update_package", "update_all_packages", "uninstall_package",
    "check_package_version", "check_outdated_packages",
  }) do
    keys[action] = "<Plug>(offline-" .. action .. ")"
  end
  require("mason").setup({
    install_root_dir = root,
    PATH = "append",
    registries = regs,
    system_registries = {},
    providers = {},
    registry_cache = { refresh = false },
    firewall = { enabled = false, auto_managed = false },
    ui = {
      border = "rounded",
      check_outdated_packages_on_open = false,
      keymaps = keys,
      icons = vim.g.work_text_icons and {
        package_installed = "+", package_pending = "*", package_uninstalled = "-",
      } or nil,
    },
  })
  require("mason-lspconfig").setup({ ensure_installed = {}, automatic_enable = false })
  vim.keymap.set("n", "<leader>cm", "<cmd>Mason<cr>", { desc = "Mason (local tools)" })
end

local function enable_moves(buf)
  local moves = require("nvim-treesitter-textobjects.move")
  for key, capture in pairs({ f = "function.outer", a = "parameter.inner", c = "class.outer" }) do
    local object = capture:match("^%w+")
    for bracket, direction in pairs({ ["["] = "previous", ["]"] = "next" }) do
      for letter, edge in pairs({ [key] = "start", [key:upper()] = "end" }) do
        local lhs = bracket .. letter
        vim.keymap.set({ "n", "x", "o" }, lhs, function()
          if key == "c" and vim.wo.diff then
            vim.cmd.normal({ vim.v.count1 .. lhs, bang = true })
            return
          end
          moves["goto_" .. direction .. "_" .. edge]("@" .. capture)
        end, { buffer = buf, desc = direction .. " " .. object .. " " .. edge })
      end
    end
  end
end

local function has_query(lang, name)
  local ok, query = pcall(vim.treesitter.query.get, lang, name)
  if not ok then
    vim.notify_once(("Tree-sitter %s/%s: %s"):format(lang, name, query), vim.log.levels.WARN)
  end
  return ok and query ~= nil
end

local function attach(ev)
  local lang = vim.treesitter.language.get_lang(ev.match)
  if not lang or not lang:match("^[%w_]+$") then return end
  local ok, loaded = pcall(vim.treesitter.language.add, lang)
  if not ok or not loaded then
    if vim.tbl_contains({ "javascript", "typescript", "tsx", "lua" }, lang) then
      vim.notify_once(("Tree-sitter %s parser unavailable. See docs/LOCALTOOLS.md."):format(lang), vim.log.levels.WARN)
    end
    return
  end
  if has_query(lang, "highlights") then
    local started, err = pcall(vim.treesitter.start, ev.buf, lang)
    if not started then vim.notify_once(tostring(err), vim.log.levels.WARN) end
  end
  if has_query(lang, "indents") then
    vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
  if has_query(lang, "folds") then
    vim.wo.foldmethod = "expr"
    vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
  end
  if has_query(lang, "textobjects") then enable_moves(ev.buf) end
end

function M.setup()
  setup_mason()
  vim.opt.rtp:prepend(vim.fn.stdpath("config") .. "/pack/work/start/nvim-treesitter/runtime")
  require("nvim-treesitter").setup()
  require("nvim-treesitter-textobjects").setup({ move = { set_jumps = true } })
  require("nvim-ts-autotag").setup({})
  local group = vim.api.nvim_create_augroup("work_local_tools", { clear = true })
  vim.api.nvim_create_autocmd("FileType", { group = group, callback = attach })
end

return M
