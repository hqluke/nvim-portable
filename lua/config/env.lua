-- Machine-specific escape hatches.
--
-- This config is meant to run unchanged on several machines (Arch desktop,
-- Ubuntu servers over SSH, etc). Anything that used to be a hardcoded
-- /home/<user>/... path or an Omarchy/Hyprland-only binary is resolved here
-- instead, so a missing tool degrades to "that keybind does nothing" rather
-- than a startup error.
--
-- Every value can be overridden with an environment variable, which is the
-- intended way to adapt a single machine without editing tracked files.

local M = {}

-- First executable in the list, or nil if none are installed.
local function first_executable(candidates)
  for _, c in ipairs(candidates) do
    if vim.fn.executable(c) == 1 then
      return c
    end
  end
end

-- Terminal emulator used by the "open X in a new window" keybinds.
-- $NVIM_TERMINAL wins; otherwise pick whatever this machine actually has.
function M.terminal()
  return vim.env.NVIM_TERMINAL
    or first_executable({ "ghostty", "kitty", "alacritty", "wezterm", "foot", "x-terminal-emulator", "xterm" })
end

-- GUI file manager for <leader>af.
function M.file_manager()
  return vim.env.NVIM_FILE_MANAGER or first_executable({ "nautilus", "thunar", "dolphin", "nemo", "xdg-open" })
end

-- Omarchy/Hyprland launches GUI apps through uwsm-app so they land in the right
-- systemd scope. Everywhere else the command is run directly.
local function with_launcher(cmd)
  if vim.fn.executable("uwsm-app") == 1 then
    return vim.list_extend({ "uwsm-app", "--" }, cmd)
  end
  return cmd
end

-- Spawn a detached GUI process, or warn if the tool isn't on this machine.
function M.spawn(cmd, what)
  if not cmd[1] then
    vim.notify(("No %s found on this machine"):format(what), vim.log.levels.WARN)
    return
  end
  vim.fn.jobstart(with_launcher(cmd), { detach = true })
end

-- Open a terminal window running `shell_cmd` (a string passed to bash -ic),
-- optionally starting in `cwd`.
function M.spawn_terminal(shell_cmd, cwd)
  local term = M.terminal()
  if not term then
    vim.notify("No terminal emulator found on this machine", vim.log.levels.WARN)
    return
  end

  local cmd = { term }
  -- Ghostty and kitty spell "start here" differently; for the rest, cd in the
  -- shell command itself so we don't have to special-case every emulator.
  if cwd and (term == "ghostty" or term == "kitty") then
    table.insert(cmd, "--working-directory=" .. cwd)
    cwd = nil
  end
  if cwd then
    shell_cmd = "cd " .. vim.fn.shellescape(cwd) .. " && " .. shell_cmd
  end

  vim.list_extend(cmd, { "-e", "bash", "-ic", shell_cmd })
  M.spawn(cmd, "terminal")
end

-- Repo of per-project todo markdown files (see lua/project-todo.lua).
function M.todos_repo()
  return vim.env.NVIM_TODOS_REPO or vim.fn.expand("~/repos/todos")
end

-- JavaFX SDK lib directory, used for the jdtls referenced libraries and the
-- DAP launch config's --module-path.
function M.javafx_lib()
  return vim.env.JAVAFX_LIB or vim.fn.expand("~/javaProjects/javafx-sdk-21.0.1/lib")
end

-- Newest installed JDK, for the jdtls "runtimes" setting. Falls back to
-- whatever `java` resolves to via JAVA_HOME.
function M.java_home()
  if vim.env.JAVA_HOME then
    return vim.env.JAVA_HOME
  end
  local jvms = vim.fn.glob("/usr/lib/jvm/java-*-openjdk", false, true)
  table.sort(jvms, function(a, b)
    return (tonumber(a:match("java%-(%d+)")) or 0) > (tonumber(b:match("java%-(%d+)")) or 0)
  end)
  return jvms[1]
end

return M
