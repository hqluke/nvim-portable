return {
  "nvim-treesitter/nvim-treesitter",
  opts = function(_, opts)
    vim.list_extend(opts.ensure_installed or {}, {
      "html",
      "javascript",
      "css",
      "c_sharp",
      "cpp",
      "prisma",
      "razor",
      "typescript",
      "tsx",
      "lua",
      "python",
      "go",
      "java",
      "php",
      "sql",
      "json",
      "yaml",
    })
    return opts
  end,
  config = function(_, opts)
    local parsers = require("nvim-treesitter.parsers")
    local razor_config = {
      install_info = {
        url = "https://github.com/tris203/tree-sitter-razor",
        files = { "src/parser.c" },
        branch = "main",
        revision = "fe46ce5ea7d844e53d59bc96f2175d33691c61c5",
      },
      filetype = "razor",
    }

    if parsers.get_parser_configs then
      parsers.get_parser_configs().razor = razor_config
    else
      parsers.list = parsers.list or {}
      (parsers.list --[[@as table<string, any>]]).razor = razor_config

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "prisma",
        callback = function(args)
          pcall(vim.treesitter.start, args.buf, "prisma")
        end,
      })
    end

    require("nvim-treesitter").setup(opts)

    -- The rewritten nvim-treesitter no longer auto-installs `ensure_installed`
    -- parsers in setup(); do it explicitly, skipping ones already installed.
    local installed = require("nvim-treesitter.config").get_installed()
    local missing = vim.tbl_filter(function(lang)
      return not vim.tbl_contains(installed, lang)
    end, opts.ensure_installed or {})
    if #missing > 0 then
      require("nvim-treesitter").install(missing)
    end
  end,
}
