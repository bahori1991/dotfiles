-- =====================================================================================================
-- TITLE: typescriptreact.lua
-- ABOUT: enable tag-pair <CR> expansion
-- =====================================================================================================

if vim.g.vscode then
  return
end

require("config.tag-enter").setup()
require("config.tag-expand").setup()
