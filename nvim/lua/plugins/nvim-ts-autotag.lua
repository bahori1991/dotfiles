-- =====================================================================================================
-- TITLE: nvim-ts-autotag
-- ABOUT: Use treesitter to autoclose and autorename html tag
-- LINKS: https://github.com/windwp/nvim-ts-autotag
-- =====================================================================================================

return {
  "windwp/nvim-ts-autotag",
  cond = not vim.g.vscode,
  opts = {
    opts = {
      enable_close = true,
      enable_rename = true,
      enable_close_on_slash = true,
    },
  },
}
