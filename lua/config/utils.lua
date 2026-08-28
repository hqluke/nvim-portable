-- lua/config/utils.lua
_G.OpenDirInTelescope = function(dir)
  vim.cmd("cd " .. dir)
  require("telescope.builtin").find_files({
    cwd = dir,
    hidden = true,
    follow = true,
    file_ignore_patterns = { "node_modules/", "%.git/" },
    prompt_title = "Select Files (Tab to multi-select)",
    attach_mappings = function(prompt_bufnr, map)
      local actions = require("telescope.actions")
      local action_state = require("telescope.actions.state")
      local function open_multi_or_single()
        local current_picker = action_state.get_current_picker(prompt_bufnr)
        local selections = current_picker:get_multi_selection()
        actions.close(prompt_bufnr)
        if #selections > 0 then
          for _, entry in ipairs(selections) do
            vim.cmd("badd " .. vim.fn.fnameescape(entry.value or entry[1]))
          end
          vim.cmd("edit " .. vim.fn.fnameescape(selections[1].value or selections[1][1]))
        else
          local sel = action_state.get_selected_entry()
          vim.cmd("edit " .. vim.fn.fnameescape(sel.value or sel[1]))
        end
      end
      map("i", "<CR>", open_multi_or_single)
      map("n", "<CR>", open_multi_or_single)
      return true
    end,
  })
end
