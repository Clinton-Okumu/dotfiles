-- lua/config/lsp.lua

-- LSP + Mason plugins
-- lua/config/lsp.lua

-- LSP + Mason plugins
-- Mason setup is now handled within the lazy.nvim plugin spec
-- Mason LSPConfig setup is now handled within the lazy.nvim plugin spec

-- This file is loaded by lazy.nvim, so we don't need to call lazy.setup here.
-- The plugins are defined here and lazy.nvim will handle their loading and configuration.

-- Plugins for LSP and Mason
return {
    {
        "williamboman/mason.nvim",
        build = ":MasonUpdate",
        config = function()
            require("mason").setup()
        end,
    },
    {
        "williamboman/mason-lspconfig.nvim",
        config = function()
            require("mason-lspconfig").setup({
                ensure_installed = {
                    "lua_ls",
                    "intelephense",
                    "ts_ls",
                    "eslint",
                    "gopls",
                    "pyright",
                    "astro",
                    "html",
                    "cssls",
                    "tailwindcss",
                    "svelte",
                },
                automatic_installation = true,
            })
        end,
    },
    {
        "neovim/nvim-lspconfig",
        config = function()
            -- Enhanced diagnostic display function
            local function show_diagnostics()
                local bufnr = vim.api.nvim_get_current_buf()
                local line = vim.api.nvim_win_get_cursor(0)[1] - 1
                local col = vim.api.nvim_win_get_cursor(0)[2]

                -- Get diagnostics at cursor position
                local diagnostics = vim.diagnostic.get(bufnr, { lnum = line })

                if #diagnostics > 0 then
                    -- Show diagnostics at cursor
                    vim.diagnostic.open_float(bufnr, {
                        scope = "cursor",
                        focus = false,
                        border = "rounded",
                    })
                else
                    -- No diagnostics at cursor, check entire buffer
                    local all_diagnostics = vim.diagnostic.get(bufnr)
                    if #all_diagnostics > 0 then
                        -- Show all buffer diagnostics
                        vim.diagnostic.open_float(bufnr, {
                            scope = "buffer",
                            focus = false,
                            border = "rounded",
                        })
                    else
                        -- No diagnostics at all, show notification
                        if pcall(require, "notify") then
                            require("notify")("No diagnostics found", "info", {
                                title = "LSP Diagnostics",
                                timeout = 2000,
                            })
                        else
                            vim.notify("No diagnostics found", vim.log.levels.INFO)
                        end
                    end
                end
            end

            -- Common on_attach function
            local on_attach = function(client, bufnr)
                local opts = { noremap = true, silent = true, buffer = bufnr }

                -- Safe declaration function that checks server capabilities
                local function safe_declaration()
                    if client.server_capabilities.declarationProvider then
                        vim.lsp.buf.declaration()
                    else
                        vim.lsp.buf.definition()
                    end
                end

                vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
                vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
                vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
                vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)

                -- Additional LSP keybinds
                vim.keymap.set("n", "gD", safe_declaration, opts)
                vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
                vim.keymap.set("n", "go", vim.lsp.buf.type_definition, opts)
                vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
                vim.keymap.set("n", "gs", vim.lsp.buf.signature_help, opts)
                vim.keymap.set("n", "gl", show_diagnostics, opts)
                vim.keymap.set("n", "<F2>", vim.lsp.buf.rename, opts)
                vim.keymap.set({ "n", "x" }, "<F3>", function() vim.lsp.buf.format({ async = true }) end, opts)
                vim.keymap.set("n", "<F4>", vim.lsp.buf.code_action, opts)

                -- Organize imports for TypeScript/JavaScript
                if client.name == "ts_ls" then
                    vim.api.nvim_create_autocmd("BufWritePre", {
                        buffer = bufnr,
                        callback = function()
                            local params = {
                                command = "_typescript.organizeImports",
                                arguments = { vim.api.nvim_buf_get_name(0) },
                            }
                            vim.lsp.buf.execute_command(params)
                        end,
                    })
                end

                -- ESLint fix all
                if client.name == "eslint" then
                    vim.api.nvim_create_autocmd("BufWritePre", {
                        buffer = bufnr,
                        command = "EslintFixAll",
                    })
                end
                -- Svelte format on save
                if client.name == "svelte" then
                    vim.api.nvim_create_autocmd("BufWritePre", {
                        buffer = bufnr,
                        callback = function()
                            vim.lsp.buf.format({ bufnr = bufnr })
                        end,
                    })
                end
            end

            -- Capabilities from cmp-nvim-lsp
            local capabilities = require("cmp_nvim_lsp").default_capabilities()

            -- Lua LS setup
            require("lspconfig").lua_ls.setup({
                on_attach = on_attach,
                capabilities = capabilities,
                settings = {
                    Lua = {
                        diagnostics = { globals = { "vim" } },
                        workspace = { checkThirdParty = false },
                    },
                },
            })

            -- Other LSP servers
            local servers = {
                "intelephense",
                "ts_ls",
                "eslint",
                "gopls",
                "pyright",
                "astro",
                "html",
                "cssls",
                "tailwindcss",
                "svelte",
            }

            for _, server in ipairs(servers) do
                require("lspconfig")[server].setup({
                    on_attach = on_attach,
                    capabilities = capabilities,
                })
            end
        end,
    },
    "hrsh7th/cmp-nvim-lsp", -- for capabilities
    {
        "stevearc/conform.nvim",
        config = function()
            require("conform").setup({
                formatters_by_ft = {
                    lua = { "stylua" },
                    javascript = { "prettierd", "prettier" },
                    typescript = { "prettierd", "prettier" },
                    html = { "prettier" },
                    css = { "prettier" },
                    go = { "gofumpt", "goimports" },
                    python = { "black" },
                    php = { "php_cs_fixer" },
                    astro = { "prettier" },
                    svelte = { "prettier" },
                },
                format_on_save = function(_)
                    return { timeout_ms = 5000, lsp_fallback = true }
                end,
            })
        end,
    },
}
