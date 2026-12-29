-- =====================================================================================================
-- TITLE: unmodifiable
-- ABOUT: Set file to be unmodifiable (to unlock `:setlocal modifiable noreadonly` in Neovim)
-- =====================================================================================================

local globs = {
  "**/lazy-lock.json",
  "**/.tanstack/**",
  "**/.vite-hooks/_/**",
  "**/dist/**",
  "**/pnpm-lock.yaml",
  "**/routeTree.gen.ts",
  "**/Migrations/**",
}

-- compiled once at load time
local patterns = vim.tbl_map(vim.glob.to_lpeg, globs)

local function matches_any_glob(path)
  path = vim.fn.fnamemodify(path, ":p")
  for _, pattern in ipairs(patterns) do
    if pattern:match(path) then
      return true
    end
  end
  return false
end

vim.api.nvim_create_autocmd("BufReadPost", {
  group = vim.api.nvim_create_augroup("Unmodifiable", { clear = true }),
  callback = function(args)
    local name = vim.api.nvim_buf_get_name(args.buf)
    if name == "" or not matches_any_glob(name) then
      return
    end
    vim.bo[args.buf].modifiable = false
    vim.bo[args.buf].readonly = true
    vim.bo[args.buf].autoread = true
  end,
})
