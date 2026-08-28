return {
  "nvim-mini/mini.surround",
  opts = {
    custom_surroundings = {
      -- Define 'D' to wrap in a div with a class
      d = {
        input = {
          -- Matches <div> or <div class="...">
          "^<div[^>]*>",
          "^</div>$",
        },
        output = function()
          -- Prompt user for the class name
          local class_name = vim.fn.input("Div class name: ")
          if class_name == "" then
            class_name = "class"
          end -- Default fallback
          -- Return the left and right strings to insert
          return {
            left = '<div class="' .. class_name .. '">',
            right = "</div>",
          }
        end,
      },
      -- Define 'f' to wrap in an Obsidian-style python code fence
      f = {
        input = {
          "^```python\n",
          "\n```$",
        },
        output = { left = "```python\n", right = "\n```" },
      },
    },
    highlight_duration = 2000,
    mappings = {
      add = "sa",
      delete = "sd",
      find = "sf",
      find_left = "sF",
      highlight = "sh",
      replace = "sr",
      update_n_lines = "sn",
      suffix_last = "l",
      suffix_next = "n",
    },
    n_lines = 20,
    respect_selection_type = false,
    search_method = "cover",
    silent = true, -- changed
  },
}
