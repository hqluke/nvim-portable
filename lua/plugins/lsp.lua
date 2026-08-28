return {
  "neovim/nvim-lspconfig",
  dependencies = { "saghen/blink.cmp", "SmiteshP/nvim-navic" },
  config = function()
    local capabilities = require("blink.cmp").get_lsp_capabilities()
    local lspconfig = require("lspconfig")
    local ok, navic = pcall(require, "nvim-navic")
    if ok then
      navic.setup({
        icons = { enabled = false },
        separator = " 𖤓  ",
        depth_limit = 3,
        depth_limit_indicator = "…",
        safe_output = true,
        highlight = true,
      })
    end

    local on_attach = function(client, bufnr)
      require("config.lsp_keymaps")(bufnr)
      if ok and client.server_capabilities.documentSymbolProvider then
        navic.attach(client, bufnr)
      end
    end

    -- Example: Lua LS
    lspconfig.lua_ls.setup({
      capabilities = capabilities,
      on_attach = on_attach,
      settings = {
        Lua = {
          diagnostics = { globals = { "vim" } },
          workspace = { checkThirdParty = false },
        },
      },
    })

    -- HTML LSP (this will now work for .ejs files too)
    lspconfig.html.setup({
      capabilities = capabilities,
      on_attach = function(client, bufnr)
        client.server_capabilities.documentFormattingProvider = false
        on_attach(client, bufnr)
      end,
      filetypes = { "html", "ejs" },
    })

    -- Python LSP (pyright)
    lspconfig.pyright.setup({
      capabilities = capabilities,
      on_attach = function(client, bufnr)
        on_attach(client, bufnr)

        -- Python-specific keymaps
        local map = function(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
        end

        -- Run current Python file (simple output)
        map("n", "<leader>rp", function()
          vim.cmd("write") -- Save first
          local file = vim.fn.expand("%:p")
          local output = vim.fn.system("python3 " .. vim.fn.shellescape(file))

          -- Display output in a floating window
          local buf = vim.api.nvim_create_buf(false, true)
          vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(output, "\n"))

          local width = math.min(vim.o.columns - 4, 100)
          local height = math.min(vim.o.lines - 4, 30)
          local opts = {
            relative = "editor",
            width = width,
            height = height,
            col = (vim.o.columns - width) / 2,
            row = (vim.o.lines - height) / 2,
            style = "minimal",
            border = "rounded",
            title = " Python Output ",
            title_pos = "center",
          }

          vim.api.nvim_open_win(buf, true, opts)
          vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
          vim.keymap.set("n", "<Esc>", "<cmd>close<cr>", { buffer = buf, silent = true })
        end, "Run Python File")

        -- Run Python file in a persistent terminal split
        map("n", "<leader>rt", function()
          vim.cmd("write") -- Save first
          local file = vim.fn.expand("%:p")

          -- Try to find existing Python terminal
          local term_win = nil
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            local buf = vim.api.nvim_win_get_buf(win)
            local buf_name = vim.api.nvim_buf_get_name(buf)
            if buf_name:match("term://.*python3") then
              term_win = win
              break
            end
          end

          if term_win and vim.api.nvim_win_is_valid(term_win) then
            vim.api.nvim_win_close(term_win, true)
          end

          vim.cmd("split")
          vim.cmd("terminal python3 " .. vim.fn.shellescape(file) .. "; read -p 'Press Enter to close...'")
          vim.cmd("startinsert")
        end, "Run Python in Terminal")
      end,
      handlers = {
        ["$/progress"] = function() end, -- suppress progress notifications
      },
      settings = {
        python = {
          analysis = {
            autoSearchPaths = true,
            diagnosticMode = "openFilesOnly",
            useLibraryCodeForTypes = true,
            typeCheckingMode = "basic",
          },
        },
      },
    })

    -- TypeScript (ts_ls — typescript-language-server)
    lspconfig.ts_ls.setup({
      capabilities = capabilities,
      on_attach = on_attach,
      handlers = {
        ["textDocument/publishDiagnostics"] = function(err, result, ctx)
          if result and result.diagnostics then
            for _, diag in ipairs(result.diagnostics) do
              if diag.code == 6133 then
                diag.severity = vim.diagnostic.severity.HINT
              end
            end
          end
          vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx)
        end,
      },
      settings = {
        typescript = {
          preferences = {
            includeInlayParameterNameHints = "all",
            includeInlayParameterNameHintsWhenArgumentMatchesName = false,
            includeInlayFunctionParameterTypeHints = true,
            includeInlayVariableTypeHints = true,
            includeInlayPropertyDeclarationTypeHints = true,
            includeInlayFunctionLikeReturnTypeHints = true,
            includeInlayEnumMemberValueHints = true,
          },
        },
      },
    })

    -- ESLint LSP (lint + fix)
    lspconfig.eslint.setup({
      capabilities = capabilities,
      on_attach = function(client, bufnr)
        on_attach(client, bufnr)

        -- Auto-fix on save
        vim.api.nvim_create_autocmd("BufWritePre", {
          buffer = bufnr,
          command = "EslintFixAll",
        })
      end,
    })

    -- Emmet for HTML, CSS, JSX, TSX, and EJS
    lspconfig.emmet_language_server.setup({
      capabilities = capabilities,
      on_attach = on_attach,
      filetypes = { "html", "css", "javascriptreact", "typescriptreact", "ejs", "eruby", "htmldjango" },
      init_options = {
        showExpandedAbbreviation = "always",
        showAbbreviationSuggestions = true,
      },
    })

    lspconfig.cssls.setup({
      capabilities = capabilities,
      on_attach = on_attach,
    })

    lspconfig.clangd.setup({
      capabilities = vim.tbl_deep_extend("force", capabilities, {
        offsetEncoding = { "utf-16" },
      }),
      on_attach = function(client, bufnr)
        on_attach(client, bufnr)

        local map = function(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
        end

        map("n", "<leader>rt", function()
          vim.cmd("write")
          local file = vim.fn.expand("%:p")
          local out = "/tmp/cppout"
          vim.cmd("split")
          vim.cmd(
            string.format("terminal g++ -std=c++23 -Wall -Wextra -o %s %s && %s", out, vim.fn.shellescape(file), out)
          )
          vim.cmd("startinsert")
        end, "Run C++ File")
      end,
      cmd = {
        "clangd",
        "--background-index",
        "--clang-tidy",
        "--header-insertion=iwyu",
        "--completion-style=detailed",
        "--function-arg-placeholders=1",
      },
      filetypes = { "c", "cpp", "objc", "objcpp" },
    })

    lspconfig.lemminx.setup({
      capabilities = capabilities,
      on_attach = function(client, bufnr)
        on_attach(client, bufnr)
        vim.api.nvim_create_autocmd("BufWritePre", {
          buffer = bufnr,
          callback = function()
            vim.lsp.buf.format({ bufnr = bufnr, id = client.id })
          end,
        })
      end,
      filetypes = { "xml", "axaml" },
    })
    vim.lsp.config("roslyn", {
      capabilities = capabilities,
      settings = {
        ["csharp|inlay_hints"] = {
          csharp_enable_inlay_hints_for_implicit_object_creation = true,
          csharp_enable_inlay_hints_for_implicit_variable_types = true,
          csharp_enable_inlay_hints_for_lambda_parameter_types = true,
          csharp_enable_inlay_hints_for_types = true,
          dotnet_enable_inlay_hints_for_indexer_parameters = true,
          dotnet_enable_inlay_hints_for_literal_parameters = true,
          dotnet_enable_inlay_hints_for_object_creation_parameters = true,
          dotnet_enable_inlay_hints_for_other_parameters = true,
          dotnet_enable_inlay_hints_for_parameters = true,
          dotnet_suppress_inlay_hints_for_parameters_that_differ_only_by_suffix = true,
          dotnet_suppress_inlay_hints_for_parameters_that_match_argument_name = true,
          dotnet_suppress_inlay_hints_for_parameters_that_match_method_intent = true,
        },
      },
    })

    lspconfig.prismals.setup({
      capabilities = capabilities,
      on_attach = function(client, bufnr)
        on_attach(client, bufnr)
        -- conform/LazyVim's format-on-save only looks at formatters_by_ft and
        -- never counts an LSP-only fallback as "active", so it silently skips
        -- prisma files. Format directly via the LSP instead.
        vim.api.nvim_create_autocmd("BufWritePre", {
          buffer = bufnr,
          callback = function()
            vim.lsp.buf.format({ bufnr = bufnr, id = client.id })
          end,
        })
      end,
    })
  end,
  -- new files above this line
}
