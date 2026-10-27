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
                    "eslint",
                    "oxlint",
                    "gopls",
                    "pyright",
                    "ruff",
                    "rust_analyzer",
                    "bashls",
                    "jsonls",
                    "yamlls",
                    "taplo",
                    "html",
                    "cssls",
                    "tailwindcss",
                    "svelte",
                    "astro",
                },
                automatic_enable = {
                    exclude = { "ts_ls" },
                },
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
            vim.lsp.config("lua_ls", {
                on_attach = on_attach,
                capabilities = capabilities,
                settings = {
                    Lua = {
                        diagnostics = { globals = { "vim" } },
                        workspace = { checkThirdParty = false },
                    },
                },
            })

            -- Go setup with staticcheck, gofumpt, and rich analyses
            vim.lsp.config("gopls", {
                on_attach = on_attach,
                capabilities = capabilities,
                settings = {
                    gopls = {
                        analyses = {
                            unusedparams = true,
                            shadow = true,
                            nilness = true,
                            unusedwrite = true,
                            useany = true,
                        },
                        staticcheck = true,
                        gofumpt = true,
                        hints = {
                            assignVariableTypes = true,
                            compositeLiteralFields = true,
                            compositeLiteralTypes = true,
                            constantValues = true,
                            functionTypeParameters = true,
                            parameterNames = true,
                            rangeVariableTypes = true,
                        },
                    },
                },
            })

            -- Python: Pyright for typing + Ruff for ultra-fast linting & actions
            vim.lsp.config("pyright", {
                on_attach = on_attach,
                capabilities = capabilities,
                settings = {
                    python = {
                        analysis = {
                            autoSearchPaths = true,
                            useLibraryCodeForTypes = true,
                            diagnosticMode = "workspace",
                        },
                    },
                },
            })

            vim.lsp.config("ruff", {
                on_attach = function(client, bufnr)
                    -- Disable hover in favor of Pyright
                    client.server_capabilities.hoverProvider = false
                    on_attach(client, bufnr)
                end,
                capabilities = capabilities,
            })

            -- PHP: Intelephense with PHP 8.4 runtime stubs
            vim.lsp.config("intelephense", {
                on_attach = on_attach,
                capabilities = capabilities,
                settings = {
                    intelephense = {
                        files = {
                            maxSize = 5000000,
                        },
                        environment = {
                            phpVersion = "8.4",
                        },
                        stubs = {
                            "apache", "bcmath", "bz2", "calendar", "Core", "curl", "date",
                            "dba", "dom", "enchant", "fileinfo", "filter", "ftp", "gd",
                            "gettext", "hash", "iconv", "imap", "intl", "json", "ldap",
                            "libxml", "mbstring", "mcrypt", "mysql", "mysqli", "password",
                            "pcntl", "pcre", "PDO", "pdo_mysql", "Phar", "readline", "regex",
                            "session", "SimpleXML", "soap", "sockets", "sodium", "standard",
                            "superglobals", "tokenizer", "xml", "xdebug", "xmlreader",
                            "xmlwriter", "yaml", "zip", "zlib", "wordpress",
                        },
                    },
                },
            })

            -- Tailwind CSS with web template extensions
            vim.lsp.config("tailwindcss", {
                on_attach = on_attach,
                capabilities = capabilities,
                filetypes = {
                    "html", "css", "scss", "javascript", "javascriptreact",
                    "typescript", "typescriptreact", "astro", "svelte", "vue",
                    "php", "blade",
                },
            })

            -- Rust Analyzer
            vim.lsp.config("rust_analyzer", {
                on_attach = on_attach,
                capabilities = capabilities,
                settings = {
                    ["rust-analyzer"] = {
                        cargo = {
                            allFeatures = true,
                        },
                        checkOnSave = {
                            command = "clippy",
                        },
                    },
                },
            })

            -- Other LSP servers (ts_ls handled by typescript-tools.nvim)
            local servers = {
                "eslint",
                "oxlint",
                "bashls",
                "jsonls",
                "yamlls",
                "taplo",
                "html",
                "cssls",
                "svelte",
                "astro",
            }

            for _, server in ipairs(servers) do
                vim.lsp.config(server, {
                    on_attach = on_attach,
                    capabilities = capabilities,
                })
            end

            -- Enable configured LSP servers (ts_ls is handled exclusively by typescript-tools.nvim)
            vim.lsp.enable({
                "lua_ls",
                "gopls",
                "pyright",
                "ruff",
                "rust_analyzer",
                "intelephense",
                "tailwindcss",
                "eslint",
                "oxlint",
                "bashls",
                "jsonls",
                "yamlls",
                "taplo",
                "html",
                "cssls",
                "svelte",
                "astro",
            })
        end,
    },
    "hrsh7th/cmp-nvim-lsp", -- for capabilities
}
