-- =====================================================================================================
-- TITLE: folke/todo-comments.nvim
-- ABOUT: Highlights TODO/FIX/NOTE comments and searches them across the workspace via Telescope
-- LINKS: https://github.com/folke/todo-comments.nvim
-- =====================================================================================================

return {
  "folke/todo-comments.nvim",
  dependencies = { "nvim-lua/plenary.nvim", "nvim-telescope/telescope.nvim" },
  event = { "BufReadPost", "BufNewFile" },
  cmd = { "TodoTelescope" },
  keys = {
    {
      "<leader>ft",
      function()
        local file = vim.api.nvim_buf_get_name(0)
        if file == "" then
          vim.notify("Buffer has no file name", vim.log.levels.WARN)
          return
        end
        require("telescope").extensions["todo-comments"].todo({ search_dirs = { file } })
      end,
      desc = "TODO Comments in current file (Telescope)",
    },
    {
      "<leader>fT",
      "<cmd>TodoTelescope<cr>",
      desc = "TODO Comments in project (Telescope)",
    },
  },
  opts = {
    search = {
      args = {
        "--color=never",
        "--no-heading",
        "--with-filename",
        "--line-number",
        "--column",
        "--glob",
        "!**/plugins/todo-comments.lua",
      },
    },
  },
  init = function()
    vim.keymap.set("ia", "fix:", "FIX:", { desc = "Expand fix: to FIX:" })
    vim.keymap.set("ia", "todo:", "TODO:", { desc = "Expand todo: to TODO:" })
    vim.keymap.set("ia", "hack:", "HACK:", { desc = "Expand hack: to HACK:" })
    vim.keymap.set("ia", "warn:", "WARN:", { desc = "Expand warn: to WARN:" })
    vim.keymap.set("ia", "perf:", "PERF:", { desc = "Expand perf: to PERF:" })
    vim.keymap.set("ia", "note:", "NOTE:", { desc = "Expand note: to NOTE:" })
    vim.keymap.set("ia", "test:", "TEST:", { desc = "Expand test: to TEST:" })
  end,
  config = function(_, opts)
    require("todo-comments").setup(opts)
    pcall(require("telescope").load_extension, "todo-comments")
  end,
}
