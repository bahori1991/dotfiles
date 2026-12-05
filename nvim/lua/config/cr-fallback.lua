-- =====================================================================================================
-- TITLE: cr-fallback.lua
-- ABOUT: Pass <CR> to the global insert-mode mapping (blink.pairs) when a buffer-local <CR> does not handle it
-- =====================================================================================================

local M = {}

function M.feed_global_cr()
  local global = vim.iter(vim.api.nvim_get_keymap("i")):find(function(m)
    return m.lhs == "<CR>"
  end)
  local keys = global and (global.callback and global.callback() or global.rhs) or "<CR>"
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "n", false)
end

return M
