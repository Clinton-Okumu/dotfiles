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
            require("mason").setup({
                ui = {
                    border = "rounded",
                },
            })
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
                    "html",
                    "cssls",
                    "tailwindcss",
                    "svelte",
                },
                automatic_enable = true,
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
                    -- No diagnostics at cursor, show notification
                    if pcall(require, "notify") then
                        require("notify")("No diagnostics on current line", "info", {
                            title = "LSP Diagnostics",
                            timeout = 2000,
                        })
                    else
                        vim.notify("No diagnostics on current line", vim.log.levels.INFO)
                    end
                end
            end

            -- Common on_attach function
            local on_attach = function(client, bufnr)
                local opts = { noremap = true, silent = true, buffer = bufnr }

                local function source_action(only)
                    vim.lsp.buf.code_action({
                        apply = true,
                        context = { only = only, diagnostics = {} },
                    })
                end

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
                vim.keymap.set("n", "gL", function()
                    vim.diagnostic.open_float(0, {
                        scope = "buffer",
                        focus = false,
                        border = "rounded",
                    })
                end, opts)
                vim.keymap.set("n", "<F2>", vim.lsp.buf.rename, opts)
                vim.keymap.set({ "n", "x" }, "<F3>", function() vim.lsp.buf.format({ async = true }) end, opts)
                vim.keymap.set("n", "<F4>", vim.lsp.buf.code_action, opts)

                -- VSCode-ish explicit actions (manual, not on save)
                if client.server_capabilities.codeActionProvider then
                    vim.keymap.set("n", "<leader>li", function()
                        source_action({ "source.organizeImports" })
                    end, vim.tbl_extend("force", opts, { desc = "Organize imports" }))

                    vim.keymap.set("n", "<leader>lf", function()
                        source_action({ "source.fixAll" })
                    end, vim.tbl_extend("force", opts, { desc = "Fix all" }))
                end

                -- Organize imports for TypeScript/JavaScript
                -- Note: organize-imports-on-save disabled (VSCode-like workflow)


                -- Svelte format on save
                -- Note: format-on-save disabled (VSCode-like workflow)
            end

            -- Capabilities from cmp-nvim-lsp
            local capabilities = require("cmp_nvim_lsp").default_capabilities()

            -- Lua LS setup
            vim.lsp.config('lua_ls', {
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
                "html",
                "cssls",
                "tailwindcss",
                "svelte",
            }

            for _, server in ipairs(servers) do
                vim.lsp.config(server, {
                    on_attach = on_attach,
                    capabilities = capabilities,
                })
            end
        end,
    },
    "hrsh7th/cmp-nvim-lsp", -- for capabilities
}
