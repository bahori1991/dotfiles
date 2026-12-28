-- =====================================================================================================
-- TITLE: akinsho/bufferline.nvim
-- ABOUT: A snazzy buffer line (with tabpage integration) for Neovim built using lua
-- LINKS: https://github.com/akinsho/bufferline.nvim
-- =====================================================================================================

local MAX_BUFFERS = 3
local saved_views = {}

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
  event = "VeryLazy",
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  init = function()
    -- Remember cursor line and scroll position per buffer;
    local view_group = vim.api.nvim_create_augroup("BufferViewMemory", { clear = true })
    vim.api.nvim_create_autocmd("BufLeave", {
      group = view_group,
      callback = function(args)
        if vim.bo[args.buf].buftype == "" then
          saved_views[args.buf] = vim.fn.winsaveview()
        end
      end,
    })
    vim.api.nvim_create_autocmd("BufEnter", {
      group = view_group,
      callback = function(args)
        local view = saved_views[args.buf]
        if view then
          vim.schedule(function()
            if vim.api.nvim_get_current_buf() == args.buf then
              vim.fn.winrestview(view)
            end
          end)
        end
      end,
    })
    vim.api.nvim_create_autocmd("BufAdd", {
      group = vim.api.nvim_create_augroup("BufferlineTrim", { clear = true }),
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
        { filetype = "NvimTree", text = "", text_align = "left", separator = true },
      },
    },
  },
  config = function(_, opts)
    local c = require("vscode.colors").get_colors()
    opts.highlights = {
      buffer_selected = { italic = false, bg = c.d_black_10 },
      indicator_selected = { bg = c.d_black_10 },
      background = { fg = c.d_gray_120, bg = c.d_gray_20 },
      modified_visible = { bg = c.d_gray_20 },
      duplicate_selected = { fg = c.d_white_10, bg = c.d_black_10, italic = false },
      duplicate_visible = { fg = c.d_gray_120, italic = false },
      duplicate = { fg = c.d_gray_120, bg = c.d_gray_20, italic = false },
    }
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
      group = vim.api.nvim_create_augroup("BufferlineTabline", { clear = true }),
      callback = update_tabline,
    })
    update_tabline({ buf = vim.api.nvim_get_current_buf() })
  end,
}
