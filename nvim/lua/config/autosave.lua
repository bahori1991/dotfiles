-- =====================================================================================================
-- TITLE: autosave.lua
-- ABOUT: Save file when leave from Insert-mode or lost focus
-- =====================================================================================================

vim.api.nvim_create_autocmd({ "InsertLeave", "FocusLost" }, {
  pattern = "*",
  callback = function()
    if vim.bo.modified and vim.bo.buftype == "" and vim.fn.expand("%") ~= "" then
      vim.cmd("silent! write")
    end
  end,
})
