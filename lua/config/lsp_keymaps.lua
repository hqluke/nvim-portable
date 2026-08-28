-- Shared LSP keybinds, applied from each language server's on_attach.
--
-- This lives in its own module rather than as a global assigned by keymaps.lua.
-- keymaps.lua only runs on the VeryLazy event, so a server that attached before
-- that fired would hit a nil global and the whole on_attach would error out
-- ("attempt to call global 'setup_lsp_keymaps'"), silently costing that buffer
-- every LSP keybind. Requiring a module has no such ordering dependency.

-- The float-window Esc/q handler only needs to exist once, not per attached
-- buffer, so it's registered at module load instead of inside the function.
vim.api.nvim_create_autocmd("WinEnter", {
  callback = function()
    local win = vim.api.nvim_get_current_win()
    local config = vim.api.nvim_win_get_config(win)
    if config.relative ~= "" then
      local buf = vim.api.nvim_win_get_buf(win)
      -- Allow scrolling
      vim.wo[win].scrolloff = 0
      -- Escape closes and returns to previous window
      vim.keymap.set("n", "<Esc>", function()
        vim.api.nvim_win_close(win, true)
      end, { buffer = buf, nowait = true, silent = true })
      vim.keymap.set("n", "q", function()
        vim.api.nvim_win_close(win, true)
      end, { buffer = buf, nowait = true, silent = true })
    end
  end,
})

---@param bufnr integer
return function(bufnr)
  local map = function(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
  end

  map("n", "gd", function()
    require("telescope.builtin").lsp_definitions()
  end, "Go to Definition")

  map("n", "gr", function()
    require("telescope.builtin").lsp_references({ include_declaration = false })
  end, "References")

  map("n", "gi", function()
    require("telescope.builtin").lsp_implementations()
  end, "Implementations")

  map("n", "go", function()
    require("telescope.builtin").lsp_type_definitions()
  end, "Type Definition")

  -- Enter the hover window so scrolling actually works
  map("n", "gh", function()
    local hover = require("hover")

    for _, win in ipairs(vim.api.nvim_list_wins()) do
      local config = vim.api.nvim_win_get_config(win)
      if config.relative ~= "" then
        -- Already open: if we're IN it, close it; if we're outside, enter it
        if vim.api.nvim_get_current_win() == win then
          vim.api.nvim_win_close(win, true)
        else
          vim.api.nvim_set_current_win(win)
        end
        return
      end
    end

    hover.open({ init = true })
  end, "Hover docs / toggle hover window")

  map("n", "gH", function()
    require("hover").select({})
  end, "Select hover provider")

  map("n", "<leader>rn", vim.lsp.buf.rename, "Rename Symbol")

  map("n", "<leader>ca", vim.lsp.buf.code_action, "Code Action")

  map("n", "<leader>fm", function()
    vim.lsp.buf.format({ async = true })
  end, "Format")
end
