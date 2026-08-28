-- Custom themes that won't be overwritten by Omarchy
return {
  -- Personal theme
  {
    -- dir = "~/repos/theme.nvim",
    "hqluke/theme.nvim",
    lazy = false,
    priority = 1000,
    enabled = true,
    config = function()
      vim.cmd.colorscheme("vscode")
    end,
  },
  -- VSCode theme
  {
    "Mofiqul/vscode.nvim",
    lazy = false,
    priority = 1000,
    enabled = false, -- Set to true to use this theme
    config = function()
      require("vscode").setup({
        -- OPTIONAL SETTINGS
        -- transparent = true,
        -- italic_comments = true,
        -- disable_nvimtree_bg = true,
      })

      -- Load the theme
      vim.cmd("colorscheme vscode")
    end,
  },

  -- Matrix theme
  {
    "luisiacc/the-matrix.nvim",
    lazy = false,
    priority = 1000,
    enabled = false,
    config = function()
      vim.opt.termguicolors = true
      vim.defer_fn(function()
        vim.cmd("colorscheme thematrix")
      end, 100)
    end,
  },

  -- Pink Moon theme
  {
    "sts10/vim-pink-moon",
    lazy = false,
    priority = 1000,
    enabled = false, -- Set to true to use this theme
    config = function()
      vim.o.background = "dark"
      vim.cmd("colorscheme pink-moon")
    end,
  },

  -- Black Metal theme
  {
    "metalelf0/black-metal-theme-neovim",
    lazy = false,
    priority = 1000,
    enabled = false,
    config = function()
      vim.opt.termguicolors = true
      -- Can be one of: bathory | burzum | dark-funeral | darkthrone | emperor | gorgoroth | immortal |
      -- impaled-nazarene | khold | marduk | mayhem | nile | taake | thyrfing | venom | windir

      -- vim.cmd("colorscheme windir")

      -- Disable LSP semantic tokens that override theme colors
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client then
            client.server_capabilities.semanticTokensProvider = nil
          end
        end,
      })

      -- Also clear any existing LSP highlights and link them to standard groups
      vim.defer_fn(function()
        vim.cmd("colorscheme immortal")

        -- Clear LSP semantic token highlights
        -- vim.api.nvim_set_hl(0, "@lsp.type.variable.javascript", { link = "Identifier" })
        -- vim.api.nvim_set_hl(0, "@lsp.mod.defaultLibrary.javascript", { link = "Special" })
        -- vim.api.nvim_set_hl(0, "@lsp.typemod.variable.defaultLibrary.javascript", { link = "Special" })
        -- vim.api.nvim_set_hl(0, "@variable.builtin.javascript", { link = "Special" })
      end, 100)
    end,
  },
  -- Strawberry theme
  {
    "bringsrain/strawberry",
    lazy = false,
    priority = 1000,
    enabled = false, -- Set to true to use this theme
    config = function()
      vim.opt.termguicolors = true
      vim.cmd("colorscheme strawberry-dark")
    end,
  },
  {
    "Integralist/hart-foundation",
    lazy = false,
    priority = 1000,
    enabled = false, -- Set to true to use this theme
    config = function()
      vim.opt.termguicolors = true
      vim.cmd("colorscheme hart-foundation")
    end,
  },
  {
    "rebelot/kanagawa.nvim",
    lazy = false,
    priority = 1000,
    enabled = false, -- Set to true to use this theme
    config = function()
      vim.opt.termguicolors = true

      vim.defer_fn(function()
        -- vim.cmd("colorscheme kanagawa-wave")
        vim.cmd("colorscheme kanagawa-dragon")
        -- vim.cmd("colorscheme kanagawa-lotus")
      end, 100)
    end,
  },
  {
    "navarasu/onedark.nvim",
    lazy = false,
    priority = 1000,
    enabled = false,
    config = function()
      -- Set termguicolors BEFORE setup
      vim.opt.termguicolors = true

      require("onedark").setup({
        style = "", -- Try: 'dark', 'darker', 'cool', 'deep', 'warm', 'warmer', 'light'
        transparent = false,
        term_colors = true,
        ending_tildes = false,
        cmp_itemkind_reverse = false,

        code_style = {
          comments = "italic",
          keywords = "none",
          functions = "none",
          strings = "none",
          variables = "none",
        },

        lualine = {
          transparent = false,
        },

        colors = {},
        highlights = {},

        diagnostics = {
          darker = true,
          undercurl = true,
          background = true,
        },
      })

      -- Load the theme
      require("onedark").load()
      vim.defer_fn(function()
        vim.cmd("colorscheme onedark")
      end, 100)
    end,
  },
}
