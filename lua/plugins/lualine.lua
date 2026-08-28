return {
  "nvim-lualine/lualine.nvim",
  opts = {
    options = {
      theme = "auto",
      section_separators = "",
      component_separators = "",
    },
    sections = {
      lualine_a = {},
      lualine_b = {},
      lualine_c = {
        { "filename", path = 1 },
        {
          function()
            local ok, navic = pcall(require, "nvim-navic")
            if ok and navic.is_available() then
              return navic.get_location()
            end
            return ""
          end,
          cond = function()
            local ok, navic = pcall(require, "nvim-navic")
            return ok and navic.is_available()
          end,
        },
      },
      lualine_x = {
        {
          "diagnostics",
          diagnostics_color = {
            error = { fg = "#666666" },
            warn = { fg = "#666666" },
            info = { fg = "#666666" },
            hint = { fg = "#666666" },
          },
        },
        "progress",
      },
      lualine_y = {},
      lualine_z = {
        function()
          return os.date("%I:%M "):gsub("^0", "") .. os.date("%p"):lower()
        end,
      },
    },
    inactive_sections = {
      lualine_a = {},
      lualine_b = {},
      lualine_c = { "filename" },
      lualine_x = { "location" },
      lualine_y = {},
      lualine_z = {},
    },
  },
}
