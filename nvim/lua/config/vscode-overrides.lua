-- =====================================================================================================
-- TITLE: vscode-overrides
-- ABOUT: color_overriddes / group_overrides for mofiqul/vscode.nvim
-- =====================================================================================================

local M = {}

---@param c table vscode.colors palette from get_colors()
---@param focused boolean true: application focused, false: unfocused (focus-dim.lua)
function M.build_focus_groups(c, focused)
  local bg = focused and c.d_black_10 or c.d_gray_20
  return {
    Normal = { bg = bg, fg = c.d_gray_170 },
    CursorLine = { bg = c.d_gray_20 },
    LineNr = { bg = bg, fg = c.d_gray_70 },
    CursorLineNr = { bg = bg, fg = c.d_gray_160 },
    SignColumn = { bg = bg, fg = "NONE" },
    EndOfBuffer = { bg = bg, fg = bg },
    WinBar = { bg = bg, fg = c.d_gray_170 },
    WinBarNC = { bg = c.d_gray_20, fg = c.d_gray_170 },

    NvimTreeNormal = { bg = bg, fg = c.d_gray_170 },
    NvimTreeNormalNC = { bg = bg, fg = c.d_gray_170 },
    NvimTreeSignColumn = { bg = bg, fg = "NONE" },
    NvimTreeLineNr = { bg = bg, fg = c.d_gray_70 },
    NvimTreeCursorLine = { bg = c.d_gray_20 },
    NvimTreeCursorLineNr = { bg = bg, fg = c.d_gray_160 },
    NvimTreeWinSeparator = { bg = bg, fg = focused and c.d_gray_60 or c.d_gray_20 },
    NvimTreeEndOfBuffer = { bg = bg, fg = bg },
    NvimTreeStatusLine = { bg = bg, fg = "NONE" },
    NvimTreeStatusLineNC = { bg = bg, fg = "NONE" },
  }
end

---@param c table vscode.colors palette from get_colors()
function M.build_group_overrides(c)
  local groups = {
    NormalNC = { bg = c.d_gray_20, fg = c.d_gray_170 },
    LineNrNC = { bg = c.d_gray_20, fg = c.d_gray_70 },
    CursorLineNC = { bg = c.d_gray_20 },
    CursorLineNrNC = { bg = c.d_gray_20, fg = c.d_gray_160 },
    EndOfBufferNC = { fg = c.d_gray_20, bg = c.d_gray_20 },
    SignColumnNC = { bg = c.d_gray_20, fg = "NONE" },
    Folded = { bg = c.d_black_10, fg = c.d_gray_120 },
    VirtColumn = { fg = c.d_blue_60 },
    ["@Comment"] = { fg = c.d_green_40, bg = "NONE" },
    ["@variable"] = { fg = c.d_blue_110, bg = "NONE" },

    Directory = { bg = "NONE", fg = c.d_blue_60 },
    OilDir = { bg = "NONE", fg = c.d_blue_60 },

    BlinkCmpMenu = { fg = c.d_gray_170, bg = c.d_gray_20 },
    BlinkCmpMenuSelection = {
      fg = c.d_gray_160,
      bg = c.d_blue_20,
    },
    BlinkPairsYellow = { fg = c.d_yellow_40 },
    BlinkPairsPink = { fg = c.d_pink_10 },
    BlinkPairsBlue = { fg = c.d_blue_90 },
    BlinkPairsUnmatched = { fg = c.d_red_40, bold = true },
    BlinkPairsMatchParen = { fg = c.d_orange_10, bold = true },

    NormalFloat = { fg = c.d_gray_170, bg = c.d_black_40 },
    FloatBorder = { fg = c.d_blue_60, bg = c.d_black_40 },
    LspFloatWinNormal = { fg = c.d_gray_170, bg = c.d_gray_20 },
    LspFloatWinBorder = { fg = c.d_gray_130, bg = c.d_gray_20 },
    Pmenu = { fg = c.d_gray_160, bg = c.d_gray_20 },
    PmenuSel = { fg = c.d_gray_160, bg = c.d_blue_20 },
    PmenuThumb = { fg = "NONE", bg = c.d_gray_70 },
    PmenuSbar = { fg = "NONE", bg = c.d_black_10 },

    TelescopePromptNormal = { fg = c.d_gray_170, bg = c.d_black_10 },
    TelescopePromptBorder = { fg = c.d_blue_60, bg = c.d_black_10 },
    TelescopePromptPrefix = { fg = c.d_gray_130, bg = c.d_black_10 },
    TelescopePromptTitle = { fg = c.d_gray_170, bg = c.d_black_10 },
    TelescopeResultsNormal = { fg = c.d_gray_170, bg = c.d_black_10 },
    TelescopeResultsBorder = { fg = c.d_blue_60, bg = c.d_black_10 },
    TelescopeResultsTitle = { fg = c.d_gray_170, bg = c.d_black_10 },
    TelescopePreviewNormal = { fg = c.d_gray_170, bg = c.d_black_10 },
    TelescopePreviewBorder = { fg = c.d_blue_60, bg = c.d_black_10 },
    TelescopePreviewTitle = { fg = c.d_gray_170, bg = c.d_black_10 },
    TelescopeSelection = { fg = c.d_gray_160, bg = c.d_blue_20 },
    TelescopeMatching = { fg = c.d_blue_60, bold = true },
  }
  -- focused values for the dynamic groups; focus-dim.lua switches them at runtime
  return vim.tbl_extend("force", groups, M.build_focus_groups(c, true))
end

---@param c table vscode.colors palette from get_colors()
function M.build_lualine_theme(c)
  local bg = c.d_black_40
  local bg2 = c.d_gray_20
  local fg_dim = c.d_gray_160
  local function section(mode_bg)
    return {
      a = { fg = c.d_black_10, bg = mode_bg, gui = "bold" },
      b = { fg = mode_bg, bg = bg2 },
      c = { fg = fg_dim, bg = bg },
      x = { fg = fg_dim, bg = bg },
      y = { fg = fg_dim, bg = bg2 },
      z = { fg = c.d_black_10, bg = mode_bg },
    }
  end
  return {
    normal = section(c.d_blue_60),
    insert = section(c.d_green_30),
    visual = section(c.d_orange_10),
    visual_line = section(c.d_orange_10),
    visual_block = section(c.d_orange_10),
    replace = section(c.d_pink_10),
    replace_char = section(c.d_pink_10),
    command = section(c.d_yellow_30),
    terminal = section(c.d_yellow_30),
    inactive = {
      a = { fg = fg_dim, bg = bg, gui = "bold" },
      b = { fg = fg_dim, bg = bg },
      c = { fg = fg_dim, bg = bg },
      x = { fg = fg_dim, bg = bg },
      y = { fg = fg_dim, bg = bg },
      z = { fg = fg_dim, bg = bg },
    },
  }
end

return M
