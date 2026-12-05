-- =====================================================================================================
-- TITLE: folke/noice.nvim
-- ABOUT: Replace the UI for messages, cmdline and the popupmenu
-- LINKS: https://github.com/folke/noice.nvim
-- =====================================================================================================

return {
  "folke/noice.nvim",
  cond = not vim.g.vscode,
  event = "VeryLazy",
  dependencies = {
    "MunifTanjim/nui.nvim",
  },
  keys = {
    {
      "<leader>nd",
      "<cmd>Noice dismiss<cr>",
      desc = "Dismiss Noice messages",
    },
    {
      "<C-f>",
      function()
        if not require("noice.lsp").scroll(4) then
          return "<C-f>"
        end
      end,
      mode = { "n", "i", "s" },
      expr = true,
      silent = true,
      desc = "Scroll LSP docs down",
    },
    {
      "<C-b>",
      function()
        if not require("noice.lsp").scroll(-4) then
          return "<C-b>"
        end
      end,
      mode = { "n", "i", "s" },
      expr = true,
      silent = true,
      desc = "Scroll LSP docs up",
    },
  },
  opts = {
    cmdline = {
      view = "cmdline_popup",
    },
    views = {
      cmdline_popup = {
        position = { row = "80%", col = "50%" },
        size = {
          min_width = 40,
          max_width = 100,
          width = "auto",
          height = "auto",
        },
      },
      hover = {
        relative = "cursor",
        anchor = "NW",
        position = {
          row = 2,
          col = 0,
        },
        size = {
          max_width = 80,
          max_height = 15,
          height = "auto",
        },
        border = {
          style = "rounded",
        },
        enter = false,
      },
    },
    lsp = {
      progress = {
        enabled = true,
        view = "mini",
        throttle = 1000 / 30,
      },
      override = {
        ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
        ["vim.lsp.util.stylize_markdown"] = true,
      },
      hover = {
        enabled = true,
      },
      signature = {
        opts = {
          relative = "cursor",
          anchor = "NW",
          position = { row = 2, col = 0 },
          size = {
            max_width = 80,
            max_height = 10,
            height = "auto",
          },
          border = {
            style = "rounded",
          },
          enter = false,
        },
      },
    },
    routes = {
      {
        filter = {
          event = "lsp",
          kind = "progress",
        },
        opts = { skip = true },
      },
    },
    notify = {
      enabled = true,
      view = "notify",
    },
    popupmenu = { enabled = false },
    presets = {
      bottom_search = false,
      command_palette = true,
      long_message_to_split = true,
      lsp_doc_border = true,
    },
    status = {
      lsp_progress = { event = "lsp", kind = "progress" },
    },
  },
}
