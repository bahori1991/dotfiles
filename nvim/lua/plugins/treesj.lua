-- =====================================================================================================
-- TITLE: Wansmer/treesj
-- ABOUT: Split/join blocks of code (arrays, objects, arguments, etc...)
-- LINKS: https://github.com/Wansmer/treesj
-- =====================================================================================================

return {
  "Wansmer/treesj",
  version = "*",
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  keys = {
    {
      "<leader>js",
      function()
        require("treesj").split()
      end,
      desc = "Split (TreeSJ)",
    },
    {
      "<leader>jj",
      function()
        require("treesj").join()
      end,
      desc = "Join (TreeSJ)",
    },
    {
      "<leader>jS",
      function()
        require("treesj").split({ split = { recursive = true } })
      end,
      desc = "Split Recursive (TreeSJ)",
    },
    {
      "<leader>jJ",
      function()
        require("treesj").join({ join = { recursive = true } })
      end,
      desc = "Join Recursive (TreeSJ)",
    },
  },
  opts = {
    use_default_keymaps = false,
    check_syntax_error = true,
    max_join_length = 120,
    cursor_behavior = "hold",
    notify = true,
    dot_repeat = false,
  },
}
