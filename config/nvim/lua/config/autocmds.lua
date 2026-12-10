-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here

vim.api.nvim_create_autocmd("BufWinEnter", {
  group = vim.api.nvim_create_augroup("snacks_explorer_autorefresh", { clear = true }),
  callback = function(event)
    local picker = Snacks.picker.get({ source = "explorer" })[1]
    if not picker or picker:cwd() == LazyVim.root() then
      return
    end
    -- Variant 1: change directory
    local A = require("snacks.explorer.actions")
    pcall(function()
      picker:set_cwd(vim.fn.expand("%:p:h"))
      A.actions.explorer_update(picker)
    end)
    -- Variant 2: reveal the buffer/file
    -- local E = require 'snacks.explorer'
    -- E.reveal(event.buf)
  end,
})

-- Woerterbuch fuer `zg`: global, oder pro Repo falls <git-root>/spell/de.utf-8.add
-- existiert (siehe config/spellfile.lua). Legt keine Ordner an.
local spellfile = require("config.spellfile")

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("project_spellfile", { clear = true }),
  pattern = { "typst", "markdown", "text", "plaintex", "tex" },
  callback = function(event)
    vim.bo[event.buf].spellfile = table.concat(spellfile.files_for(event.buf), ",")
  end,
})

-- Opt-in: Projekt-Woerterbuch im aktuellen Repo anlegen und aktivieren.
vim.api.nvim_create_user_command("SpellProject", function()
  local root = vim.fs.root(0, ".git")
  if not root then
    vim.notify("SpellProject: kein Git-Repo", vim.log.levels.WARN)
    return
  end
  local path = spellfile.project(root)
  if vim.fn.mkdir(vim.fs.dirname(path), "p") == 0 or vim.fn.writefile({}, path, "a") ~= 0 then
    vim.notify("SpellProject: konnte " .. path .. " nicht anlegen", vim.log.levels.ERROR)
    return
  end
  vim.bo.spellfile = table.concat(spellfile.files_for(0), ",")
  vim.notify("Projekt-Woerterbuch: " .. path .. " (zg = Projekt, 2zg = global)")
end, { desc = "Create and use <git-root>/spell/de.utf-8.add" })
