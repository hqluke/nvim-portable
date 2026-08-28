-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged" }, {
  callback = function()
    if vim.bo.modifiable and vim.bo.buftype == "" then
      vim.cmd("silent! write")
    end
  end,
})
-- Auto-compile Java files on save
vim.api.nvim_create_autocmd("BufWritePost", {
  pattern = "*.java",
  callback = function()
    vim.defer_fn(function()
      require("jdtls").compile("full")
      vim.notify("Recompiled", vim.log.levels.INFO)
    end, 100)
  end,
})

vim.api.nvim_create_autocmd({ "BufWritePost" }, {
  callback = function()
    -- Safely try to require nvim-lint
    local ok, lint = pcall(require, "lint")
    if not ok then
      return -- nvim-lint not installed, skip
    end

    local ft = vim.bo.filetype
    if lint.linters_by_ft[ft] then
      lint.try_lint()
    end
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client or client.name ~= "roslyn" then
      return
    end

    require("config.lsp_keymaps")(args.buf)

    vim.defer_fn(function()
      local ok, navic = pcall(require, "nvim-navic")
      if ok and client.server_capabilities.documentSymbolProvider then
        navic.attach(client, args.buf)
      end
    end, 2000)
  end,
})
-- Also set it immediately for the current session
vim.api.nvim_set_hl(0, "Normal", { fg = "#FFD700" }) -- yellow
