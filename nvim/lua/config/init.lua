if vim.g.vscode then
else
  require("config.autosave")
  require("config.clipboard")
  require("config.lsp-keymaps")
  require("config.keymaps")
  require("config.filetypes")
  require("config.lazy")
  require("config.treesitter-highlight")
  require("config.focus-dim")
  require("config.options")
  require("config.indent")
  require("config.zenhan")
  require("config.diagnostics")
  require("config.unmodifiable")
end
