-- =====================================================================================================
-- TITLE: ysmb-wtsg/in-and-out.nvim
-- ABOUT: quickly navigate in and out of surrounding characters
-- LINKS: https://github.com/ysmb-wtsg/in-and-out.nvim
-- =====================================================================================================

return {
  "ysmb-wtsg/in-and-out.nvim",
  keys = {
    {
      "<M-l>",
      function()
        require("in-and-out").in_and_out()
      end,
      mode = "i",
      desc = "Jump in/out of surrounding pair",
    },
  },
}
