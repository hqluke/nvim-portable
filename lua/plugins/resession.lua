return {
  { "folke/persistence.nvim", enabled = false },
  {
    "stevearc/resession.nvim",
    opts = {},
    config = function(_, opts)
      local resession = require("resession")
      resession.setup(opts)

      -- The snacks dashboard zeroes showtabline/laststatus while it's open and
      -- restores them via an autocmd on close. Loading a session from the
      -- dashboard wipes that buffer with events ignored, so the restore never
      -- fires and the bufferline/statusline stay hidden. Track the good values
      -- and re-apply them after every session load.
      local good = { showtabline = 2, laststatus = 3 }
      vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
        callback = function()
          if vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) ~= "" then
            if vim.o.showtabline ~= 0 then
              good.showtabline = vim.o.showtabline
            end
            if vim.o.laststatus ~= 0 then
              good.laststatus = vim.o.laststatus
            end
          end
        end,
      })
      resession.add_hook("post_load", function()
        vim.schedule(function()
          -- Restore the options the dashboard zeroed (its own restore autocmd
          -- doesn't fire when resession wipes the dashboard buffer).
          if vim.o.showtabline == 0 then
            vim.o.showtabline = good.showtabline
          end
          if vim.o.laststatus == 0 then
            vim.o.laststatus = good.laststatus
          end
          -- Force bufferline to rebuild its buffer list (state.components).
          -- It's normally only rebuilt when the tabline expression evaluates on
          -- a real redraw; loading from the dashboard skips that, leaving the
          -- tab bar empty and K/J cycling broken until some later event. Calling
          -- the tabline function directly rebuilds the list unconditionally.
          if _G.nvim_bufferline then
            pcall(_G.nvim_bufferline)
          end
          pcall(vim.cmd.redrawtabline)
        end)
      end)

      -- Returns true if there's at least one real, listed file buffer open.
      -- Prevents an empty/dashboard-only nvim from clobbering the last real session.
      local function has_real_buffers()
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if
            vim.bo[buf].buflisted
            and vim.bo[buf].buftype == ""
            and vim.api.nvim_buf_get_name(buf) ~= ""
          then
            return true
          end
        end
        return false
      end

      -- Auto-save the working set to a single "__last" session on exit.
      -- "l" / <leader>kl restore this — the "oops I closed too early" safety net.
      vim.api.nvim_create_autocmd("VimLeavePre", {
        callback = function()
          if has_real_buffers() then
            resession.save("__last", { notify = false })
          end
        end,
      })
    end,
  },
}
