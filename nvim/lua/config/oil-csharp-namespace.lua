-- =====================================================================================================
-- TITLE: oil-csharp-namespace.lua
-- ABOUT: update namespace By Roslyn when move .cs files by Oil
-- =====================================================================================================

local M = {}

local LSP_WAIT_MS = 5000
local NAMESPACE_TITLES = { "Change namespace", "名前空間を変更" }
local RETRY_INTERVAL_MS = 500

local function is_namespace_action(title)
  for _, pat in ipairs(NAMESPACE_TITLES) do
    if title:find(pat, 1, true) then
      return true
    end
  end
  return false
end

local function when_lsp_ready(bufnr, callback)
  local function ready()
    return #vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/codeAction" }) > 0
  end
  if ready() then
    return callback(true)
  end

  local group = vim.api.nvim_create_augroup("OilCsharpNamespace" .. bufnr, { clear = true })
  local done = false
  local function finish(ok)
    if done then
      return
    end
    done = true
    pcall(vim.api.nvim_del_augroup_by_id, group)
    callback(ok)
  end

  vim.api.nvim_create_autocmd("LspAttach", {
    group = group,
    buffer = bufnr,
    callback = function()
      vim.defer_fn(function()
        if ready() then
          finish(true)
        end
      end, 0)
    end,
  })

  vim.defer_fn(function()
    finish(false)
  end, LSP_WAIT_MS)
end

local function ensure_file_scoped_semicolon(bufnr)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  for i, line in ipairs(lines) do
    if line:match("^%s*namespace%s+") then
      local next_line = lines[i + 1] or ""
      if line:match("%s*namespace%s+[%w_.]+%s*$") and not next_line:match("^%s+*{") then
        vim.api.nvim_buf_set_lines(bufnr, i - 1, i, false, { line .. ";" })
      end
      return
    end
  end
end

local function apply_namespace_action(bufnr, row, col, on_done)
  local params = {
    textDocument = vim.lsp.util.make_text_document_params(bufnr),
    range = {
      start = { line = row, character = col },
      ["end"] = { line = row, character = col },
    },
    context = { diagnostics = {} },
  }

  vim.lsp.buf_request(bufnr, "textDocument/codeAction", params, function(err, result, ctx)
    if err or not result then
      return on_done(false)
    end

    for _, action in ipairs(result) do
      if action.title and is_namespace_action(action.title) then
        local function apply(resolved)
          if resolved.edit then
            vim.lsp.util.apply_workspace_edit(resolved.edit, "utf-8")
            ensure_file_scoped_semicolon(bufnr)
            vim.api.nvim_buf_call(bufnr, function()
              vim.cmd("silent! write")
            end)
            return on_done(true)
          end
          if resolved.command then
            vim.lsp.buf.execute_command(resolved.command)
          end
          on_done(false)
        end

        if action.edit or action.command then
          return apply(action)
        end

        local client = vim.lsp.get_client_by_id(ctx.client_id)
        if not client then
          return on_done(false)
        end
        client:request("codeAction/resolve", action, function(resolve_err, resolved)
          if not resolve_err and resolved then
            return apply(resolved)
          end
          on_done(false)
        end, bufnr)
        return
      end
    end
    on_done(false, "no_action")
  end)
end

local function find_namespace_name(bufnr)
  for i, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)) do
    local _, e = line:find("^%s*namespace%s+")
    if e then
      return i - 1, e
    end
  end
  return nil
end

local function apply_with_retry(bufnr, row, col, deadline, on_done)
  apply_namespace_action(bufnr, row, col, function(ok, reason)
    if ok or reason ~= "no_action" or vim.uv.now() >= deadline then
      return on_done(ok)
    end
    vim.defer_fn(function()
      apply_with_retry(bufnr, row, col, deadline, on_done)
    end, RETRY_INTERVAL_MS)
  end)
end

function M.on_moved(filepath, on_done)
  local bufnr = vim.fn.bufadd(filepath)
  vim.fn.bufload(bufnr)

  when_lsp_ready(bufnr, function(ready)
    if not ready then
      return on_done(false)
    end
    local row, col = find_namespace_name(bufnr)
    if not row then
      return on_done(false)
    end
    apply_with_retry(bufnr, row, col, vim.uv.now() + LSP_WAIT_MS, on_done)
  end)
end

function M.setup()
  vim.api.nvim_create_autocmd("User", {
    pattern = "OilActionsPost",
    callback = function(event)
      if not event.data or not event.data.actions then
        return
      end

      local targets = {}
      for _, action in ipairs(event.data.actions) do
        if action.type == "move" and action.entry_type == "file" then
          local dest_path = action.dest_url:gsub("^oil://", "")
          if dest_path:match("%.cs$") then
            table.insert(targets, dest_path)
          end
        end
      end
      if #targets == 0 then
        return
      end

      local pending, updated = #targets, 0
      for _, path in ipairs(targets) do
        M.on_moved(path, function(did_update)
          if did_update then
            updated = updated + 1
          end
          pending = pending - 1
          if pending == 0 and updated > 0 then
            vim.notify("C# namespace updated", vim.log.levels.INFO, { title = "Oil" })
          end
        end)
      end
    end,
  })
end

return M
