-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
--
--

--
local map = vim.keymap.set

-- Line movement in insert mode
map("i", "<A-g>", "<C-o>^", { desc = "Move to line start" })
map("i", "<A-;>", "<C-o>$", { desc = "Move to line end" })
map("n", "gl", vim.diagnostic.open_float, { desc = "Show line diagnostics" })
map("n", "[d", vim.diagnostic.goto_prev, { desc = "Previous diagnostic" })
map("n", "]d", vim.diagnostic.goto_next, { desc = "Next diagnostic" })
-- Delete word backward in insert mode (like Ctrl+Backspace in other editors)
map("i", "<C-BS>", "<C-w>", { desc = "Delete word backward" })

-- Harpoon v1
-- Add file (Harpoon automatically fills first empty slot)
vim.keymap.set("n", "<leader>ja", function()
  require("harpoon.mark").add_file()
end, { desc = "[Harpoon] Add file" })

-- Telescope integration (Harpoon marks)
vim.keymap.set("n", "<leader>jk", function()
  require("telescope").extensions.harpoon.marks()
end, { desc = "[Harpoon] Telescope Marks" })

-- Quick menu
vim.keymap.set("n", "<leader>jl", function()
  require("harpoon.ui").toggle_quick_menu()
end, { desc = "[Harpoon] Menu" })

-- Navigation
vim.keymap.set("n", "<leader>1", function()
  require("harpoon.ui").nav_file(1)
end, { desc = "[Harpoon] File 1" })

vim.keymap.set("n", "<leader>2", function()
  require("harpoon.ui").nav_file(2)
end, { desc = "[Harpoon] File 2" })

vim.keymap.set("n", "<leader>3", function()
  require("harpoon.ui").nav_file(3)
end, { desc = "[Harpoon] File 3" })

vim.keymap.set("n", "<leader>4", function()
  require("harpoon.ui").nav_file(4)
end, { desc = "[Harpoon] File 4" })

vim.keymap.set("n", "<leader>jc", function()
  local harpoon = require("harpoon")
  harpoon.get_mark_config().marks = {}
  print("Harpoon: cleared all marks in this project.")
end, { desc = "Harpoon: Clear all marks" })

vim.keymap.set("n", "<leader>jd", function()
  require("harpoon.mark").rm_file()
  print("Harpoon: removed mark for current file.")
end, { desc = "Harpoon: Delete mark for current file" })

-- Live grep entire filesystem
vim.keymap.set("n", "<leader>fa", function()
  require("telescope.builtin").live_grep({
    cwd = "/",
    additional_args = function()
      return { "--hidden" }
    end,
  })
end, { desc = "Live grep entire filesystem" })

