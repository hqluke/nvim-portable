return {
  -- Disable LazyVim's default DAP config if it exists
  {
    "mfussenegger/nvim-dap",
    optional = true,
    config = function() end, -- Override with empty config
  },
  -- Required dependency for nvim-dap-ui
  { "nvim-neotest/nvim-nio" },
  -- UI for debugger
  {
    "rcarriga/nvim-dap-ui",
    dependencies = {
      "mfussenegger/nvim-dap",
      "nvim-neotest/nvim-nio",
    },
    config = function()
      require("dapui").setup()
      local dap = require("dap")
      dap.listeners.after.event_initialized["dapui_config"] = function()
        require("dapui").open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        require("dapui").close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        require("dapui").close()
      end
    end,
  },
  -- Mason installer for debuggers
  {
    "jay-babu/mason-nvim-dap.nvim",
    dependencies = { "mfussenegger/nvim-dap", "mason-org/mason.nvim" },
    opts = {
      ensure_installed = { "java-debug-adapter" },
      handlers = {},
    },
  },

  {
    "mfussenegger/nvim-dap",
    dependencies = { "mason-org/mason.nvim" },
    config = function()
      local dap = require("dap")
      local mason = vim.fn.stdpath("data") .. "/mason"

      dap.adapters["pwa-node"] = {
        type = "server",
        host = "localhost",
        port = "${port}",
        executable = {
          command = "node",
          args = {
            mason .. "/packages/js-debug-adapter/js-debug/src/dapDebugServer.js",
            "${port}",
          },
        },
      }

      dap.configurations.javascript = {
        {
          type = "pwa-node",
          request = "launch",
          name = "Launch File",
          program = "${file}",
          cwd = "${workspaceFolder}",
        },
      }

      dap.configurations.typescript = dap.configurations.javascript
    end,
  },
}
