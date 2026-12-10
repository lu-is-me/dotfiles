-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.g.mapleader = " "

vim.opt.fileencoding = "utf-8"

vim.opt.number = true -- line numbers

vim.opt.title = true
vim.opt.autoindent = true
vim.opt.hlsearch = true
vim.opt.scrolloff = 10
vim.opt.showcmd = true
vim.opt.autowrite = true

vim.opt.ignorecase = true -- makes searche case insensitive

-- Rechtschreibpruefung: deutsch + englisch (Fachbegriffe wie "Container", "Node")
-- Region "ch": Schweizer Rechtschreibung, kein scharfes s ("Strasse" statt "Straße").
-- Nur deutsch: { "de_ch" }. LazyVim aktiviert `spell` bereits fuer typst/markdown/text.
vim.opt.spelllang = { "de_ch", "en" }
vim.opt.spelloptions:append("camel") -- CamelCase in Woerter zerlegen

-- Clipboard with a read timeout. wl-paste blocks until the app that owns the
-- clipboard sends the data; a frozen owner makes it wait forever, and nvim
-- freezes with it on its first clipboard read (LazyVim uses unnamedplus).
-- Same commands as the built-in wl-clipboard provider, plus `timeout`.
if vim.env.WAYLAND_DISPLAY and vim.fn.executable("wl-paste") == 1 then
  local paste_timeout = { "timeout", "1" }
  vim.g.clipboard = {
    name = "wl-clipboard (timeout)",
    copy = {
      ["+"] = { "wl-copy", "--type", "text/plain" },
      ["*"] = { "wl-copy", "--primary", "--type", "text/plain" },
    },
    paste = {
      ["+"] = vim.list_extend(vim.deepcopy(paste_timeout), { "wl-paste", "--no-newline" }),
      ["*"] = vim.list_extend(vim.deepcopy(paste_timeout), { "wl-paste", "--no-newline", "--primary" }),
    },
    cache_enabled = 1,
  }
end

vim.g.snacks_animate = false
vim.g.ai_cmp = false -- remove ai completion from regular completion menu

-- Auto root folder detection
-- vim.g.root_spec = { "cwd" }
vim.g.root_spec = { { "uv.lock", ".git" }, "lsp", "cwd" }
vim.g.root_lsp_ignore = { "copilot", "basedpyright", "pyright", "ruff" }

vim.g.lazyvim_python_lsp = "pyrefly"
-- vim.g.lazyvim_python_lsp = "basedpyright"
