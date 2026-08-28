return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    window = {
      mappings = {
        ["e"] = "close_window",
        ["<tab>"] = "copy_to_clipboard",
        ["<cr>"] = function(state)
          local clipboard = state.clipboard or {}
          local clipboard_keys = vim.tbl_keys(clipboard)

          if #clipboard_keys > 0 then
            -- Open all clipboard files
            local opened = 0
            for path, item in pairs(clipboard) do
              if item.node.type == "file" then
                vim.cmd("badd " .. vim.fn.fnameescape(path))
                opened = opened + 1
              end
            end
            -- Edit the first one
            local first = clipboard_keys[1]
            if clipboard[first].node.type == "file" then
              vim.cmd("edit " .. vim.fn.fnameescape(first))
            end
            -- Clear clipboard after opening
            state.clipboard = {}
            print("Opened " .. opened .. " files")
          else
            require("neo-tree.sources.filesystem.commands").open(state)
          end
        end,
      },
    },
  },
}
