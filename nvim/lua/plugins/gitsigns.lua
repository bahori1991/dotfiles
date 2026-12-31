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
    current_line_blame = false,
    on_attach = function(bufnr)
      local gs = package.loaded.gitsigns
      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
      end
      local function range()
        local s, e = vim.fn.line("v"), vim.fn.line(".")
        return { math.min(s, e), math.max(s, e) }
      end

      map("n", "]h", function()
        gs.nav_hunk("next")
      end, "Next hunk (gitsigns)")
      map("n", "[h", function()
        gs.nav_hunk("prev")
      end, "Prev hunk (gitsigns)")
      map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<cr>", "Select hunk (gitsigns)")

      map("n", "<leader>gs", gs.stage_hunk, "Stage hunk (gitsigns)")
      map("n", "<leader>gr", gs.reset_hunk, "Reset hunk (gitsigns)")
      map("v", "<leader>gs", function()
        gs.stage_hunk(range())
      end, "Stage selected lines (gitsigns)")
      map("v", "<leader>gr", function()
        gs.reset_hunk(range())
      end, "Reset selected lines (gitsigns)")
      map("n", "<leader>gS", gs.stage_buffer, "Stage buffer (gitsigns)")
      map("n", "<leader>gR", gs.reset_buffer, "Reset buffer (gitsigns)")
      map("n", "<leader>gp", gs.preview_hunk, "Preview hunk (gitsigns)")
      map("n", "<leader>gP", gs.preview_hunk_inline, "Preview hunk inline (gitsigns)")
      map("n", "<leader>gw", gs.toggle_word_diff, "Toggle word diff (gitsigns)")
    end,
  },
}
