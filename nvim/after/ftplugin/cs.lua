-- =====================================================================================================
-- TITLE: cs.lua
-- ABOUT: C# (Allman style): <CR> between "{}" moves "{" onto its own line
-- =====================================================================================================

vim.bo.shiftwidth = 4
vim.bo.tabstop = 4
vim.bo.softtabstop = 4

vim.keymap.set("i", "<CR>", function()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local line = vim.api.nvim_get_current_line()
  local head = (line:sub(1, col):match("^(.-)%{%s*$") or ""):gsub("%s+$", "")
  local rest = line:sub(col + 1):match("^%s*%}(.*)$")
  if head == "" or rest == nil then
    require("config.cr-fallback").feed_global_cr()
    return
  end
  local indent = line:match("^%s*")
  local unit = string.rep(" ", vim.fn.shiftwidth())
  vim.api.nvim_buf_set_lines(0, row - 1, row, false, {
    head,
    indent .. "{",
    indent .. unit,
    indent .. "}" .. rest,
  })
  vim.api.nvim_win_set_cursor(0, { row + 2, #indent + #unit })
end, { buffer = true, desc = "C#: Allman brace on <CR>" })
