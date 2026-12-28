-- =====================================================================================================
-- TITLE: stevearc.oil.nvim
-- ABOUT: Edit filesystem like a normal Neovim buffer
-- LINKS: https://github.com/stevearc/oil.nvim
-- =====================================================================================================

local show_build_dirs = false
local build_dirs = { bin = true, obj = true, node_modules = true, ["pnpm-lock.yaml"] = true }

return {
  "stevearc/oil.nvim",
  lazy = false,
  dependencies = {
    { "nvim-tree/nvim-web-devicons" },
  },
  config = function(_, opts)
    require("oil").setup(opts)
    require("config.oil-csharp-namespace").setup()
  end,
  opts = {
    default_file_explorer = false,
    view_options = {
      show_hidden = true,
      is_always_hidden = function(name)
        return not show_build_dirs and build_dirs[name] == true
      end,
      natural_order = "fast",
      case_insensitive = false,
      sort = {
        { "type", "asc" },
        { "name", "asc" },
      },
    },
    use_default_keymaps = false,
    keymaps = {
      ["<CR>"] = "actions.select",
      ["-"] = { "actions.parent", mode = "n" },
      ["<C-r>"] = "actions.refresh",
      ["<C-p>"] = "actions.preview",
      ["<C-c>"] = { "actions.close", mode = "n" },
      ["g."] = { "actions.toggle_hidden", mode = "n" },
      ["gb"] = {
        mode = "n",
        function()
          show_build_dirs = not show_build_dirs
          require("oil.actions").refresh.callback()
        end,
        desc = "Toggle bin/obj",
      },
      ["g?"] = { "actions.show_help", mode = "n" },
    },
  },
  keys = {
    { "-", "<cmd>Oil<cr>", desc = "Open File Explorer (Oil)" },
  },
}
