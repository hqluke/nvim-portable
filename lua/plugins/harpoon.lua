return {
  "ThePrimeagen/harpoon",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope.nvim",
  },
  config = function()
    require("harpoon").setup({})

    local telescope = require("telescope")
    local actions = require("telescope.actions")

    telescope.setup({
      defaults = {
        preview = {
          timeout = 500,
        },
        mappings = {
          n = {
            -- Auto-focus filter when pressing /
            ["/"] = function(prompt_bufnr)
              require("telescope.actions").to_fuzzy_refine(prompt_bufnr)
            end,

            -- Preview window scrolling (up/down)
            ["<M-j>"] = actions.preview_scrolling_down,
            ["<M-k>"] = actions.preview_scrolling_up,

            -- Preview window scrolling (left/right) - these shift the view horizontally
            ["<M-l>"] = actions.preview_scrolling_right,
            ["<M-h>"] = actions.preview_scrolling_left,

            -- Move selection
            ["j"] = actions.move_selection_next,
            ["k"] = actions.move_selection_previous,
          },

          i = {
            -- Preview window scrolling (up/down)
            ["<M-j>"] = actions.preview_scrolling_down,
            ["<M-k>"] = actions.preview_scrolling_up,

            -- Preview window scrolling (left/right) - these shift the view horizontally
            ["<M-l>"] = actions.preview_scrolling_right,
            ["<M-h>"] = actions.preview_scrolling_left,
          },
        },
      },
    })

    telescope.load_extension("harpoon")
  end,
}
