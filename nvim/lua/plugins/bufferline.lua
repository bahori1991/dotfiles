-- =====================================================================================================
-- TITLE: akinsho/bufferline.nvim
-- ABOUT: A snazzy buffer line (with tabpage integration) for Neovim built using lua
-- LINKS: https://github.com/akinsho/bufferline.nvim
-- =====================================================================================================

local MAX_BUFFERS = 5

-- Close the oldest unmodified buffers
local function trim_buffers()
  local cur = vim.api.nvim_get_current_buf()
  local bufs = vim.tbl_filter(function(b)
    return vim.bo[b].buflisted and vim.bo[b].buftype == ""
  end, vim.api.nvim_list_bufs())
  local over = #bufs - MAX_BUFFERS
  for _, b in ipairs(bufs) do
    if over <= 0 then
      break
    end
    if b ~= cur and not vim.bo[b].modified then
      vim.api.nvim_buf_delete(b, {})
      over = over - 1
    end
  end
end

-- Close the current buffer and show the prev listed one (else next one)
local function close_current()
  local cur = vim.api.nvim_get_current_buf()
  if vim.bo[cur].modified then
    vim.notify("Buffer has unsaved changes", vim.log.levels.WARN)
    return
  end
  local bufs = vim.tbl_filter(function(b)
    return vim.bo[b].buflisted and vim.bo[b].buftype == "" and b ~= cur
  end, vim.api.nvim_list_bufs())
  table.sort(bufs)
  local target = bufs[1]
  for _, b in ipairs(bufs) do
    if b < cur then
      target = b
    end
  end
  if target then
    vim.api.nvim_set_current_buf(target)
    vim.api.nvim_buf_delete(cur, {})
  else
    vim.cmd("enew")
    vim.api.nvim_buf_delete(cur, {})
  end
end

return {
  "akinsho/bufferline.nvim",
  cond = not vim.g.vscode,
  event = "VeryLazy",
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  init = function()
    vim.api.nvim_create_autocmd("BufAdd", {
      callback = function()
        vim.schedule(trim_buffers)
      end,
    })
  end,
  keys = {
    { "<leader>tp", "<cmd>BufferLineCyclePrev<cr>", desc = "Previous buffer (bufferline)" },
    { "<leader>tn", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer (bufferline)" },
    { "<leader>t1", "<cmd>BufferLineGoToBuffer 1<cr>", desc = "Move to buffer 1 (bufferline)" },
    { "<leader>t2", "<cmd>BufferLineGoToBuffer 2<cr>", desc = "Move to buffer 2 (bufferline)" },
    { "<leader>t3", "<cmd>BufferLineGoToBuffer 3<cr>", desc = "Move to buffer 3 (bufferline)" },
    { "<leader>t4", "<cmd>BufferLineGoToBuffer 4<cr>", desc = "Move to buffer 4 (bufferline)" },
    { "<leader>t5", "<cmd>BufferLineGoToBuffer 5<cr>", desc = "Move to buffer 5 (bufferline)" },
    { "<leader>tP", "<cmd>BufferLineMovePrev<cr>", desc = "Move buffer left (bufferline)" },
    { "<leader>tN", "<cmd>BufferLineMoveNext<cr>", desc = "Move buffer right (bufferline)" },
    { "<leader>tc", close_current, desc = "Close buffer (bufferline)" },
    { "<leader>tq", "<cmd>BufferLineCloseOthers<cr>", desc = "Close all other buffers (bufferline)" },
  },
  opts = {
    options = {
      mode = "buffers",
      auto_toggle_bufferline = false,
      separator_style = { "", "" },
      show_buffer_close_icons = false,
      show_close_icon = false,
      left_mouse_command = false,
      middle_mouse_command = false,
      right_mouse_command = false,
      offsets = {
        { filetype = "NvimTree", text = "", separator = true },
        { filetype = "csharpexplorer", text = "", separator = true },
      },
    },
    highlights = {
      buffer_selected = {
        italic = false,
        bg = "#1f1f1f",
      },
      indicator_selected = {
        bg = "#1f1f1f",
      },
      background = {
        fg = "#808080",
        bg = "#353535",
      },
    },
  },
  config = function(_, opts)
    require("bufferline").setup(opts)
    local function update_tabline(args)
      if vim.bo[args.buf].buftype ~= "" then
        return
      end
      local empty = vim.api.nvim_buf_get_name(args.buf) == ""
        and vim.api.nvim_buf_line_count(args.buf) == 1
        and vim.api.nvim_buf_get_lines(args.buf, 0, 1, false)[1] == ""
      vim.o.showtabline = empty and 0 or 2
    end
    vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
      callback = update_tabline,
    })
    update_tabline({ buf = vim.api.nvim_get_current_buf() })
  end,
}
