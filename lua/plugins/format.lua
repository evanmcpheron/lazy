local M = {}

function M.setup()
  local conform = require("conform")
  conform.setup({
    default_format_opts = { lsp_format = "fallback", timeout_ms = 3000 },
    formatters_by_ft = { lua = { "stylua" }, sh = { "shfmt" }, fish = { "fish_indent" } },
    formatters = { injected = { options = { ignore_errors = true } } },
    format_on_save = function(buf)
      local enabled = vim.b[buf].autoformat
      if enabled == nil then enabled = vim.g.autoformat end
      if enabled ~= false and vim.bo[buf].buftype == "" then return {} end
    end,
  })
  vim.keymap.set({ "n", "x" }, "<leader>cf", function() conform.format() end, { desc = "Format buffer or selection" })
  vim.keymap.set({ "n", "x" }, "<leader>cF", function()
    conform.format({ formatters = { "injected" }, lsp_format = "never" })
  end, { desc = "Format injected language" })

  local lint = require("lint")
  lint.linters_by_ft = { fish = { "fish" }, sh = { "shellcheck" } }
  vim.api.nvim_create_autocmd({ "FileType", "BufWritePost", "InsertLeave" }, {
    callback = function(ev)
      if vim.bo[ev.buf].buftype ~= "" then return end
      vim.api.nvim_buf_call(ev.buf, function()
        for _, name in ipairs(lint.linters_by_ft[vim.bo.filetype] or {}) do
          if vim.fn.executable(name) == 1 then lint.try_lint(name) end
        end
      end)
    end,
  })
end

return M
