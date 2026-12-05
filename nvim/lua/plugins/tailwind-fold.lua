-- =====================================================================================================
-- TITLE: razak17/tailwind-fold.nvim
-- ABOUT: Neovim plugin to conceal long class attributes
-- LINKS: https://github.com/razak17/tailwind-fold.nvim
-- =====================================================================================================

return {
  "razak17/tailwind-fold.nvim",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
  },
  ft = {
    "html",
    "javascriptreact",
    "typescriptreact",
  },
  opts = {
    highlight = {
      fg = "#38bdf8",
    },
  },
  config = function(_, opts)
    require("tailwind-fold").setup(opts)
    vim.api.nvim_set_hl(0, "TailwindConceal", opts.highlight)
  end,
}
