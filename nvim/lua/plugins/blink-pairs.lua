-- =====================================================================================================
-- TITLE: saghen/blink.pairs
-- ABOUT: Intelligent auto-pairs with rainbow highlighting for Neovim
-- LINKS: https://github.com/saghen/blink.pairs
-- =====================================================================================================

return {
  "saghen/blink.pairs",
  dependencies = { "saghen/blink.lib" },
  version = "*",
  event = { "InsertEnter", "CmdLineEnter" },
  build = function()
    require("blink.pairs").download():pwait(60000)
  end,
  opts = {
    mappings = {
      enabled = true,
      cmdline = true,
      disabled_filetypes = {},
      wrap = {
        ["<C-b>"] = false,
      },
      pairs = {
        ["<"] = {
          {
            "<",
            ">",
            languages = { "cs" },
            when = function(ctx)
              return not ctx:text_before_cursor(1):match("%s")
            end,
          },
        },
      },
    },
    highlights = {
      enabled = true,
      cmdline = true,
      groups = { "BlinkPairsYellow", "BlinkPairsPink", "BlinkPairsBlue" },
      unmatched_group = "BlinkPairsUnmatched",
      matchparen = {
        enabled = true,
        cmdline = false,
        include_surrounding = false,
        group = "BlinkPairsMatchParen",
      },
    },
    debug = false,
  },
}
