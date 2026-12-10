-- Woerterbuecher fuer `zg`:
--   global:  <nvim-config>/spell/de.utf-8.add  (in den dotfiles versioniert)
--   projekt: <git-root>/spell/de.utf-8.add     (nur wenn die Datei existiert, opt-in
--            via :SpellProject -- es werden keine Ordner ungefragt angelegt)
local M = {}

local FILE = "de.utf-8.add"

M.global = vim.fn.stdpath("config") .. "/spell/" .. FILE

---@param root string
function M.project(root)
  return root .. "/spell/" .. FILE
end

---@param buf integer
---@return string|nil
function M.project_for(buf)
  local root = vim.fs.root(buf, ".git")
  if not root then
    return nil
  end
  local path = M.project(root)
  return vim.uv.fs_stat(path) and path or nil
end

-- Liste der aktiven Woerterbuecher; `zg` schreibt ins erste, `2zg` ins zweite.
---@param buf integer
---@return string[]
function M.files_for(buf)
  local project = M.project_for(buf)
  return project and { project, M.global } or { M.global }
end

-- Woerter fuer ltex_plus: Vim haengt Flags an ("wort/!" = als falsch markiert),
-- LTeX will das blanke Wort. Fehlende Dateien werden uebersprungen.
---@param paths string[]
---@return string[]
function M.read_words(paths)
  local words = {}
  for _, path in ipairs(paths) do
    local ok, lines = pcall(vim.fn.readfile, path)
    if ok then
      for _, line in ipairs(lines) do
        local word = vim.trim(line):gsub("/.*$", "")
        if word ~= "" and not vim.startswith(word, "#") then
          words[#words + 1] = word
        end
      end
    end
  end
  return words
end

return M
