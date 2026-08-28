return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      javascript = { "prettierd" },
      javascriptreact = { "prettierd" },
      typescript = { "prettierd" },
      typescriptreact = { "prettierd" },
      json = { "prettierd" },
      html = { "djlint" },
      htmldjango = { "djlint" },
      css = { "prettierd" },
      markdown = { "prettierd" },
      python = { "black" },
      ejs = { "prettier" },
      cs = { "csharpier" },
      cshtml = { "prettier" },
      cpp = { "clang_format" },
      c = { "clang_format" },
      axaml = { "prettier" },
    },
    formatters = {
      djlint = {
        command = vim.fn.stdpath("data") .. "/mason/bin/djlint",
      },
      csharpier = {
        command = vim.fn.expand("~/.dotnet/tools/csharpier"),
        stdin = true,
      },
      prettier = {
        prepend_args = {},
      },
    },
  },
}
