-- =====================================================================================================
-- TITLE: tag-expand.lua
-- ABOUT: <leader>jr expands a single-line "return <jsx>;" into a multiline "return ( <></> );" block
-- =====================================================================================================

local M = {}

function M.setup()
  vim.keymap.set("n", "<leader>jr", function()
    local row = vim.api.nvim_win_get_cursor(0)[1]
    local line = vim.api.nvim_get_current_line()
    local indent, jsx = line:match("^(%s*)return%s+(.-)%s*;?%s*$")
    if not jsx or jsx == "(" then
      vim.notify("not a single-line return statement", vim.log.levels.WARN)
      return
    end
    local unit = string.rep(" ", vim.fn.shiftwidth())
    local inner = indent .. unit
    vim.api.nvim_buf_set_lines(0, row - 1, row, false, {
      indent .. "return (",
      inner .. "<>",
      inner .. unit .. jsx,
      inner .. "</>",
      indent .. ");",
    })
    vim.api.nvim_win_set_cursor(0, { row + 2, #inner + #unit })
  end, { desc = "Expand single-line JSX return to multiline fragment" })
end

return M
