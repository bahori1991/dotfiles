-- =====================================================================================================
-- TITLE: zenhan.lua
-- ABOUT: Set IME-off automatically
-- =====================================================================================================

local zenhan_exe = vim.env.WIN_USER and ("/mnt/c/Users/" .. vim.env.WIN_USER .. "/bin/zenhan/zenhan.exe")
local has_zenhan = zenhan_exe ~= nil and vim.fn.filereadable(zenhan_exe) == 1

local function zenhan_off()
  if has_zenhan then
    vim.fn.jobstart({ zenhan_exe, "0" })
  end
end

-- Set IME-off when change mode except for Insert of Replace
vim.api.nvim_create_autocmd("ModeChanged", {
  group = vim.api.nvim_create_augroup("ZenhanIme", { clear = true }),
  callback = function()
    local mode = vim.api.nvim_get_mode().mode
    if not mode:match("^[iR]") then
      zenhan_off()
    end
  end,
})
