-- =====================================================================================================
-- TITLE: nvim-telescope/telescope.nvim
-- ABOUT: Fuzzy finder for files, grep, buffers, LSP, etc.
-- LINKS: https://github.com/nvim-telescope/telescope.nvim
-- =====================================================================================================

local BASE_IGNORE = {
  "^node_modules/",
  "/node_modules/",
  "%.DS_Store",
  "%.git/",
  "%.pnpm%-store",
  "%.tanstack",
  "%.vite-hooks",
  "^obj/",
  "/obj/",
  "^obj\\",
  "\\obj\\",
  "^bin/",
  "/bin/",
  "^bin\\",
  "\\bin\\",
  "^Migrations/",
  "/Migrations/",
  "^Migrations\\",
  "\\Migrations\\",
}

return {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    {
      "nvim-telescope/telescope-fzf-native.nvim",
      build = "make",
    },
  },
  cmd = "Telescope",
  keys = {
    { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find Files (Telescope)" },
    { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live Grep (Telescope)" },
    { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers (Telescope)" },
    { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help Tags (Telescope)" },
    { "<leader>fn", "<cmd>Telescope notify<cr>", desc = "Notification History (Telescope)" },
    {
      "<leader>fd",
      function()
        require("telescope.builtin").diagnostics({ bufnr = 0 })
      end,
      desc = "Current File Diagnostics (Telescope)",
    },
    {
      "<leader>fD",
      function()
        require("config.workspace-diagnostics").run()
      end,
      desc = "Workspace Diagnostics (LSP-aware -> Telescope)",
    },
    {
      "<leader>fs",
      function()
        require("telescope.builtin").lsp_document_symbols()
      end,
      desc = "LSP Document Symbols (Telescope)",
    },
    {
      "<leader>fr",
      function()
        require("telescope.builtin").lsp_references()
      end,
      desc = "LSP References (Telescope)",
    },
  },
  config = function()
    local telescope = require("telescope")
    telescope.setup({
      defaults = {
        layout_strategy = "horizontal",
        layout_config = {
          horizontal = {
            width = 0.95,
            height = 0.90,
            prompt_position = "bottom",
            preview_cutoff = 0,
            preview_width = 0.5,
          },
        },
        mappings = {
          i = {
            ["<Up>"] = false,
            ["<Down>"] = false,
            ["<Left>"] = false,
            ["<Right>"] = false,
            ["<C-n>"] = "move_selection_next",
            ["<C-p>"] = "move_selection_previous",
          },
          n = {
            ["<Up>"] = false,
            ["<Down>"] = false,
            ["<Left>"] = false,
            ["<Right>"] = false,
            ["<C-n>"] = "move_selection_next",
            ["<C-p>"] = "move_selection_previous",
          },
        },
        path_display = { "truncate" },
        file_ignore_patterns = BASE_IGNORE,
      },
      pickers = {
        find_files = {
          hidden = true,
          no_ignore = false,
        },
        live_grep = {
          hidden = true,
        },
      },
      extensions = {
        fzf = {
          fuzzy = true,
          override_generic_sorter = true,
          override_file_sorter = true,
        },
      },
    })
    pcall(telescope.load_extension, "fzf")
  end,
}
