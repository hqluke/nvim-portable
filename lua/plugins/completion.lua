return {
  "saghen/blink.cmp",
  dependencies = { "rafamadriz/friendly-snippets" },
  version = "1.*",
  opts = function(_, opts)
    -- Clear any potentially problematic fields from LazyVim
    opts.sources = opts.sources or {}
    opts.sources.compat = nil

    return vim.tbl_deep_extend("force", opts, {
      keymap = {
        -- Accept the selected completion. <Tab> is left on blink's default
        -- ({ "snippet_forward", "fallback" }), so it jumps between snippet
        -- placeholders and otherwise inserts a literal Tab.
        ["<C-\\>"] = { "select_and_accept" },
      },

      appearance = {
        nerd_font_variant = "mono",
        use_nvim_cmp_as_default = true,
      },

      completion = {
        accept = {
          auto_brackets = {
            enabled = true,
          },
        },

        menu = {
          enabled = true,
          min_width = 15,
          max_height = 10,
          border = "rounded",
          winblend = 0,
          draw = {
            columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "kind" } },
          },
        },

        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
          update_delay_ms = 50,
          window = {
            border = "rounded",
            winblend = 0,
          },
        },

        ghost_text = {
          enabled = false,
        },

        list = {
          selection = {
            preselect = true,
            auto_insert = true,
          },
        },
      },

      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },

      signature = {
        enabled = false,
        window = {
          border = "rounded",
          winblend = 0,
        },
      },
    })
  end,
  opts_extend = { "sources.default" },
  config = function(_, opts)
    require("blink.cmp").setup(opts)

    -- Disable blink.cmp in Neo-tree and other special buffers
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "neo-tree", "neo-tree-popup" },
      callback = function(event)
        vim.b[event.buf].blink_cmp_enabled = false
      end,
    })
  end,
}
