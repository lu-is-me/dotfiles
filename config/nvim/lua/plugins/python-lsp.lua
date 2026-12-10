-- One Python type checker per project, chosen from the repo's own config:
--   ty.toml       or [tool.ty]      in pyproject.toml -> ty
--   pyrefly.toml  or [tool.pyrefly] in pyproject.toml -> pyrefly
--   neither (or both)                                 -> DEFAULT
-- Running both at once breaks inlay hints: each server keeps its own hint set and
-- the slower one's stale columns get drawn after format-on-save
-- ("inlay_hint.lua: Invalid 'col': out of range").

local DEFAULT = "ty" -- the checker for repos that don't say; "ty" or "pyrefly"
local CHECKERS = { "ty", "pyrefly" }
local ROOT_MARKERS = {
  "ty.toml",
  "pyrefly.toml",
  "pyproject.toml",
  "setup.py",
  "setup.cfg",
  "requirements.txt",
  "Pipfile",
  ".git",
}

---@param path string
---@return string? contents, nil if the file is missing or unreadable
local function read_file(path)
  local file = io.open(path, "r")
  if not file then
    return nil
  end
  local ok, contents = pcall(file.read, file, "*a")
  file:close()
  return ok and contents or nil
end

---@param root string
---@param checker string
---@return boolean
local function configures(root, checker)
  if vim.uv.fs_stat(root .. "/" .. checker .. ".toml") then
    return true
  end
  local pyproject = read_file(root .. "/pyproject.toml")
  -- `[tool.ty]` as well as subtables such as `[tool.ty.rules]`
  return pyproject ~= nil and pyproject:find("%[tool%." .. checker .. "[%]%.]") ~= nil
end

---@param root string?
---@return string
local function checker_for(root)
  if not root then
    return DEFAULT
  end
  local configured = vim.tbl_filter(function(checker)
    return configures(root, checker)
  end, CHECKERS)
  if #configured == 1 then
    return configured[1]
  end
  return DEFAULT
end

---@param checker string
---@return fun(bufnr: integer, on_dir: fun(root_dir?: string))
local function root_dir_for(checker)
  return function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, ROOT_MARKERS)
    if checker_for(root) == checker then
      on_dir(root)
    end
  end
end

if not vim.tbl_contains(CHECKERS, DEFAULT) then
  vim.notify(
    ("python-lsp.lua: DEFAULT %q is not one of %s"):format(DEFAULT, table.concat(CHECKERS, ", ")),
    vim.log.levels.ERROR
  )
end

return {
  "neovim/nvim-lspconfig",
  opts = function(_, opts)
    opts.servers = opts.servers or {}
    for _, checker in ipairs(CHECKERS) do
      opts.servers[checker] = vim.tbl_extend("force", opts.servers[checker] or {}, {
        enabled = true,
        root_dir = root_dir_for(checker),
      })
    end
  end,
}
