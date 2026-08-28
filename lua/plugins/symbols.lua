return {
  {
    "folke/trouble.nvim",
    optional = true,
  },

  {
    "stevearc/aerial.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    keys = {
      {
        "fj",
        function()
          require("telescope").extensions.aerial.aerial()
        end,
        desc = "Fuzzy find symbols (Telescope)",
      },
      -- keep sidebar available if you ever want it
      {
        "fJ",
        function()
          local aerial = require("aerial")
          if aerial.is_open() then
            aerial.close_all()
          else
            aerial.open({ direction = "left", focus = true })
          end
        end,
        desc = "Symbol outline sidebar",
      },
    },
    opts = {
      layout = {
        default_direction = "left",
        placement = "edge",
        min_width = 50,
        max_width = 50,
      },

      backends = { "lsp", "treesitter", "markdown", "asciidoc", "man" },

      highlight_on_hover = true,
      autoscroll = true,
      show_guides = true,
      close_on_select = false,

      filter_kind = {
        "Class",
        "Constructor",
        "Enum",
        "Function",
        "Interface",
        "Method",
        "Module",
        "Namespace",
        "Package",
        "Struct",
        "Trait",
        "Type",
      },

      keymaps = {
        ["<CR>"] = "actions.jump",
        ["<C-v>"] = "actions.jump_vsplit",
        ["<C-s>"] = "actions.jump_split",
        ["p"] = "actions.scroll",
        ["q"] = "actions.close",
        ["<Esc>"] = "actions.close",
        ["?"] = "actions.show_help",
      },
    },
    config = function(_, opts)
      require("aerial").setup(opts)
      require("telescope").load_extension("aerial")
    end,
  },
}
