return {
  "folke/snacks.nvim",
  opts = {
    dashboard = {
      preset = {
        keys = {
          { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
          { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
          { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
          { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
          -- Projects picker that opens file picker after selection
          {
            icon = " ",
            key = "j",
            desc = "Projects",
            action = function()
              local ok, telescope = pcall(require, "telescope")
              if ok then
                local has_project = pcall(telescope.load_extension, "project")
                if has_project then
                  require("telescope").extensions.project.project({
                    attach_mappings = function(prompt_bufnr, map)
                      local actions = require("telescope.actions")
                      local action_state = require("telescope.actions.state")

                      actions.select_default:replace(function()
                        local selection = action_state.get_selected_entry()
                        actions.close(prompt_bufnr)

                        local project_path = selection.value
                        vim.cmd("cd " .. project_path)

                        -- Open Telescope file finder in the selected project with multi-select
                        vim.schedule(function()
                          require("telescope.builtin").find_files({
                            cwd = project_path,
                            hidden = true,
                            follow = true,
                            file_ignore_patterns = { "node_modules/", "%.git/" },
                            prompt_title = "Select Files (Tab to multi-select)",
                            attach_mappings = function(prompt_bufnr2, map2)
                              local function open_multi_or_single()
                                local current_picker = action_state.get_current_picker(prompt_bufnr2)
                                local selections = current_picker:get_multi_selection()

                                actions.close(prompt_bufnr2)

                                if #selections > 0 then
                                  for _, entry in ipairs(selections) do
                                    vim.cmd("badd " .. vim.fn.fnameescape(entry.value or entry[1]))
                                  end
                                  -- Open the first selected file
                                  vim.cmd("edit " .. vim.fn.fnameescape(selections[1].value or selections[1][1]))
                                  print("Opened " .. #selections .. " files")
                                else
                                  local file_selection = action_state.get_selected_entry()
                                  vim.cmd("edit " .. vim.fn.fnameescape(file_selection.value or file_selection[1]))
                                end
                              end

                              map2("i", "<CR>", open_multi_or_single)
                              map2("n", "<CR>", open_multi_or_single)

                              return true
                            end,
                          })
                        end)
                      end)

                      return true
                    end,
                  })
                else
                  require("telescope.builtin").oldfiles({
                    cwd_only = false,
                    prompt_title = "Recent Projects",
                  })
                end
              else
                Snacks.dashboard.pick("projects")
              end
            end,
          },
          {
            icon = " ",
            key = "c",
            desc = "Config",
            action = function()
              require("telescope.builtin").find_files({
                cwd = vim.fn.stdpath("config"),
                follow = true,
                hidden = true,
                find_command = { "find", ".", "-name", "*.lua" },
              })
            end,
          },
          {
            icon = " ",
            key = "k",
            desc = "Sessions",
            action = function()
              require("resession_util").pick_and_load()
            end,
          },
          {
            icon = " ",
            key = "l",
            desc = "Restore Session",
            action = function()
              require("resession").load("__last", { silence_errors = true })
            end,
          },
          { icon = "󰒲 ", key = "L", desc = "Lazy", action = ":Lazy", enabled = package.loaded.lazy ~= nil },
          { icon = " ", key = "q", desc = "Quit", action = ":qa" },
        },
      },
    },
  },
}
