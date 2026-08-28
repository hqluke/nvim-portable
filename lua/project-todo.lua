local M = {}

local TODOS_REPO = require("config.env").todos_repo()
local float_buf = nil
local float_win = nil

-- ─── Git helpers ──────────────────────────────────────────────────────────────

-- The todos repo is opt-in: it only exists on machines where it's been cloned.
-- Without this guard a fresh box fires `git pull` in a missing directory on
-- every startup and warns about it, and <leader>jf writes notes into a path
-- that is never committed anywhere.
local function repo_available()
  return vim.fn.isdirectory(TODOS_REPO .. "/.git") == 1
end

local function git_pull()
  vim.fn.jobstart({ "git", "-C", TODOS_REPO, "pull", "--rebase" }, {
    on_exit = function(_, code)
      if code ~= 0 then
        vim.schedule(function()
          vim.notify("project-todo: git pull failed (check for conflicts)", vim.log.levels.WARN)
        end)
      end
    end,
  })
end

local function git_push()
  local result = vim.fn.systemlist("git -C " .. TODOS_REPO .. " status --porcelain")
  if #result == 0 then
    return
  end

  local date = os.date("%Y-%m-%d %H:%M:%S")
  local msg = "auto commit at " .. date

  vim.fn.system("git -C " .. TODOS_REPO .. " add -A")
  vim.fn.system("git -C " .. TODOS_REPO .. " commit -m '" .. msg .. "'")
  vim.fn.system("git -C " .. TODOS_REPO .. " push")
end

-- ─── Project identity ─────────────────────────────────────────────────────────

local function find_git_root()
  local path = vim.fn.getcwd()
  while path ~= "/" do
    if vim.fn.isdirectory(path .. "/.git") == 1 then
      return path
    end
    path = vim.fn.fnamemodify(path, ":h")
  end
  return nil
end

local function get_repo_name(git_root)
  local config_path = git_root .. "/.git/config"
  local f = io.open(config_path, "r")
  if not f then
    return nil
  end
  local content = f:read("*a")
  f:close()

  return content:match("url = git@github%.com:[^/]+/([^%.\n]+)%.git")
    or content:match("url = https://github%.com/[^/]+/([^/\n]+)%.git")
    or vim.fn.fnamemodify(git_root, ":t")
end

-- ─── Float window ─────────────────────────────────────────────────────────────

local function open_float(filepath)
  local width = math.floor(vim.o.columns * 0.6)
  local height = math.floor(vim.o.lines * 0.7)
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  float_buf = vim.fn.bufadd(filepath)
  vim.fn.bufload(float_buf)
  vim.bo[float_buf].buflisted = false

  float_win = vim.api.nvim_open_win(float_buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = " Todo ",
    title_pos = "center",
  })

  -- Disable autopairs so our [ keymap actually fires
  vim.b[float_buf].autopairs_enabled = false

  vim.keymap.set("n", "o", "o- [ ] ", { buffer = float_buf, noremap = true, silent = true })
  vim.keymap.set("n", "O", "O- [ ] ", { buffer = float_buf, noremap = true, silent = true })

  local function toggle_box_at(row, line)
    local col = line:find("%[x%]")
    if col then
      local new_line = line:sub(1, col) .. " " .. line:sub(col + 2)
      vim.api.nvim_buf_set_lines(float_buf, row - 1, row, false, { new_line })
      return
    end
    col = line:find("%[ %]")
    if col then
      local new_line = line:sub(1, col) .. "x" .. line:sub(col + 2)
      vim.api.nvim_buf_set_lines(float_buf, row - 1, row, false, { new_line })
    end
  end

  vim.keymap.set("n", "L", function()
    toggle_box_at(vim.fn.line("."), vim.api.nvim_get_current_line())
  end, opts)

  -- Hide sign column so gitsigns marks never appear, regardless of attach timing
  vim.wo[float_win].signcolumn = "no"
  local opts = { buffer = float_buf, noremap = true, silent = true }
  vim.keymap.set("n", "q", function()
    M.toggle()
  end, opts)
  vim.keymap.set("n", "<Esc>", function()
    M.toggle()
  end, opts)

  vim.api.nvim_create_autocmd("BufLeave", {
    buffer = float_buf,
    once = true,
    callback = function()
      if vim.bo[float_buf].modified then
        vim.cmd("silent! write")
      end
    end,
  })
end

-- ─── Public API ───────────────────────────────────────────────────────────────

function M.toggle()
  if float_win and vim.api.nvim_win_is_valid(float_win) then
    vim.api.nvim_win_close(float_win, false)
    float_win = nil
    float_buf = nil
    return
  end

  if not repo_available() then
    vim.notify(
      "project-todo: no todos repo at " .. TODOS_REPO .. " (clone one, or set $NVIM_TODOS_REPO)",
      vim.log.levels.WARN
    )
    return
  end

  local git_root = find_git_root()
  if not git_root then
    vim.notify("project-todo: not inside a git repo", vim.log.levels.WARN)
    return
  end

  local repo_name = get_repo_name(git_root)
  if not repo_name then
    vim.notify("project-todo: could not determine repo name", vim.log.levels.WARN)
    return
  end

  local filepath = TODOS_REPO .. "/" .. repo_name .. ".md"

  if vim.fn.filereadable(filepath) == 0 then
    local f = io.open(filepath, "w")
    if f then
      f:write("# " .. repo_name .. "\n- [ ] ")
      f:close()
    end
  end

  open_float(filepath)
end

function M.setup()
  if not repo_available() then
    return
  end

  vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
      git_pull()
    end,
  })

  vim.api.nvim_create_autocmd("VimLeave", {
    once = true,
    callback = function()
      git_push()
    end,
  })
end

return M
