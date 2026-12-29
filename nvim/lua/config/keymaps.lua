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

-- split window vertically
vim.keymap.set("n", "<leader>wV", "<cmd>vsplit<cr>", {
  desc = "Split window vertically",
})

-- split window horizontally
vim.keymap.set("n", "<leader>wH", "<cmd>split<cr>", {
  desc = "Split window horizontally",
})

-- move between windows
vim.keymap.set("n", "<leader>wh", "<cmd>wincmd h<cr>", { desc = "Move to left window" })
vim.keymap.set("n", "<leader>wj", "<cmd>wincmd j<cr>", { desc = "Move to below window" })
vim.keymap.set("n", "<leader>wk", "<cmd>wincmd k<cr>", { desc = "Move to above window" })
vim.keymap.set("n", "<leader>wl", "<cmd>wincmd l<cr>", { desc = "Move to right window" })
