return {
  "mason-org/mason.nvim",
  opts = {
    registries = {
      "github:mason-org/mason-registry",
      "github:Crashdummyy/mason-registry",
    },
    -- NOTE: LazyVim sets `opts_extend = { "ensure_installed" }` on mason.nvim, so
    -- this list is APPENDED to what LazyVim and its extras already request - it
    -- does not replace them. Listing a package they already install puts it in
    -- the list twice, and mason's refresh() then calls install() on it twice in
    -- the same loop, which fails with "Package is already installing".
    --
    -- Already provided upstream, so deliberately not repeated here:
    --   stylua, shfmt          - LazyVim core
    --   java-debug-adapter, java-test - lazyvim.plugins.extras.lang.java
    ensure_installed = {
      "shellcheck",
      "flake8",
      "roslyn",
      "clangd",
      "clang-format",
      "black",
      "csharp-language-server",
      "css-lsp",
      "emmet-language-server",
      "eslint-lsp",
      "html-lsp",
      "jdtls",
      "js-debug-adapter",
      "lua-language-server",
      "omnisharp",
      "prettier",
      "prettierd",
      "pyright",
      "ruff",
      "prisma-language-server",
      "typescript-language-server",
      "lemminx",
      "djlint",
    },
  },
}
