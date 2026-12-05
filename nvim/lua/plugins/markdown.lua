-- =====================================================================================================
-- TITLE: tadmccorkle/markdown.nvim
-- ABOUT: Configurable tools for working with markdown files in Neovim
-- LINKS: https://github.com/tadmccorkle/markdown.nvim
-- =====================================================================================================

return {
  "tadmccorkle/markdown.nvim",
  cond = not vim.g.vscode,
  ft = "markdown",
  opts = {
    mappings = {
      inline_surround_delete = "<leader>mD",
      inline_surround_change = "<leader>mC",
    },
  },
}
