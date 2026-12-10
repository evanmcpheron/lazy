local M = {}
local api = vim.api
local ts_filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" }

local function executable(variable, name)
  local windows = vim.fn.has("win32") == 1
  local path = vim.fn.exepath(vim.env[variable] or (name .. (windows and ".exe" or "")))
  if path ~= "" and (not windows or path:lower():match("%.exe$")) then return path end
  -- Mason's Windows entry point can be a .cmd shim. Use the approved package
  -- executable directly so process creation never needs shell interpolation.
  if windows and not vim.env[variable] and name == "lua-language-server" and vim.env.MASON then
    local packaged = vim.fs.joinpath(vim.env.MASON, "packages/lua-language-server/bin/lua-language-server.exe")
    if vim.fn.executable(packaged) == 1 then return packaged end
  end
end

local function nearest(markers)
  return function(buf, attach)
    local file = api.nvim_buf_get_name(buf)
    if file ~= "" and vim.bo[buf].buftype == "" then
      attach(require("config.root").find(buf, markers) or vim.fs.dirname(file))
    end
  end
end

local function setup_completion()
  local draw = { treesitter = { "lsp" } }
  if vim.g.work_text_icons then
    draw.columns = { { "label", "label_description", gap = 1 }, { "kind" } }
  end
  local cmp = require("blink.cmp")
  cmp.setup({
    fuzzy = { implementation = "lua", prebuilt_binaries = { download = false } },
    keymap = { preset = "enter", ["<C-y>"] = { "select_and_accept" } },
    completion = {
      menu = { draw = draw },
      documentation = { auto_show = true, auto_show_delay_ms = 200 },
    },
    cmdline = {
      keymap = { preset = "cmdline", ["<Left>"] = false, ["<Right>"] = false },
      completion = {
        menu = { auto_show = function() return vim.fn.getcmdtype() == ":" end },
        list = { selection = { preselect = false } },
        ghost_text = { enabled = true },
      },
    },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
      per_filetype = { lua = { inherit_defaults = true, "lazydev" } },
      providers = { lazydev = { name = "Lua modules", module = "lazydev.integrations.blink", score_offset = 90 } },
    },
  })
  vim.lsp.config("*", {
    capabilities = cmp.get_lsp_capabilities({
      workspace = { fileOperations = { didRename = true, willRename = true } },
    }),
  })
end

local function missing(pattern, message)
  api.nvim_create_autocmd("FileType", {
    pattern = pattern, once = true,
    callback = function() vim.schedule(function() vim.notify_once(message, vim.log.levels.WARN) end) end,
  })
end

local function setup_servers()
  local node = executable("NVIM_NODE", "node")
  local config_dir = vim.fn.stdpath("config")
  local script = vim.fs.joinpath(config_dir, "node_modules", "@vtsls", "language-server", "bin", "vtsls.js")
  if not node then
    missing(ts_filetypes, "TypeScript LSP requires Node.js 18+ on PATH or NVIM_NODE set to node.exe.")
  elseif vim.fn.filereadable(script) == 0 then
    missing(ts_filetypes, "To enable TypeScript LSP, run npm ci in " .. config_dir .. " and restart Neovim.")
  else
    vim.lsp.config("vtsls", {
      cmd = { node, script, "--stdio" },
      filetypes = ts_filetypes,
      root_dir = nearest({ "tsconfig.json", "jsconfig.json", "package.json", ".git" }),
      settings = {
        typescript = { disableAutomaticTypeAcquisition = true, suggest = { completeFunctionCalls = true } },
        javascript = { suggest = { completeFunctionCalls = true } },
        vtsls = {
          autoUseWorkspaceTsdk = true,
          enableMoveToFileCodeAction = true,
          experimental = { completion = { enableServerSideFuzzyMatch = true } },
        },
      },
      before_init = function(_, config)
        -- A nested package can share a hoisted SDK with its parent workspace.
        local tsserver = vim.fs.find("node_modules/typescript/lib/tsserver.js", { path = config.root_dir, upward = true })[1]
        if tsserver then
          config.settings.typescript.tsdk = vim.fs.dirname(tsserver)
        end
      end,
    })
    vim.lsp.enable("vtsls")
  end

  require("lazydev").setup({ integrations = { lspconfig = false, cmp = false } })
  local lua_ls = executable("NVIM_LUA_LS", "lua-language-server")
  if lua_ls then
    vim.lsp.config("lua_ls", {
      cmd = { lua_ls, "--logpath=" .. vim.fs.joinpath(vim.fn.stdpath("log"), "lua_ls"),
        "--metapath=" .. vim.fs.joinpath(vim.fn.stdpath("cache"), "lua_ls", "meta") },
      root_dir = nearest({ ".luarc.json", ".luarc.jsonc", "stylua.toml", ".stylua.toml", "init.lua", ".git" }),
      settings = { Lua = {
        workspace = { checkThirdParty = false, ignoreDir = { ".git", "node_modules", "pack", "vendor" } },
        completion = { callSnippet = "Replace" },
        hint = { enable = true, paramName = "Disable", semicolon = "Disable", arrayIndex = "Disable" },
      } },
    })
    vim.lsp.enable("lua_ls")
  else
    missing("lua", "Lua LSP requires LuaLS 3.18.2 on PATH or NVIM_LUA_LS set to its executable.")
  end
