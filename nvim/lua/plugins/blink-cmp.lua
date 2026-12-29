-- =====================================================================================================
-- TITLE: saghen/blink.cmp
-- ABOUT: Completion plugin with support for LSPs, cmdline, signature help and snippets
-- LINKS: https://github.com/saghen/blink.cmp
-- =====================================================================================================

local blink_cmp_transform = require("config.blink-cmp-transform")

return {
  "saghen/blink.cmp",
  version = "1.*",
  opts = {
    keymap = {
      preset = "super-tab",
      ["<CR>"] = { "accept", "fallback" },
      ["<Up>"] = false,
      ["<Down>"] = false,
      ["<Left>"] = false,
      ["<Right>"] = false,
    },
    cmdline = {
      keymap = {
        preset = "cmdline",
        ["<Up>"] = false,
        ["<Down>"] = false,
        ["<Left>"] = false,
        ["<Right>"] = false,
      },
    },
    appearance = { nerd_font_variant = "mono" },
    completion = {
      accept = {
        auto_brackets = { enabled = false },
      },
      documentation = { auto_show = false },
      menu = {
        border = "none",
        draw = {
          columns = {
            { "kind_icon" },
            { "label" },
            { "kind", gap = 1 },
            { "label_description" },
          },
        },
      },
    },
    sources = {
      default = { "lazydev", "lsp", "path", "snippets" },
      providers = {
        lazydev = {
          name = "LazyDev",
          module = "lazydev.integrations.blink",
          score_offset = 100,
        },
        lsp = {
          transform_items = blink_cmp_transform.single_to_double_quoted,
        },
      },
    },
    fuzzy = {
      implementation = "prefer_rust_with_warning",
      sorts = {
        "score",
        function(a, b)
          local rank = {
            [10] = 1, -- Property
            [5] = 2, -- Field
            [2] = 3, -- Method
            [3] = 4, -- Function
            [4] = 5, -- Constructor
            [6] = 6, -- Variable
            [21] = 7, -- Constant
            [20] = 8, -- EnumMember
            [7] = 9, -- Class
            [8] = 9, -- Interface
            [22] = 9, -- Struct
            [9] = 10, -- Module
            [13] = 11, -- Enum
            [25] = 11, -- TypeParameter
            [14] = 12, -- Keyword
            [15] = 13, -- Snippet
          }
          local ra = rank[a.kind] or 14
          local rb = rank[b.kind] or 14
          if ra ~= rb then
            return ra < rb
          end
        end,
        "sort_text",
      },
    },
  },
  opts_extend = { "sources.default" },
}
