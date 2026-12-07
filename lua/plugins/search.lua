-- Snacks supplies the picker, matcher, preview and file-opening actions.
-- These finders are only used on machines without the normal search tools.
local M = {}

local function walk(root, hidden, visit, checkpoint)
  local function scan(dir)
    local handle = vim.uv.fs_scandir(dir)
    if not handle then return end
    while true do
      local name, kind = vim.uv.fs_scandir_next(handle)
      if not name then break end
      checkpoint()
      if name ~= ".git" and name ~= "node_modules" and (hidden or name:sub(1, 1) ~= ".") then
        local path = vim.fs.joinpath(dir, name)
        if kind == "directory" then
          scan(path)
        elseif kind == "file" then
          visit(path)
        end
      end
    end
  end
  scan(root)
end

local function files(opts, ctx)
  local cwd = ctx.filter.cwd
  return function(add)
    local checkpoint = require("snacks.picker.util.async").yielder()
    walk(cwd, opts.hidden, function(path)
      local name = vim.fs.relpath(cwd, path) or path
      add({ file = name, cwd = cwd, text = name })
    end, checkpoint)
  end
end

local function grep(opts, ctx)
  local cwd, query = ctx.filter.cwd, ctx.filter.search
  if query == "" then return {} end
  local names = {}
  if opts.buffers then
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.bo[buf].buflisted then names[#names + 1] = vim.api.nvim_buf_get_name(buf) end
    end
  end
  local ignorecase = query == query:lower()
  return function(add)
    local checkpoint = require("snacks.picker.util.async").yielder()
    local function search(path)
      local stat = vim.uv.fs_stat(path)
      if not stat or stat.type ~= "file" or stat.size > 1024 * 1024 then return end
      local handle = io.open(path, "rb")
      if not handle then return end
      local content = handle:read("*a")
      handle:close()
      if not content or content:find("%z") then return end
      local row, name = 0, vim.fs.relpath(cwd, path) or path
      for line in (content .. "\n"):gmatch("([^\n]*)\n") do
        checkpoint()
        row = row + 1
        line = line:gsub("\r$", "")
        local column = (ignorecase and line:lower() or line):find(query, 1, true)
        if column then
          add({ file = path, pos = { row, column - 1 }, line = line, text = name .. ":" .. row .. ": " .. line })
        end
      end
    end
    if opts.buffers then
      for _, file in ipairs(names) do search(file) end
    else
      walk(cwd, opts.hidden, search, checkpoint)
    end
  end
end

function M.sources()
  local have_rg = vim.fn.executable("rg") == 1
  local have_fd = vim.fn.executable("fd") == 1 or vim.fn.executable("fdfind") == 1
  local result = {
    files = { exclude = { "node_modules" }, args = { "--no-require-git" } },
    grep = { exclude = { "node_modules" }, args = { "--no-require-git" } },
    grep_word = { exclude = { "node_modules" }, args = { "--no-require-git", "--word-regexp" } },
    explorer = { git_status = vim.fn.executable("git") == 1 },
  }
  if not have_fd and not have_rg then
    result.files.finder = files
    result.files.supports_live = false
  end
  if not have_rg then
    result.grep.finder = grep
    result.grep_word.finder = grep
    result.grep_buffers = { finder = grep }
  end
  return result
end

return M