-- Override default file finder to exclude node_modules and support multi-select
-- Always searches from the git repo root (like LazyVim's <leader>ff), so a monorepo's
-- frontend/backend subfolders don't each get walled off into their own search scope.
vim.keymap.set("n", "<leader><leader>", function()
  local search_dir = vim.fn.expand("%:p:h")
  if search_dir == "" then
    search_dir = vim.loop.cwd()
  end
  local root_dir = vim.fs.dirname(vim.fs.find({ ".git" }, {
    upward = true,
    path = search_dir,
  })[1])
  local final_dir = root_dir or search_dir
  -- Multi-select (Tab) + open-all-as-buffers on <CR> is native Snacks Picker behavior.
  Snacks.picker.files({
    cwd = final_dir,
    hidden = true,
    follow = true,
    ignored = true, -- include gitignored files too
    exclude = {
      -- JS
      "node_modules",
      "dist",
      ".next",
      -- C# / .NET
      "bin",
      "obj",
      -- C / C++
      "build",
      "cmake-build*",
      "*.o",
      "*.a",
      "*.so",
      -- Java
      "*.class",
      ".gradle",
      "out",
      -- Python
      "__pycache__",
      ".venv",
      "venv",
      "*.pyc",
      ".pytest_cache",
      "*.egg-info",
      -- Rust
      "target",
      -- General
      ".DS_Store",
      ".claude*",
      "migration.sql",
    },
    preview = function(ctx)
      local file = ctx.item.file or ""
      if file:match("%.env") then
        ctx.preview:set_lines({ "[ preview disabled for .env files ]" })
        return true
      end
      return Snacks.picker.preview.file(ctx)
    end,
  })
end, { desc = "Find files in git repo root (Tab to multi-select)" })

-- Open all files in current directory as buffers
vim.keymap.set("n", "<leader>fo", function()
  local current_dir = vim.fn.expand("%:p:h")
  local files = vim.fn.glob(current_dir .. "/*", false, true)

  local opened = 0
  for _, file in ipairs(files) do
    if vim.fn.isdirectory(file) == 0 then
      vim.cmd("badd " .. vim.fn.fnameescape(file))
      opened = opened + 1
    end
  end

  print("Opened " .. opened .. " files from " .. vim.fn.fnamemodify(current_dir, ":t"))
end, { desc = "Open all files in current folder" })

-- Select all with Ctrl+A in normal mode
vim.keymap.set("n", "<C-a>", "ggVG", { noremap = true, silent = true })

-- Navigate to next Harpoon mark
vim.keymap.set("n", "<A-l>", function()
  require("harpoon.ui").nav_next()
end, { desc = "[Harpoon] Next mark" })

-- Optional: Navigate to previous Harpoon mark
vim.keymap.set("n", "<A-h>", function()
  require("harpoon.ui").nav_prev()
end, { desc = "[Harpoon] Previous mark" })

vim.keymap.set("n", "<leader>fc", function()
  require("telescope.builtin").find_files({
    cwd = vim.fn.stdpath("config"),
    hidden = true,
    follow = true,
    find_command = { "find", ".", "-name", "*.lua" },
  })
end, { desc = "Find Config Files" })
-- Move projects to different key
vim.keymap.set("n", "<leader>fP", function()
  require("telescope").extensions.project.project({})
end, { desc = "Projects" })

-- Save the current working set under a name you type.
local function resession_save_named()
  vim.ui.input({ prompt = "Session name: " }, function(name)
    if name and name ~= "" then
      require("resession").save(name)
    end
  end)
end

-- Quick-save: reuse the name of the session you loaded/saved last; only
-- prompt when there isn't one ("__last" is the exit autosave, not a real name).
local function resession_quick_save()
  local current = require("resession").get_current()
  if current and current ~= "__last" then
    require("resession").save(current)
  else
    resession_save_named()
  end
end

-- <leader>ks / <leader>fp: pick a named session and load it.
vim.keymap.set("n", "<leader>fp", function()
  require("resession_util").pick_and_load()
end, { desc = "Select Session" })
vim.keymap.set("n", "<leader>ks", function()
  require("resession_util").pick_and_load()
end, { desc = "Select Session" })

-- <leader>kk: quick-save under the current session's name (prompts if none).
vim.keymap.set("n", "<leader>kk", resession_quick_save, { desc = "Save Session" })

-- <leader>kj: save under a name you type (save-as).
vim.keymap.set("n", "<leader>kj", resession_save_named, { desc = "Save Session As" })

-- <leader>kq: save a named session and quit (empty name = quit without saving).
vim.keymap.set("n", "<leader>kq", function()
  local current = require("resession").get_current()
  vim.ui.input({
    prompt = "Session name (empty to quit without saving): ",
    default = (current ~= "__last") and current or nil,
  }, function(name)
    if name and name ~= "" then
      require("resession").save(name)
    end
    vim.cmd("qa")
  end)
end, { desc = "Save Session and Quit All" })

-- <leader>kl: restore the auto-saved "__last" session (what you last had open).
vim.keymap.set("n", "<leader>kl", function()
  require("resession").load("__last", { silence_errors = true })
end, { desc = "Restore Last Session" })

-- <leader>kd: delete session(s) — Tab to multi-select, reopens picker only on "n".
vim.keymap.set("n", "<leader>kd", function()
  local resession = require("resession")
  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  local function pick_delete()
    local sessions = require("resession_util").sorted_list()
    if #sessions == 0 then
      vim.notify("No sessions to delete", vim.log.levels.INFO)
      return
    end

    pickers
      .new({}, {
        prompt_title = "Delete Sessions (Tab to multi-select)",
        finder = finders.new_table({ results = sessions }),
        sorter = conf.generic_sorter({}),
        attach_mappings = function(prompt_bufnr)
          actions.select_default:replace(function()
            local picker = action_state.get_current_picker(prompt_bufnr)
            local selections = picker:get_multi_selection()
            if #selections == 0 then
              local entry = action_state.get_selected_entry()
              if entry then
                selections = { entry }
              end
            end
            actions.close(prompt_bufnr)

            if #selections == 0 then
              return
            end

            local names = vim.tbl_map(function(e)
              return e[1] or e.value
            end, selections)
            local label = #names == 1 and ('"' .. names[1] .. '"') or (#names .. " sessions")

            vim.ui.input({ prompt = "Delete " .. label .. "? (y/n): " }, function(confirm)
              if confirm and confirm:lower() == "y" then
                for _, name in ipairs(names) do
                  resession.delete(name)
                end
                vim.notify("Deleted " .. label, vim.log.levels.INFO)
                vim.defer_fn(function()
                  vim.cmd("stopinsert")
                end, 10)
              else
                vim.defer_fn(function()
                  vim.cmd("stopinsert")
                  pick_delete()
                end, 50)
              end
            end)
            vim.schedule(function()
              vim.cmd("startinsert")
            end)
          end)
          return true
        end,
      })
      :find()
  end

  pick_delete()
end, { desc = "Delete Session(s)" })

-- Remove default LazyVim session keybinds (may not exist if persistence is disabled)
for _, lhs in ipairs({ "<leader>qq", "<leader>qs", "<leader>qS", "<leader>ql", "<leader>qd" }) do
  pcall(vim.keymap.del, "n", lhs)
end

local function get_root()
  local dir = vim.fn.expand("%:p:h")
  if dir == "" then
    dir = vim.loop.cwd()
  end
  local found = vim.fs.find({ ".git", "package.json", "Cargo.toml", "go.mod", "pyproject.toml" }, {
    upward = true,
    path = dir,
  })[1]
  return found and vim.fs.dirname(found) or dir
end

vim.keymap.set("n", "<leader>sG", function()
  require("telescope.builtin").live_grep({
    cwd = get_root(),
    file_ignore_patterns = { "node_modules/", "%.git/" },
  })
end, { desc = "Grep (Root Dir)" })

vim.keymap.set("n", "<leader>sg", function()
  require("telescope.builtin").live_grep({
    cwd = vim.loop.cwd(),
    file_ignore_patterns = { "node_modules/", "%.git/" },
  })
end, { desc = "Grep (cwd)" })

-- Create new file in current directory or nested folders
vim.keymap.set("n", "<leader>aj", function()
  require("telescope.builtin").find_files({
    prompt_title = "Select Directory (current dir)",
    cwd = vim.fn.expand("%:h"),
    find_command = { "fd", "--type", "d", "--hidden" },
    attach_mappings = function(prompt_bufnr, map)
      local actions = require("telescope.actions")
      local action_state = require("telescope.actions.state")

      actions.select_default:replace(function()
        actions.close(prompt_bufnr)
        local selection = action_state.get_selected_entry()
        local dir = selection and selection[1] or vim.fn.expand("%:h")
        local filename = vim.fn.input("Filename: ", dir .. "/", "file")

        if filename ~= "" then
          vim.cmd("edit " .. filename)
          local file_dir = vim.fn.fnamemodify(filename, ":h")
          if vim.fn.isdirectory(file_dir) == 0 then
            vim.fn.mkdir(file_dir, "p")
          end
          vim.cmd("write")
        end
      end)

      return true
    end,
  })
end, { desc = "Create file with directory picker" })

vim.keymap.set("n", "<leader>ak", function()
  require("telescope.builtin").find_files({
    prompt_title = "Select Directory (from root)",
    find_command = { "fd", "--type", "d", "--hidden" },
    attach_mappings = function(prompt_bufnr, map)
      local actions = require("telescope.actions")
      local action_state = require("telescope.actions.state")

      actions.select_default:replace(function()
        actions.close(prompt_bufnr)
        local selection = action_state.get_selected_entry()
        local dir = selection and selection[1] or "."
        local filename = vim.fn.input("Filename: ", dir .. "/", "file")

        if filename ~= "" then
          vim.cmd("edit " .. filename)
          local file_dir = vim.fn.fnamemodify(filename, ":h")
          if vim.fn.isdirectory(file_dir) == 0 then
            vim.fn.mkdir(file_dir, "p")
          end
          vim.cmd("write")
        end
      end)

      return true
    end,
  })
end, { desc = "Create file with directory picker (root)" })

vim.keymap.set("n", "<leader>al", function()
  local filename = vim.fn.input("Filename: ", vim.fn.getcwd() .. "/", "file")
  if filename ~= "" and not filename:match("/$") then
    local file_dir = vim.fn.fnamemodify(filename, ":h")
    if vim.fn.isdirectory(file_dir) == 0 then
      vim.fn.mkdir(file_dir, "p")
    end
    vim.cmd("edit " .. vim.fn.fnameescape(filename))
    vim.cmd("write")
  elseif filename:match("/$") then
    vim.fn.mkdir(filename, "p")
    vim.notify("Created directory: " .. filename, vim.log.levels.INFO)
  end
end, { desc = "Create file at root" })

vim.keymap.set("n", "<leader>ad", function()
  -- Get the directory of the current buffer, or fall back to cwd
  local search_dir = vim.fn.expand("%:p:h")
  if search_dir == "" then
    search_dir = vim.loop.cwd()
  end

  -- Find the project root (looks for .git, package.json, etc.)
  local root_patterns = { ".git", "package.json", "Cargo.toml", "go.mod", "pyproject.toml" }
  local root_dir = vim.fs.dirname(vim.fs.find(root_patterns, {
    upward = true,
    path = search_dir,
  })[1])

  -- Use project root if found, otherwise use current buffer's directory
  local final_dir = root_dir or search_dir

  require("telescope.builtin").find_files({
    cwd = final_dir,
    hidden = true,
    no_ignore = true,
    follow = true,
    file_ignore_patterns = { "node_modules/", "%.git/" },
    prompt_title = "Select Files to Delete (Tab to multi-select)",
    attach_mappings = function(prompt_bufnr, map)
      local actions = require("telescope.actions")
      local action_state = require("telescope.actions.state")

      local function delete_files()
        local current_picker = action_state.get_current_picker(prompt_bufnr)
        local selections = current_picker:get_multi_selection()

        actions.close(prompt_bufnr)

        -- If multiple files selected, delete them
        if #selections > 0 then
          local confirm = vim.fn.input("Delete " .. #selections .. " files? (y/n): ")
          if confirm:lower() == "y" then
            for _, entry in ipairs(selections) do
              local filepath = entry.value or entry[1]
              vim.fn.delete(filepath)
              -- Also wipe the buffer if it's open
              local bufnr = vim.fn.bufnr(filepath)
              if bufnr ~= -1 then
                vim.cmd("bwipeout! " .. bufnr)
              end
            end
            print("Deleted " .. #selections .. " files")
          else
            print("Deletion cancelled")
          end
        else
          -- Single file selected
          local selection = action_state.get_selected_entry()
          local filepath = selection.value or selection[1]
          local confirm = vim.fn.input("Delete " .. vim.fn.fnamemodify(filepath, ":t") .. "? (y/n): ")
          if confirm:lower() == "y" then
            vim.fn.delete(filepath)
            -- Also wipe the buffer if it's open
            local bufnr = vim.fn.bufnr(filepath)
            if bufnr ~= -1 then
              vim.cmd("bwipeout! " .. bufnr)
            end
            print("Deleted " .. vim.fn.fnamemodify(filepath, ":t"))
          else
            print("Deletion cancelled")
          end
        end
      end

      map("i", "<CR>", delete_files)
      map("n", "<CR>", delete_files)

      return true
    end,
  })
end, { desc = "Delete files (Tab to multi-select)" })

-- Find and replace across project files
vim.keymap.set("n", "<leader>fr", function()
  -- Get the directory of the current buffer, or fall back to cwd
  local search_dir = vim.fn.expand("%:p:h")
  if search_dir == "" then
    search_dir = vim.loop.cwd()
  end

  -- Find the project root
  local root_patterns = { ".git", "package.json", "Cargo.toml", "go.mod", "pyproject.toml" }
  local root_dir = vim.fs.dirname(vim.fs.find(root_patterns, {
    upward = true,
    path = search_dir,
  })[1])

  local final_dir = root_dir or search_dir

  -- Prompt for search term
  local search_term = vim.fn.input("Search for: ")
  if search_term == "" then
    return
  end

  -- Prompt for replacement term
  local replace_term = vim.fn.input("Replace with: ")
  if replace_term == "" then
    return
  end

  -- Use Telescope to search and send results to quickfix
  require("telescope.builtin").grep_string({
    cwd = final_dir,
    search = search_term,
    file_ignore_patterns = { "node_modules/", "%.git/" },
    attach_mappings = function(prompt_bufnr, map)
      local actions = require("telescope.actions")

      -- Send all results to quickfix list
      actions.select_default:replace(function()
        actions.send_to_qflist(prompt_bufnr)
        actions.open_qflist(prompt_bufnr)

        -- Perform the replacement in quickfix list
        vim.cmd("cdo s/" .. vim.fn.escape(search_term, "/\\") .. "/" .. vim.fn.escape(replace_term, "/\\") .. "/g")

        -- Save all modified buffers
        vim.cmd("wa")

        print("Replaced '" .. search_term .. "' with '" .. replace_term .. "'")
      end)

      return true
    end,
  })
end, { desc = "Find and replace in project" })

-- Exit terminal mode
vim.keymap.set("t", "jk", "<C-\\><C-n>", { desc = "Exit terminal mode" })
-- Navigate windows from terminal mode
vim.keymap.set("t", "fk", "<C-\\><C-n><C-w>k", { desc = "Move to window above from terminal" })

-- Resize splits by 5 lines/columns at a time
vim.keymap.set({ "n", "t" }, "zj", "<C-w>5-", { desc = "Decrease window height" })
vim.keymap.set({ "n", "t" }, "zk", "<C-w>5+", { desc = "Increase window height" })
vim.keymap.set({ "n", "t" }, "zh", "<C-w>20<", { desc = "Decrease window width" })
vim.keymap.set({ "n", "t" }, "zl", "<C-w>20>", { desc = "Increase window width" })

local _terminal_view = nil

map("n", "fd", function()
  _terminal_view = vim.fn.winsaveview()
  Snacks.terminal()
end, { desc = "Terminal (cwd)" })

map("t", "fd", function()
  vim.cmd("close")
  if _terminal_view then
    vim.fn.winrestview(_terminal_view)
    _terminal_view = nil
  end
end, { desc = "Hide Terminal" })

-- Save and delete buffer (close file)
vim.keymap.set("n", "fm", function()
  if vim.bo.modified then
    vim.cmd("write")
  end
  vim.cmd("bdelete")
end, { desc = "Save and close buffer" })

-- Unbind default Shift behaviors
vim.keymap.set("n", "J", "<Nop>", { noremap = true, silent = true })
vim.keymap.set("n", "K", "<Nop>", { noremap = true, silent = true })
vim.keymap.set("n", "H", "<Nop>", { noremap = true, silent = true })
vim.keymap.set("n", "L", "<Nop>", { noremap = true, silent = true })

local last_git_root = nil

local function find_git_root(path)
  local p = vim.fn.resolve(path or vim.fn.expand("%:p:h")) -- resolve symlinks
  while p and p ~= "/" do
    if vim.fn.isdirectory(p .. "/.git") == 1 then
      return p
    end
    p = vim.fn.fnamemodify(p, ":h")
  end
  return nil
end

local function get_terminal_job_id()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buftype == "terminal" then
      local ok, id = pcall(vim.api.nvim_buf_get_var, buf, "terminal_job_id")
      if ok and id then
        return id
      end
    end
  end
  return nil
end

vim.api.nvim_create_autocmd("BufEnter", {
  callback = function()
    -- only act on real file buffers
    if vim.bo.buftype ~= "" then
      return
    end

    local root = find_git_root()
    if not root or root == last_git_root then
      return
    end

    last_git_root = root

    local job_id = get_terminal_job_id()
    if job_id then
      vim.api.nvim_chan_send(job_id, "cd " .. vim.fn.shellescape(root) .. "\n")
      vim.api.nvim_chan_send(job_id, "clear\n")
    end
  end,
})

-- Buffer navigation with Shift + J/K (using uppercase)
-- These use BufferLine commands to respect visual order
vim.keymap.set("n", "J", function()
  local ok, _ = pcall(vim.cmd, "BufferLineCyclePrev")
  if not ok then
    vim.cmd("bprevious")
  end
end, { desc = "Previous buffer (left)", noremap = true, silent = true })

vim.keymap.set("n", "K", function()
  local ok, _ = pcall(vim.cmd, "BufferLineCycleNext")
  if not ok then
    vim.cmd("bnext")
  end
end, { desc = "Next buffer (right)", noremap = true, silent = true })

vim.keymap.set("n", "H", function()
  if vim.fn.exists(":BufferLineMovePrev") == 2 then
    vim.cmd("BufferLineMovePrev")
  else
    vim.cmd("bprevious")
  end
end, { desc = "Move buffer left", silent = true })

vim.keymap.set("n", "L", function()
  if vim.fn.exists(":BufferLineMoveNext") == 2 then
    vim.cmd("BufferLineMoveNext")
  else
    vim.cmd("bnext")
  end
end, { desc = "Move buffer right", silent = true })

-- Undo tree navigation with Shift + H/L
vim.keymap.set("n", "<", function()
  local ok = pcall(vim.cmd, "earlier")
  if not ok then
    -- Already at the start of undo tree, do nothing
  end
end, { desc = "Undo (backwards in undo tree)", noremap = true, silent = true })

vim.keymap.set("n", ">", function()
  local ok = pcall(vim.cmd, "later")
  if not ok then
    -- Already at the end of undo tree, do nothing
  end
end, { desc = "Redo (forwards in undo tree)", noremap = true, silent = true })
vim.keymap.set("n", "<Esc>", function()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local config = vim.api.nvim_win_get_config(win)
    if config.relative ~= "" then
      vim.api.nvim_win_close(win, true)
      return
    end
  end
  -- If no float, send a real Escape (clears search highlight etc.)
  vim.cmd("nohlsearch")
end, { noremap = true, silent = true })

-- GUI spawns. These need a desktop session, so they no-op with a warning over
-- SSH or on a machine without the tool - see lua/config/env.lua.
local env = require("config.env")

-- The wrapper is a personal script (dotfiles), not something every machine has.
local nvim_term_wrapper = vim.fn.expand("~/.wrappers/nvim-term-wrapper")

vim.keymap.set("n", "<leader>af", function()
  local fm = env.file_manager()
  local dir = vim.fn.expand("%:p:h")
  -- --new-window is a nautilus-ism; other managers just take the path.
  local args = fm == "nautilus" and { fm, "--new-window", dir } or { fm, dir }
  env.spawn(args, "file manager")
end, { desc = "Open current buffer dir in file manager" })

vim.keymap.set("n", "<leader>ac", function()
  env.spawn_terminal("claude", vim.fn.getcwd())
end, { desc = "Open Claude Code in cwd" })

vim.keymap.set("n", "<leader>aC", function()
  env.spawn_terminal("c", vim.fn.getcwd())
end, { desc = "Open code in cwd" })

vim.keymap.set("n", "<leader>ai", function()
  env.spawn_terminal(vim.fn.shellescape(nvim_term_wrapper))
end, { desc = "Open cwd in terminal (nvim wrapper)" })

vim.keymap.set("n", "<leader>aI", function()
  env.spawn_terminal(vim.fn.shellescape(nvim_term_wrapper), vim.fn.expand("%:p:h"))
end, { desc = "Open buffer dir in terminal (nvim wrapper)" })

vim.keymap.set("n", "<C-S-K>", "mzJ`z", { desc = "Join line below (keep cursor)" })

vim.keymap.set("n", "<leader>xd", vim.diagnostic.setloclist, { desc = "Open diagnostics list" })

-- Marks navigation
vim.keymap.set("n", "'", function()
  require("telescope.builtin").marks()
end, { desc = "Browse marks" })

vim.keymap.set("n", "ma", function()
  require("marks").set_next()
end, { desc = "Set next available mark" })

vim.keymap.set("n", "<c-k>", function()
  require("marks").prev()
end, { desc = "Previous mark" })

vim.keymap.set("n", "<c-j>", function()
  require("marks").next()
end, { desc = "Next mark" })

vim.keymap.set("n", "<leader>ma", function()
  require("marks").delete_buf()
end, { desc = "Delete all marks in buffer" })

vim.keymap.set("n", "<leader>ml", function()
  require("marks").delete_line()
end, { desc = "Delete marks on current line" })

vim.keymap.set("n", "<leader>md", function()
  require("telescope.builtin").marks({
    prompt_title = "Delete Marks (Tab to multi-select)",
    attach_mappings = function(prompt_bufnr, map)
      local actions = require("telescope.actions")
      local action_state = require("telescope.actions.state")

      local function delete_marks()
        local current_picker = action_state.get_current_picker(prompt_bufnr)
        local selections = current_picker:get_multi_selection()
        actions.close(prompt_bufnr)

        local auto_marks = {
          ["'"] = true,
          ['"'] = true,
          ["0"] = true,
          ["1"] = true,
          ["2"] = true,
          ["3"] = true,
          ["4"] = true,
          ["5"] = true,
          ["6"] = true,
          ["7"] = true,
          ["8"] = true,
          ["9"] = true,
        }

        local function try_delete(mark)
          if auto_marks[mark] then
            print("Skipping automatic mark '" .. mark .. "'")
            return
          end
          vim.cmd("delmarks " .. mark)
        end

        if #selections > 0 then
          local confirm = vim.fn.input("Delete " .. #selections .. " marks? (y/n): ")
          if confirm:lower() == "y" then
            for _, entry in ipairs(selections) do
              try_delete(entry.display:sub(1, 1))
            end
          end
        else
          local selection = action_state.get_selected_entry()
          local mark = selection.display:sub(1, 1)
          if auto_marks[mark] then
            print("Cannot delete automatic mark '" .. mark .. "'")
            return
          end
          local confirm = vim.fn.input("Delete mark '" .. mark .. "'? (y/n): ")
          if confirm:lower() == "y" then
            vim.cmd("delmarks " .. mark)
            print("Deleted mark '" .. mark .. "'")
          end
        end
      end
      map("i", "<CR>", delete_marks)
      map("n", "<CR>", delete_marks)
      return true
    end,
  })
end, { desc = "Delete marks (Tab to multi-select)" })

vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Scroll down half a page" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Scroll up half a page" })

vim.keymap.set("n", "dd", function()
  if vim.api.nvim_get_current_line():match("^%s*$") then
    return '"_dd'
  end
  return "dd"
end, { expr = true, desc = "Don't yank empty lines" })

local cmake_root = function()
  local path = vim.fn.expand("%:p:h")
  local found = vim.fs.find("CMakeLists.txt", { upward = true, path = path })[1]
  if found then
    return vim.fn.fnamemodify(found, ":h")
  end
  return vim.loop.cwd()
end

vim.keymap.set("n", "<leader>rj", function()
  local search_dir = vim.fn.expand("%:p:h")
  if search_dir == "" then
    search_dir = vim.loop.cwd()
  end
  local root_patterns = { ".git", "package.json", "Cargo.toml", "go.mod", "pyproject.toml", ".env" }
  local root_dir = vim.fs.dirname(vim.fs.find(root_patterns, {
    upward = true,
    path = search_dir,
  })[1])
  local final_dir = root_dir or search_dir
  vim.cmd(string.format("terminal cd %s && dotnet run", vim.fn.shellescape(final_dir)))
  vim.cmd("startinsert")
end, { desc = "Run dotnet binary" })

vim.keymap.set("n", "<leader>rb", function()
  local root = cmake_root()
  -- Grab the project name from CMakeLists.txt (project(...) line)
  local cmake_file = root .. "/CMakeLists.txt"
  local bin = "app"
  for line in io.lines(cmake_file) do
    local name = line:match("^project%((%S+)")
    if name then
      bin = name
      break
    end
  end
  vim.cmd("split")
  vim.cmd(string.format("terminal %s/build/%s", root, bin))
  vim.cmd("startinsert")
end, { desc = "Run CMake binary" })

vim.keymap.set("n", "<leader>rt", function()
  vim.cmd("write")
  local root = cmake_root()
  local build = root .. "/build"
  local cmake_file = root .. "/CMakeLists.txt"
  local bin = "app"
  for line in io.lines(cmake_file) do
    local name = line:match("^project%((%S+)")
    if name then
      bin = name
      break
    end
  end
  vim.cmd("split")
  vim.cmd(string.format("terminal cd %s && cmake --build %s -j$(nproc) && %s/build/%s", root, build, root, bin))
  vim.cmd("startinsert")
end, { desc = "CMake build and run" })

-- this is for the noice window that pops up after you type "function("
-- so you can scroll the docs
vim.keymap.set({ "i", "s" }, "<C-k>", function()
  if not require("noice.lsp").scroll(-4) then
    return "<C-k>"
  end
end, { silent = true, expr = true, desc = "Scroll docs up" })

vim.keymap.set({ "i", "s" }, "<C-j>", function()
  if not require("noice.lsp").scroll(4) then
    return "<C-j>"
  end
end, { silent = true, expr = true, desc = "Scroll docs down" })

local todo = require("project-todo")
todo.setup() -- registers the VimEnter/VimLeave autocmds
vim.keymap.set("n", "<leader>jf", todo.toggle, { desc = "Toggle project todo" })

vim.keymap.set("n", "<leader>aa", function()
  local buffers = vim.api.nvim_list_bufs()
  local count = 0
  for _, buf in ipairs(buffers) do
    if
      vim.api.nvim_buf_is_loaded(buf)
      and vim.bo[buf].buflisted
      and not vim.bo[buf].readonly
      and vim.bo[buf].filetype ~= ""
    then
      require("conform").format({ bufnr = buf, async = false })
      count = count + 1
    end
  end
  vim.cmd("wall")
  vim.notify("Formatted and saved " .. count .. " buffer(s)", vim.log.levels.INFO)
end, { desc = "Format and save all buffers" })

vim.keymap.set("n", "<leader>ag", function()
  -- Get git-changed files relative to repo root
  local git_root = vim.fn.systemlist("git rev-parse --show-toplevel")[1]
  if vim.v.shell_error ~= 0 then
    vim.notify("Not in a git repository", vim.log.levels.WARN)
    return
  end

  local changed_files = vim.fn.systemlist("git diff --name-only HEAD")
  -- Also include untracked/staged
  local staged_files = vim.fn.systemlist("git diff --name-only --cached")

  -- Merge and deduplicate
  local seen = {}
  local all_files = {}
  for _, f in ipairs(changed_files) do
    if not seen[f] then
      seen[f] = true
      table.insert(all_files, f)
    end
  end
  for _, f in ipairs(staged_files) do
    if not seen[f] then
      seen[f] = true
      table.insert(all_files, f)
    end
  end

  if #all_files == 0 then
    vim.notify("No git-changed files found", vim.log.levels.INFO)
    return
  end

  local formatted = 0
  local skipped = 0

  for _, rel_path in ipairs(all_files) do
    local abs_path = git_root .. "/" .. rel_path

    -- Check if already loaded
    local existing_buf = vim.fn.bufnr(abs_path)
    local was_loaded = existing_buf ~= -1 and vim.api.nvim_buf_is_loaded(existing_buf)

    -- Load the buffer if not already open
    local buf = vim.fn.bufadd(abs_path)
    vim.fn.bufload(buf)

    local ft = vim.bo[buf].filetype
    if ft == "" then
      -- Try to detect filetype
      vim.api.nvim_buf_call(buf, function()
        vim.cmd("filetype detect")
      end)
    end

    local ok = require("conform").format({ bufnr = buf, async = false })
    if ok then
      vim.api.nvim_buf_call(buf, function()
        vim.cmd("write")
      end)
      formatted = formatted + 1
    else
      skipped = skipped + 1
    end

    -- Unload buffer if we opened it just for formatting
    if not was_loaded then
      vim.api.nvim_buf_delete(buf, { force = false })
    end
  end

  vim.notify(string.format("Formatted %d file(s), skipped %d (no formatter)", formatted, skipped), vim.log.levels.INFO)
end, { desc = "Format all git-changed files" })

vim.keymap.set("n", "<leader>yp", function()
  vim.fn.setreg("+", vim.fn.expand("%:p"))
  vim.notify("Path copied!")
end)
