-- =====================================================================================================
-- TITLE: tag-enter.lua
-- ABOUT: <CR> between "<tag>" and "</tag>" opens an indented middle line (html, jsx, tsx)
-- =====================================================================================================

local M = {}

function M.setup()
  vim.keymap.set("i", "<CR>", function()
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    local line = vim.api.nvim_get_current_line()
    local head = line:sub(1, col)
    local tail = line:sub(col + 1)
    local tag = head:match("<([%w%-:%.]+)[^>]*>$")
    if not tag or tail:sub(1, #tag + 3) ~= "</" .. tag .. ">" then
      local global = vim.iter(vim.api.nvim_get_keymap("i")):find(function(m)
        return m.lhs == "<CR>"
      end)
      local keys = global and (global.callback and global.callback() or global.rhs) or "<CR>"
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "n", false)
      return
    end
    local indent = line:match("^%s*")
    local unit = string.rep(" ", vim.fn.shiftwidth())
    vim.api.nvim_buf_set_lines(0, row - 1, row, false, {
      head,
      indent .. unit,
      indent .. tail,
    })
    vim.api.nvim_win_set_cursor(0, { row + 1, #indent + #unit })
  end, { buffer = true, desc = "Tag pair: expand on <CR>" })
end

return M
