-- =====================================================================================================
-- TITLE: lewis6991/gitsigns.nvim
-- ABOUT: Git diff signs in sign column
-- LINKS: https://github.com/lewis6991/gitsigns.nvim
-- =====================================================================================================

return {
  "lewis6991/gitsigns.nvim",
  event = "BufReadPre",
  opts = {
    signcolumn = true,
    numhl = true,
    attach_to_untracked = true,
  },
}
