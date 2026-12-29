-- =====================================================================================================
-- TITLE: zen-mode.lua
-- ABOUT: while the tmux pane is zoomed, hide NvimTree and show the next tab on the right; restore on leave
-- =====================================================================================================

local M = {}
local was_open = false
local split_win = nil

local function open_right_split()
  local cur = vim.api.nvim_get_current_buf()
  local tabs = _G.TabBuffers and _G.TabBuffers() or {}
  local target = cur
  if #tabs > 1 then
    local idx
    for i, b in ipairs(tabs) do
      if b == cur then
        idx = i
      end
    end
    target = idx and tabs[idx % #tabs + 1] or tabs[1]
  end
  local prev_win = vim.api.nvim_get_current_win()
  vim.cmd("rightbelow vsplit")
  vim.cmd("wincmd =")
  split_win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(split_win, target)
  vim.api.nvim_set_current_win(prev_win)
end

function M.enter()
  vim.g.zen_active = true
  local api = require("nvim-tree.api")
  was_open = api.tree.is_visible()
  if was_open then
    api.tree.close()
  end
  open_right_split()
end

function M.leave()
  vim.g.zen_active = false
  if split_win and vim.api.nvim_win_is_valid(split_win) and #vim.api.nvim_list_wins() > 1 then
    vim.api.nvim_win_close(split_win, false)
  end
  split_win = nil
  if was_open then
    local prev_win = vim.api.nvim_get_current_win()
    require("nvim-tree.api").tree.open()
    if vim.api.nvim_win_is_valid(prev_win) then
      vim.api.nvim_set_current_win(prev_win)
    end
  end
  was_open = false
end

_G.ZenEnter = M.enter
_G.ZenLeave = M.leave

return M
