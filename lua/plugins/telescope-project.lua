return {
  "nvim-telescope/telescope-project.nvim",
  dependencies = {
    "nvim-telescope/telescope.nvim",
  },
  config = function()
    -- Only hand telescope-project directories that actually exist. It prints
    -- "<dir> is not accessible by the current user!" on every invocation for a
    -- missing base_dir, which is noise on a fresh machine that has no ~/repos.
    -- $NVIM_PROJECT_DIRS overrides the list (colon-separated, like $PATH).
    local candidates = vim.split(vim.env.NVIM_PROJECT_DIRS or "~/repos:~/code:~/projects", ":", { trimempty = true })
    local base_dirs = {}
    for _, dir in ipairs(candidates) do
      local path = vim.fn.expand(dir)
      if vim.fn.isdirectory(path) == 1 then
        table.insert(base_dirs, { path = path, max_depth = 8 })
      end
    end

    require("telescope").setup({
      extensions = {
        project = {
          base_dirs = base_dirs,
          hidden_files = true, -- Show hidden files
          order_by = "recent", -- Sort by most recently used
          on_project_selected = function(prompt_bufnr)
            -- Get the selected project path
            local actions = require("telescope.actions")
            local action_state = require("telescope.actions.state")
            local selection = action_state.get_selected_entry()

            -- Close telescope
            actions.close(prompt_bufnr)

            -- Change to the project directory
            local project_path = selection.value
            vim.cmd("cd " .. project_path)

            -- Open Telescope file finder in the project
            vim.schedule(function()
              require("telescope.builtin").find_files({
                hidden = true,
                file_ignore_patterns = { "node_modules/", "%.git/" },
              })
            end)
          end,
        },
      },
    })
    require("telescope").load_extension("project")
  end,
}
