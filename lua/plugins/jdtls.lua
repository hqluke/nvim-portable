return {
  "mfussenegger/nvim-jdtls",
  ft = { "java" },
  dependencies = {
    "mfussenegger/nvim-dap",
  },
  config = function()
    local jdtls = require("jdtls")
    local dap = require("dap")
    local env = require("config.env")
    local javafx_lib = env.javafx_lib()
    local java_home = env.java_home()
    local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")
    local workspace_dir = vim.fn.stdpath("data") .. "/jdtls-workspaces/" .. project_name
    local root_markers = { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" }
    local root_dir = require("jdtls.setup").find_root(root_markers)
    if root_dir == nil then
      return
    end
    local mason_dir = vim.fn.stdpath("data") .. "/mason/packages/jdtls"

    -- Path to java-debug-adapter (installed by mason-nvim-dap)
    local bundles = {
      vim.fn.glob(
        vim.fn.stdpath("data")
          .. "/mason/packages/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar",
        true
      ),
    }

    -- Capabilities from blink.cmp
    local capabilities = require("blink.cmp").get_lsp_capabilities()

    -- Keymaps specific to jdtls
    local on_attach = function(_, bufnr)
      -- Setup standard LSP keymaps (see lua/config/lsp_keymaps.lua)
      require("config.lsp_keymaps")(bufnr)

      -- jdtls and DAP specific keymaps
      local map = function(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
      end

      -- jdtls specific
      map("n", "<leader>oi", jdtls.organize_imports, "Organize Imports")
      map("n", "<leader>ev", jdtls.extract_variable, "Extract Variable")
      map("n", "<leader>em", jdtls.extract_method, "Extract Method")
      map("v", "<leader>em", function()
        jdtls.extract_method(true)
      end, "Extract Method (visual)")

      -- DAP keymaps
      map("n", "<F5>", dap.continue, "Debug: Continue")
      map("n", "<F10>", dap.step_over, "Debug: Step Over")
      map("n", "<F11>", dap.step_into, "Debug: Step Into")
      map("n", "<F12>", dap.step_out, "Debug: Step Out")
      map("n", "<leader>db", dap.toggle_breakpoint, "Debug: Toggle Breakpoint")
      map("n", "<leader>dc", dap.clear_breakpoints, "Debug: Clear All Breakpoints")
      map("n", "<leader>B", function()
        dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
      end, "Debug: Conditional Breakpoint")

      -- jdtls test/debug keymaps
      map("n", "<leader>tc", jdtls.test_class, "Test Class")
      map("n", "<leader>tm", jdtls.test_nearest_method, "Test Method")
    end

    local config = {
      cmd = {
        "java", -- Use system java (Java 25)
        "-Declipse.application=org.eclipse.jdt.ls.core.id1",
        "-Dosgi.bundles.defaultStartLevel=4",
        "-Declipse.product=org.eclipse.jdt.ls.core.product",
        "-Dlog.protocol=true",
        "-Dlog.level=ALL",
        "-Xms1g",
        "--add-modules=ALL-SYSTEM",
        "--add-opens",
        "java.base/java.util=ALL-UNNAMED",
        "--add-opens",
        "java.base/java.lang=ALL-UNNAMED",
        "-jar",
        vim.fn.glob(mason_dir .. "/plugins/org.eclipse.equinox.launcher_*.jar"),
        "-configuration",
        mason_dir .. "/config_linux",
        "-data",
        workspace_dir,
      },
      root_dir = root_dir,
      capabilities = capabilities,
      on_attach = on_attach,
      settings = {
        java = {
          eclipse = { downloadSources = true },
          maven = { downloadSources = true },
          configuration = {
            updateBuildConfiguration = "interactive",
            -- Resolved from the newest installed JDK rather than pinned, so this
            -- doesn't break when the distro ships a different major version.
            runtimes = java_home and {
              {
                name = "JavaSE-" .. (java_home:match("java%-(%d+)") or "25"),
                path = java_home,
                default = true,
              },
            } or nil,
          },
          project = {
            sourcePaths = { "src" },
            outputPath = "bin",
            referencedLibraries = {
              javafx_lib .. "/*.jar",
            },
          },
        },
      },
      -- Enable DAP support
      init_options = {
        bundles = bundles,
      },
    }

    jdtls.start_or_attach(config)

    -- Setup jdtls dap after server starts
    jdtls.setup_dap({ hotcodereplace = "auto" })

    -- JavaFX launch config. $JAVAFX_LIB overrides the SDK location.
    dap.configurations.java = {
      {
        type = "java",
        request = "launch",
        name = "Debug JavaFX App",
        mainClass = "Main",
        vmArgs = table.concat({
          "--enable-native-access=javafx.graphics",
          "-Djava.library.path=" .. javafx_lib,
          "--module-path " .. javafx_lib,
          "--add-modules javafx.controls,javafx.fxml,javafx.graphics,javafx.base",
        }, " "),
        console = "internalConsole",
        internalConsoleOptions = "neverOpen",
      },
      {
        type = "java",
        request = "launch",
        name = "Debug (Launch) - Current File",
        mainClass = "${file}",
        console = "internalConsole",
      },
    }
  end,
}
