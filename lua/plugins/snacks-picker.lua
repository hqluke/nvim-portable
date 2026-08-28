return {
  "folke/snacks.nvim",
  opts = {
    picker = {
      win = {
        -- Adds Ctrl+h as an alias for snacks' built-in Alt+h "toggle hidden files".
        -- Both work; Ctrl+h is here because it's easier to reach and doesn't collide
        -- with terminal/WM Alt bindings on some machines.
        input = {
          keys = {
            ["<c-h>"] = { "toggle_hidden", mode = { "i", "n" } },
          },
        },
        list = {
          keys = {
            ["<c-h>"] = "toggle_hidden",
          },
        },
      },
    },
  },
}
