require("config.remote_clipboard").setup()
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.g.lazyvim_ts_lsp = "ts_ls"
-- Options are automatically loaded before lazy.nvim startup
vim.opt.relativenumber = true
vim.opt.number = true
-- Disable swap files
vim.opt.swapfile = false
vim.o.winborder = "rounded"
-- Persistent undo. Kept in the state dir rather than inside the config repo,
-- so undo history never shows up as untracked files in `git status`.
vim.opt.undofile = true
vim.opt.undodir = vim.fn.stdpath("state") .. "/undodir"
vim.opt.autoread = true
vim.cmd([[
  au FocusGained,BufEnter,CursorHold,CursorHoldI * checktime
]])
vim.opt.ignorecase = true -- case-insensitive search…
vim.opt.smartcase = true -- …unless uppercase letters are used
vim.opt.expandtab = true -- use spaces instead of tabs
vim.opt.shiftwidth = 4 -- indentation width
vim.opt.tabstop = 4 -- how many spaces a tab counts for
vim.opt.smartindent = true -- smarter autoindent
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
-- Ensure true color support
vim.opt.termguicolors = true

-- Text wrapping
vim.opt.textwidth = 140 -- your line is about 140 characters
vim.opt.wrap = true -- enable soft wrap for display
vim.opt.linebreak = true -- wrap at word boundaries

-- Disable textwidth specifically for Python
vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function()
    vim.opt_local.textwidth = 0 -- disable hard wrapping
  end,
})
