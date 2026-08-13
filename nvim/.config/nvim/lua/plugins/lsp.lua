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
                    "astro",
                },
                automatic_enable = true,
            })
        end,
    },
    {
        "neovim/nvim-lspconfig",
        config = function()
            -- Shared on_attach and capabilities from config module
            local lsp_on_attach = require("config.lsp_on_attach")
            local on_attach = lsp_on_attach.on_attach
            local capabilities = lsp_on_attach.capabilities()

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

            -- Other LSP servers (ts_ls is handled by typescript-tools.nvim)
            local servers = {
                "intelephense",
                "eslint",
                "gopls",
                "pyright",
                "html",
                "cssls",
                "tailwindcss",
                "svelte",
                "astro",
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
