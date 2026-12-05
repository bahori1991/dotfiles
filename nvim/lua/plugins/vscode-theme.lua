-- =====================================================================================================
-- TITLE: mofiqul/vscode.nvim
-- ABOUT: Neovim color theme like VsCode
-- LINKS: https://github.com/mofiqul/vscode.nvim
-- =====================================================================================================

local overrides = require("config.vscode-overrides")
return {
  "mofiqul/vscode.nvim",
  cond = not vim.g.vscode,
  lazy = false,
  priority = 1000,
  opts = {},
  config = function(_, opts)
    require("vscode").setup(opts)
    local vscode_config = require("vscode.config")
    local c = require("vscode.colors").get_colors()
    vscode_config.opts.group_overrides = overrides.build_group_overrides(c)
    vim.cmd.colorscheme("vscode")
  end,
}
