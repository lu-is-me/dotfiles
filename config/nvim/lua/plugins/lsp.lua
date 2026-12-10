return {
  "neovim/nvim-lspconfig",
  opts = function(_, opts)
    opts.servers = opts.servers or {}
    opts.servers["*"] = opts.servers["*"] or {}
    opts.servers["*"].keys = opts.servers["*"].keys or {}
    table.insert(opts.servers["*"].keys, {
      "gV",
      function()
        vim.cmd("vsplit")
        vim.lsp.buf.definition()
      end,
      desc = "Open definition in split",
      has = "definition", -- only set if server supports it
    })

    opts.servers.qmlls = {
      cmd = { "qmlls", "-E" },
    }
    opts.servers.tinymist = {
      single_file_support = true,
      settings = {
        formatterMode = "typstyle",
      },
    }

    -- LanguageTool als LSP: Grammatik + Rechtschreibung fuer typst/markdown/tex.
    -- Teilt sich die Woerterbuecher mit Neovims `zg` (siehe config/spellfile.lua):
    -- global + ggf. <git-root>/spell/de.utf-8.add. Nach einem `zg` :LspRestart ltex_plus.
    opts.servers.ltex_plus = {
      -- Das dokumentierte ":/pfad/datei"-Syntax fuer externe Woerterbuecher ist ein
      -- Feature der VS-Code-Extension, nicht des Servers -- ueber LSP wird es still
      -- ignoriert. Also selbst einlesen und die Woerter inline uebergeben.
      --
      -- Muss in before_init passieren: der Projektpfad steht erst beim Serverstart
      -- fest, die Settings aber schon zum Initialize. Die vorhandene Tabelle wird
      -- in-place ergaenzt -- ein Ersetzen wuerde `client.settings` nicht treffen.
      before_init = function(_, config)
        local spellfile = require("config.spellfile")
        local paths = { spellfile.global }
        if config.root_dir then
          table.insert(paths, 1, spellfile.project(config.root_dir))
        end
        config.settings.ltex.dictionary = { ["de-CH"] = spellfile.read_words(paths) }
      end,
      settings = {
        ltex = {
          language = "de-CH",
          -- "edit" pruefte bei jedem Tastendruck -- zu langsam fuer lange Dokumente.
          checkFrequency = "save",
          additionalRules = { enablePickyRules = true },
          disabledRules = {
            ["de-CH"] = { "WHITESPACE_RULE" },
          },
        },
      },
    }
  end,
}
