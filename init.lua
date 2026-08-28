-- bootstrap lazy.nvim, LazyVim and your plugins

vim.api.nvim_set_hl(0, "DiagnosticError", { fg = "#777777" })
vim.api.nvim_set_hl(0, "DiagnosticWarn", { fg = "#777777" })
vim.api.nvim_set_hl(0, "DiagnosticInfo", { fg = "#777777" })
vim.api.nvim_set_hl(0, "DiagnosticHint", { fg = "#777777" })
vim.api.nvim_set_hl(0, "DiagnosticSignError", { fg = "#666666" })
vim.api.nvim_set_hl(0, "DiagnosticSignWarn", { fg = "#666666" })
vim.api.nvim_set_hl(0, "DiagnosticSignInfo", { fg = "#666666" })
vim.api.nvim_set_hl(0, "DiagnosticSignHint", { fg = "#666666" })
vim.api.nvim_set_hl(0, "@keyword", { fg = "#D7BA7D" })
vim.api.nvim_set_hl(0, "@keyword.lua", { fg = "#D7BA7D" })
vim.api.nvim_set_hl(0, "BufferLineCloseButtonSelected", { fg = "#666666" })
vim.api.nvim_set_hl(0, "NavicSeparator", { fg = "#666666", bg = "#262626" })
vim.api.nvim_set_hl(0, "NavicText", { fg = "#D7BA7D", bg = "#262626" })
vim.api.nvim_set_hl(0, "NoiceCmdlinePopupBorder", { fg = "#D7BA7D" })
vim.api.nvim_set_hl(0, "NoiceConfirmBorder", { fg = "#D7BA7D" })
vim.api.nvim_set_hl(0, "NoiceCmdlinePopupBorderSearch", { fg = "#D7BA7D" })
vim.api.nvim_set_hl(0, "FloatBorder", { fg = "#D7BA7D" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#262626" })

vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    vim.api.nvim_set_hl(0, "BufferLineCloseButtonSelected", { fg = "#666666" })
    vim.api.nvim_set_hl(0, "NeoTreeTitle", { fg = "#D3BA7D" })
    vim.api.nvim_set_hl(0, "NavicSeparator", { fg = "#888888", bg = "#262626" })
    vim.api.nvim_set_hl(0, "NavicText", { fg = "#c1a770", bg = "#262626" })
    vim.api.nvim_set_hl(0, "FloatBorder", { fg = "#D7BA7D" })
    vim.api.nvim_set_hl(0, "NoiceCmdlinePopupBorder", { fg = "#D7BA7D" })
    vim.api.nvim_set_hl(0, "NoiceConfirmBorder", { fg = "#D7BA7D" })
    vim.api.nvim_set_hl(0, "NoiceCmdlinePopupBorderSearch", { fg = "#D7BA7D" })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#262626" })
    vim.api.nvim_set_hl(0, "NoiceCmdlineIcon", { fg = "#D7BA7D" })
    vim.api.nvim_set_hl(0, "NoiceCmdlineText", { fg = "#D7BA7D" })
  end,
})

-- Default text color is set in autocmds. Currently yellow.

vim.api.nvim_create_autocmd("WinClosed", {
  callback = function(args)
    local closed_win = tonumber(args.match)
    local wins = vim.api.nvim_list_wins()
    local real_wins = 0
    for _, win in ipairs(wins) do
      if win ~= closed_win then
        local buf = vim.api.nvim_win_get_buf(win)
        local ok, ft = pcall(vim.api.nvim_buf_get_option, buf, "filetype")
        if ok and ft ~= "neo-tree" then
          real_wins = real_wins + 1
        end
      end
    end
    if real_wins == 0 then
      vim.schedule(function()
        vim.cmd("qall!")
      end)
    end
  end,
})

require("config.utils")

vim.filetype.add({
  extension = {
    ejs = "ejs",
    cshtml = "razor",
    razor = "razor",
    axaml = "xml",
    prisma = "prisma",
  },
  filename = {},
})

-- Configure EJS and cshtml files to use HTML parser
vim.treesitter.language.register("html", "ejs")
vim.treesitter.language.register("html", "razor")
vim.treesitter.language.register("xml", "axaml")

vim.cmd("command! LspInfo checkhealth vim.lsp")

require("config.lazy")
