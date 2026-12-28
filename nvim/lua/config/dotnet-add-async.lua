-- =====================================================================================================
-- TITLE: dotnet-add-async.lua
-- ABOUT: Add 'async' when execute code action 'Implement Interfaces'
-- =====================================================================================================

local util = require("vim.lsp.util")

local function add_async(line)
  if line:find("%f[%w]async%f[%W]") then
    return line
  end
  local out = line:gsub("^(%s*public%s+)(Task%s+[%w_]+%()", "%1async %2")
  if out == line then
    out = line:gsub("^(%s*public%s+)(Task<[^%(]->%s+[%w_]+%()", "%1async %2")
  end
  return out
end

local original = util.apply_workspace_edit
util.apply_workspace_edit = function(edit, encoding)
  local function fix(edits)
    for _, e in ipairs(edits or {}) do
      if e.newText and e.newText:find("NotImplementedException", 1, true) then
        local lines = {}
        for line in (e.newText .. "\n"):gmatch("(.-)\n") do
          table.insert(lines, add_async(line))
        end
        e.newText = table.concat(lines, "\n"):sub(1, -2)
      end
    end
  end
  for _, es in pairs(edit.changes or {}) do
    fix(es)
  end
  for _, dc in pairs(edit.documentChanges or {}) do
    fix(dc.edits)
  end
  return original(edit, encoding)
end