end

local function attach(event)
  local client = assert(vim.lsp.get_client_by_id(event.data.client_id))
  local function map(key, action, description, modes)
    vim.keymap.set(modes or "n", key, action, { buffer = event.buf, desc = description, nowait = true })
  end
  map("gd", Snacks.picker.lsp_definitions, "Go to definition")
  map("gr", Snacks.picker.lsp_references, "References")
  map("gy", Snacks.picker.lsp_type_definitions, "Go to type definition")
  map("gI", Snacks.picker.lsp_implementations, "Go to implementation")
  map("gD", Snacks.picker.lsp_declarations, "Go to declaration")
  map("K", vim.lsp.buf.hover, "Hover documentation")
  map("gK", vim.lsp.buf.signature_help, "Signature help")
  map("<C-k>", vim.lsp.buf.signature_help, "Signature help", "i")
  map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
  map("<leader>cR", Snacks.rename.rename_file, "Rename file")
  map("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "x" })
  map("<leader>cA", function() vim.lsp.buf.code_action({ context = { only = { "source" } } }) end, "Source actions")
  map("<leader>cl", Snacks.picker.lsp_config, "LSP information")
  map("<leader>ss", Snacks.picker.lsp_symbols, "Document symbols")
  map("<leader>sS", Snacks.picker.lsp_workspace_symbols, "Workspace symbols")
  if client:supports_method("textDocument/documentHighlight", event.buf) then
    map("]]", function() Snacks.words.jump(vim.v.count1) end, "Next reference")
    map("[[", function() Snacks.words.jump(-vim.v.count1) end, "Previous reference")
  end
  if client:supports_method("textDocument/inlayHint", event.buf) then
    vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
  end
  if client.name == "vtsls" then
    local function locations(command, include_position)
      return function()
        local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
        local arguments = { params.textDocument.uri }
        if include_position then arguments[2] = params.position end
        client:exec_cmd({ command = command, title = command, arguments = arguments }, nil, function(err, results)
          if err then return vim.notify(err.message, vim.log.levels.ERROR) end
          if not results or #results == 0 then return vim.notify("No locations found") end
          if #results == 1 then
            vim.lsp.util.show_document(results[1], client.offset_encoding, { focus = true })
          else
            vim.fn.setqflist({}, " ", { title = command, items = vim.lsp.util.locations_to_items(results, client.offset_encoding) })
            Snacks.picker.qflist()
          end
        end)
      end
    end
    map("gD", locations("typescript.goToSourceDefinition", true), "Go to source definition")
    map("gR", locations("typescript.findAllFileReferences", false), "File references")
    local actions = {
      co = { "source.organizeImports", "Organize imports" },
      cM = { "source.addMissingImports.ts", "Add missing imports" },
      cu = { "source.removeUnused.ts", "Remove unused declarations" },
      cD = { "source.fixAll.ts", "Fix diagnostics" },
    }
    for key, action in pairs(actions) do
      map("<leader>" .. key, function()
        vim.lsp.buf.code_action({ context = { only = { action[1] } }, apply = true })
      end, action[2])
    end
    map("<leader>cV", function()
      client:exec_cmd({ command = "typescript.selectTypeScriptVersion", title = "Select SDK" })
    end, "Select TypeScript SDK")
  end
end

function M.setup()
  setup_completion()
  api.nvim_create_autocmd("LspAttach", { callback = attach })
  setup_servers()
  require("plugins.format").setup()
end

return M
