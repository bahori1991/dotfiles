-- =====================================================================================================
-- TITLE: nvim-tree/nvim-tree
-- ABOUT: File Explorer of Neovim
-- LINKS: https://github.com/nvim-tree/nvim-tree.lua
-- =====================================================================================================

return {
  "nvim-tree/nvim-tree.lua",
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  opts = {
    update_focused_file = {
      enable = true,
      update_cwd = true,
    },
    renderer = {
      icons = {
        git_placement = "right_align",
        diagnostics_placement = "right_align",
        show = {
          diagnostics = true,
        },
        glyphs = {
          default = "",
          symlink = "",
          folder = {
            arrow_open = "",
            arrow_closed = "",
            default = "",
            open = "",
            empty = "",
            empty_open = "",
            symlink = "",
            symlink_open = "",
          },
          git = {
            unstaged = "",
            staged = "✓",
            unmerged = "",
            renamed = "➜",
            untracked = "?",
            deleted = "-",
            ignored = "◌",
          },
        },
      },
    },
    diagnostics = {
      enable = true,
      show_on_dirs = true,
      show_on_open_dirs = false,
      icons = {
        hint = "H",
        info = "I",
        warning = "W",
        error = "E",
      },
    },
    git = {
      show_on_open_dirs = false,
    },
    view = {
      width = 40,
      side = "left",
    },
    filters = {
      dotfiles = false,
      git_ignored = true,
      custom = {
        "^\\.git$",
        "^\\.git/",
        "^bin$",
        "^obj$",
        "^node_modules$",
        "^pnpm-lock\\.yaml$",
        "^appsettings.Development.json$",
        "^appsettings.json$",
      },
    },
    filesystem_watchers = {
      ignore_dirs = { "/node_modules", "/\\.git$", "/bin$", "/obj$" },
    },
    disable_netrw = true,
    hijack_netrw = true,
    on_attach = function(bufnr)
      local api = require("nvim-tree.api")
      api.map.on_attach.default(bufnr)
    end,
  },
  config = function(_, opts)
    require("nvim-tree").setup(opts)
    require("config.zen-mode")
    -- run fn and return focus to the window that was active before it
    local function keep_focus(fn)
      local prev_win = vim.api.nvim_get_current_win()
      fn()
      if vim.api.nvim_win_is_valid(prev_win) then
        vim.api.nvim_set_current_win(prev_win)
      end
    end

    -- scroll the explorer window from any window, without moving focus
    local function scroll_tree(lines)
      local api = require("nvim-tree.api")
      local win = api.tree.winid()
      if not win or not vim.api.nvim_win_is_valid(win) then
        return
      end
      require("neoscroll").scroll(lines, { move_cursor = false, duration = 100, winid = win })
    end

    vim.keymap.set("n", "<M-d>", function()
      scroll_tree(20)
    end, { desc = "Scroll nvim-tree down" })
    vim.keymap.set("n", "<M-u>", function()
      scroll_tree(-20)
    end, { desc = "Scroll nvim-tree up" })

    -- toggle file explorer whether
    vim.keymap.set("n", "<leader>et", function()
      require("nvim-tree.api").tree.toggle({ focus = false, find_file = true })
    end, { desc = "Toggle File Explorer" })

    -- collapse all folders in the file tree
    vim.keymap.set("n", "<leader>ec", function()
      require("nvim-tree.api").tree.collapse_all()
    end, { desc = "Collapse all File Explorer folders" })

    -- expand all folders in the file tree
    vim.keymap.set("n", "<leader>eo", function()
      local api = require("nvim-tree.api")
      api.tree.expand_all(api.tree.get_nodes())
    end, { desc = "Expand all File Explorer folders" })

    -- open the explorer whenever a file buffer is shown, unless it is already open
    vim.api.nvim_create_autocmd("BufWinEnter", {
      group = vim.api.nvim_create_augroup("ExplorerOpenOnFile", { clear = true }),
      desc = "Open file explorer when a file is opened",
      callback = function(args)
        if vim.g.zen_active then
          return
        end
        if vim.bo[args.buf].buftype ~= "" or vim.api.nvim_buf_get_name(args.buf) == "" then
          return
        end
        local api = require("nvim-tree.api")
        keep_focus(function()
          api.tree.open({ find_file = true })
        end)
      end,
    })
  end,
}
