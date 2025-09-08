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
			-- Common on_attach function
			local on_attach = function(client, bufnr)
				local opts = { noremap = true, silent = true, buffer = bufnr }

				vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
				vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
				vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
				vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)

				-- Additional LSP keybinds
				vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
				vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
				vim.keymap.set("n", "go", vim.lsp.buf.type_definition, opts)
				vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
				vim.keymap.set("n", "gs", vim.lsp.buf.signature_help, opts)
				vim.keymap.set("n", "gl", vim.diagnostic.open_float, opts)
				vim.keymap.set("n", "<F2>", vim.lsp.buf.rename, opts)
				vim.keymap.set({"n", "x"}, "<F3>", function() vim.lsp.buf.format({ async = true }) end, opts)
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
