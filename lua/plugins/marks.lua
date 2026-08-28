-- ~/.config/nvim/lua/plugins/marks.lua
return {
  "chentoast/marks.nvim",
  event = "BufReadPre",
  config = function()
    require("marks").setup({
      default_mappings = false,
      signs = true,
      mappings = {},
    })
  end,
}
