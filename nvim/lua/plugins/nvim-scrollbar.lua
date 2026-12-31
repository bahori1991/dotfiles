-- =====================================================================================================
-- TITLE: petertrho/nvim-scrollbar
-- ABOUT: Scrollbar for editor windows
-- LINKS: https://github.com/petertrho/nvim-scrollbar
-- =====================================================================================================

return {
  "petertriho/nvim-scrollbar",
  event = "BufReadPost",
  opts = {
    providers = {
      diagnostic = true,
      marks = false,
    },
    exclude = {
      filetypes = {
        "NvimTree",
        "TelescopePrompt",
        "noice",
        "notify",
        "lazy",
        "mason",
        "which-key",
      },
      buftypes = { "terminal", "prompt" },
    },
  },
}
