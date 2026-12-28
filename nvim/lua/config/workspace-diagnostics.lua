-- =====================================================================================================
-- TITLE: workspace-diagnostics.lua
-- ABOUT: Workspace-wide diagnostics -> Telescope, routed by the LSP attached to the current buffer
-- =====================================================================================================

local M = {}

local env = require("config.lsp-env")
local oxc = require("config.viteplus-oxc")
local make_entry = require("telescope.make_entry")

local VP_NS = vim.api.nvim_create_namespace("workspace-vp-lint")
local DOTNET_NS = vim.api.nvim_create_namespace("easy-dotnet-diagnostics")

local SEVERITY = { error = vim.diagnostic.severity.ERROR, warning = vim.diagnostic.severity.WARN }
local SEVERITY_LETTER = {
  ERROR = "E",
  WARN = "W",
  INFO = "I",
  HINT = "H",
}

local SEVERITY_HL = {
  ERROR = "DiagnosticError",
  WARN = "DiagnosticWarn",
  INFO = "DiagnosticInfo",
  HINT = "DiagnosticHint",
}

local function workspace_entry_maker()
  local base = make_entry.gen_from_diagnostics({})
  return function(item)
    local entry = base(item)
    local name = vim.fn.fnamemodify(entry.filename or "", ":t")
    local ext = vim.fn.fnamemodify(name, ":e")
    local icon, icon_hl = require("nvim-web-devicons").get_icon(name, ext, { default = true })
    icon = icon or ""
    local text = entry.text or ""
    local letter = SEVERITY_LETTER[entry.type] or "E"
    local icon_start = #letter + 1
    local prefix = letter .. " " .. icon .. " " .. name .. " > "
    local display = prefix .. text
    entry.ordinal = name .. " " .. (entry.text or "")
    local hl = SEVERITY_HL[entry.type] or "DiagnosticError"
    entry.display = function()
      return display,
        {
          { { 0, #letter }, hl },
          { { icon_start, icon_start + #icon }, icon_hl or "Normal" },
          { { #prefix, #display }, hl },
        }
    end
    return entry
  end
end

local function open_workspace_picker()
  require("telescope.builtin").diagnostics({
    entry_maker = workspace_entry_maker(),
  })
end

local function resolve_vp(root)
  local local_bin = root .. "/node_modules/.bin/vp"
  if vim.fn.executable(local_bin) == 1 then
    return local_bin
  end
  if vim.fn.executable("vp") == 1 then
    return "vp"
  end
  return nil
end

local function run_vp_check()
  local root = oxc.project_root(vim.api.nvim_get_current_buf())
  local bin = resolve_vp(root)
  if not bin then
    vim.notify("vp lint: 'vp' not found", vim.log.levels.ERROR)
    return
  end
  -- vim.notify("vp lint: executing...", vim.log.levels.INFO)
  vim.system({ bin, "lint", "-f", "github" }, { cwd = root, text = true }, function(out)
    vim.schedule(function()
      local by_buf = {}
      for line in ((out.stdout or "") .. "\n" .. (out.stderr or "")):gmatch("[^\n]+") do
        local level, file, lnum, col, msg = line:match("^::(%w+) file=([^,]+),line=(%d+),.-col=(%d+)[^:]*::(.*)$")
        if file then
          local path = file:sub(1, 1) == "/" and file or vim.fs.joinpath(root, file)
          local bufnr = vim.fn.bufadd(path)
          by_buf[bufnr] = by_buf[bufnr] or {}
          table.insert(by_buf[bufnr], {
            lnum = tonumber(lnum) - 1,
            col = tonumber(col) - 1,
            severity = SEVERITY[level] or vim.diagnostic.severity.INFO,
            message = msg,
            source = "vp lint",
          })
        end
      end
      vim.diagnostic.reset(VP_NS)
      for bufnr, list in pairs(by_buf) do
        vim.diagnostic.set(VP_NS, bufnr, list)
      end
      local text = (out.stdout or "") .. (out.stderr or "")
      if vim.tbl_isempty(by_buf) and out.code ~= 0 and not text:find("issues found") then
        vim.notify("vp lint: Could not analyze result. (code " .. out.code .. ")", vim.log.levels.ERROR)
        return
      end
      open_workspace_picker()
    end)
  end)
end

local dotnet_patched = false
local dotnet_pending = false
local DOTNET_FILTER = function(filename)
  return (filename:match("%.cs$") or filename:match("%.fs$"))
    and not filename:match("/obj/")
    and not filename:match("/bin/")
end

local function has_filtered_diagnosticss(response)
  for _, d in ipairs(response) do
    if DOTNET_FILTER(d.filePath) then
      return true
    end
  end
  return false
end

local function patch_dotnet_populate()
  if dotnet_patched then
    return
  end
  dotnet_patched = true
  local diagnostics = require("easy-dotnet.diagnostics")
  local original = diagnostics.populate_diagnostics
  diagnostics.populate_diagnostics = function(response, filter_func)
    original(response, filter_func)
    if dotnet_pending then
      dotnet_pending = false
      if type(response) == "table" and has_filtered_diagnosticss(response) then
        vim.schedule(function()
          open_workspace_picker()
        end)
      end
    end
  end
end

local function find_root_solution()
  local slns = vim.fn.glob(vim.fn.getcwd() .. "/*.sln*", false, true)
  if #slns > 0 then
    return slns[1]
  end
  local found = vim.fs.find(function(name)
    return name:match("%.slnx?$") ~= nil
  end, { upward = true, path = vim.fn.expand("%:p:h"), limit = 1 })
  return found[1]
end

local function run_dotnet()
  local sln = find_root_solution()
  if not sln then
    vim.notify("easy-dotnet: solution not found", vim.log.levels.ERROR)
    return
  end
  vim.notify("easy-dotnet: fetching diagnostics from " .. vim.fn.fnamemodify(sln, ":t") .. "...", vim.log.levels.INFO)
  patch_dotnet_populate()
  dotnet_pending = true
  local rpc = require("easy-dotnet.rpc.rpc")
  rpc.global_rpc_client:initialize(function()
    rpc.global_rpc_client.roslyn:get_workspace_diagnostics(sln, true, function(response)
      require("easy-dotnet.diagnostics").populate_diagnostics(response, DOTNET_FILTER)
    end)
  end)
end

local function workspace_diagnostics_provider(filetype)
  if filetype == "cs" and env.dotnet_lsp_available() then
    return "dotnet"
  end
  if (filetype == "typescript" or filetype == "typescriptreact") and env.typescript_lsp_available() then
    return "vp"
  end
  return nil
end

local function clear_on_edit()
  vim.api.nvim_create_augroup("WorkspaceDiagnosticsClear", { clear = true })
  vim.api.nvim_create_autocmd({ "TextChanged", "InsertLeave" }, {
    group = "WorkspaceDiagnosticsClear",
    callback = function(args)
      vim.diagnostic.reset(VP_NS, args.buf)
      vim.diagnostic.reset(DOTNET_NS, args.buf)
      for _, name in ipairs({ "roslyn", "easy_dotnet" }) do
        for _, client in ipairs(vim.lsp.get_clients({ name = name })) do
          local ok, ns = pcall(vim.lsp.diagnostic.get_namespace, client.id)
          if ok and ns then
            vim.diagnostic.reset(ns, args.buf)
          end
        end
      end
    end,
  })
end

local function detect_provider_by_project()
  if env.dotnet_lsp_available() and find_root_solution() then
    return "dotnet"
  end
  if env.typescript_lsp_available() then
    local start = vim.api.nvim_buf_get_name(0)
    if start == "" then
      start = vim.fn.getcwd()
    end
    if vim.fs.root(start, { "vite.config.ts", "package.json" }) then
      return "vp"
    end
  end
  return nil
end

function M.run()
  clear_on_edit()
  local provider = workspace_diagnostics_provider(vim.bo.filetype) or detect_provider_by_project()
  if provider == "dotnet" then
    run_dotnet()
  elseif provider == "vp" then
    run_vp_check()
  else
    vim.notify("workspace diagnostics: no LSP available for this buffer", vim.log.levels.ERROR)
  end
end

return M
