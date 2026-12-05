-- =====================================================================================================
-- TITLE: keymaps
-- ABOUT: set keymaps of Neovim
-- =====================================================================================================

-- leader keys
vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- disable up/down/left/right
vim.keymap.set({ "n", "i", "v" }, "<Up>", "<Nop>", { noremap = true, silent = true })
vim.keymap.set({ "n", "i", "v" }, "<Down>", "<Nop>", { noremap = true, silent = true })
vim.keymap.set({ "n", "i", "v" }, "<Left>", "<Nop>", { noremap = true, silent = true })
vim.keymap.set({ "n", "i", "v" }, "<Right>", "<Nop>", { noremap = true, silent = true })

-- move current row to center
vim.keymap.set("n", "G", "Gzt", { noremap = true, silent = true })

-- Redraw Neovim window
vim.keymap.set("n", "<leader>nl", "<cmd>nohlsearch<bar>redraw!<cr>", {
  desc = "Redraw / clear search highlight",
})

-- move to end of word after uppercased
vim.keymap.set("n", "gUiw", "gUiwe", { noremap = true })

-- toggle file explorer whether
vim.keymap.set("n", "<leader>e", function()
  require("nvim-tree.api").tree.toggle({ focus = false, find_file = true })
end, { desc = "Toggle File Explorer" })

-- collapse all folders in the file tree
vim.keymap.set("n", "<leader>w", function()
  require("nvim-tree.api").tree.collapse_all()
end, { desc = "Collapse all File Explorer folders" })
