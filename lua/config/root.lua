local M = {}
local markers = { "tsconfig.json", "jsconfig.json", "package.json", ".luarc.json", ".git" }

local function is_project(dir, names)
  for _, name in ipairs(names) do
    local path = vim.fs.joinpath(dir, name)
    local stat = vim.uv.fs_stat(path)
    if stat then
      -- A worktree uses a .git file. Some sandboxes create empty .git
      -- directories on every writable root. Only a repository has HEAD.
      if name ~= ".git" or stat.type == "file" or vim.uv.fs_stat(vim.fs.joinpath(path, "HEAD")) then
        return true
      end
    end
  end
  return false
end

function M.find(buf, names)
  buf = buf or 0
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" or vim.bo[buf].buftype ~= "" then return nil end
  local dir = vim.fs.dirname(vim.fs.normalize(name))
  if is_project(dir, names or markers) then return dir end
  for parent in vim.fs.parents(dir) do
    if is_project(parent, names or markers) then return parent end
  end
end

function M.get(buf, names)
  buf = buf or 0
  local project = M.find(buf, names)
  if project then return project end
  local cwd = vim.fs.normalize(vim.fn.getcwd())
  local file = vim.api.nvim_buf_get_name(buf)
  if file == "" or vim.bo[buf].buftype ~= "" then return cwd end
  local dir = vim.fs.dirname(vim.fs.normalize(file))
  return vim.fs.relpath(cwd, dir) and cwd or dir
end

return M
