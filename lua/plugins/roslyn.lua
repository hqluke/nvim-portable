-- lua/plugins/roslyn.lua
return {
  "seblyng/roslyn.nvim",
  ft = { "cs", "razor" },
  opts = {
    -- Razor is now auto-detected from Mason — no extensions block needed
  },
}
