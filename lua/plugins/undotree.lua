return {
  "mbbill/undotree",
  keys = {
    { "<leader>gu", "<cmd>UndotreeToggle<CR>", desc = "Undo Tree" },
  },
  config = function()
    vim.g.undotree_WindowLayout = 2 -- layout that supports left positioning
    vim.g.undotree_SplitLocation = "left"
    vim.g.undotree_SplitWidth = 40
    vim.g.undotree_SetFocusWhenToggle = 1
  end,
}
