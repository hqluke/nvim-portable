-- Shared helpers for resession session management.
-- Uses resession's own path resolution so the session directory is always correct.

local M = {}

-- Full path to a session's .json file, via resession's internal util.
local function session_file(name)
  return require("resession.util").get_session_file(name)
end

-- Named sessions (excludes the auto-saved "__last"), most-recently-modified first.
function M.sorted_list()
  local sessions = vim.tbl_filter(function(s)
    return s ~= "__last"
  end, require("resession").list())
  table.sort(sessions, function(a, b)
    return vim.fn.getftime(session_file(a)) > vim.fn.getftime(session_file(b))
  end)
  return sessions
end

-- Pick a named session and load it.
function M.pick_and_load()
  local resession = require("resession")
  vim.ui.select(M.sorted_list(), { prompt = "Select session: " }, function(name)
    if name then
      resession.load(name)
    end
  end)
end

return M
