-- =====================================================================================================
-- TITLE: indent.lua
-- ABOUT: set indent by filetype
-- =====================================================================================================

local function set_indent(width)
  vim.bo.expandtab = true
  vim.bo.tabstop = width
  vim.bo.shiftwidth = width
  vim.bo.softtabstop = width
end

local indent_4 = {
  cs = true,
}

vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function(args)
    local ft = args.match
    if indent_4[ft] then
      set_indent(4)
    else
      set_indent(2)
    end
  end,
})

-- Copy the indent of the line above; shortcut: a blank line above clears the indent
local function match_indent_above()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local old = vim.fn.getline(row)
  local old_indent = old:match("^%s*")
  local indent = vim.fn.getline(row - 1):match("^%s*")
  vim.fn.setline(row, indent .. old:gsub("^%s*", ""))
  -- keep the cursor on the same character after the indent changes
  vim.api.nvim_win_set_cursor(0, { row, math.max(col + #indent - #old_indent, 0) })
end

vim.keymap.set("n", "<leader>ii", match_indent_above, { desc = "Match indent of the line above" })
vim.keymap.set("i", "<C-g>i", match_indent_above, { desc = "Match indent of the line above" })
