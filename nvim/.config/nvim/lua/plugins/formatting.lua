return {
	"stevearc/conform.nvim",
	config = function()
		local conform = require("conform")

		conform.setup({
			formatters_by_ft = {
				html = { "prettierd", "prettier" },
				css = { "prettierd", "prettier" },
				scss = { "prettierd", "prettier" },
				lua = { "stylua" },
				go = { "goimports", "gofumpt" },
				javascript = { "prettierd", "prettier" },
				javascriptreact = { "prettierd", "prettier" },
				typescript = { "prettierd", "prettier" },
				typescriptreact = { "prettierd", "prettier" },
				php = { "php_cs_fixer" },
				python = function(bufnr)
					if conform.get_formatter_info("ruff_format", bufnr).available then
						return { "ruff_format" }
					else
						return { "isort", "black" }
					end
				end,
				sql = { "sqlfluff" }, -- Added for SQL formatting
				["*"] = { "codespell" },
				["_"] = { "trim_whitespace" },
			},
			format_on_save = {
				lsp_fallback = true,
				timeout_ms = 500,
			},
			formatters = {
				black = { prepend_args = { "--fast" } },
				php_cs_fixer = {
					command = "php-cs-fixer",
					args = { "fix", "--quiet", "$FILENAME" },
					stdin = false,
				},
			},
		})

		-- Organize imports on save
		vim.api.nvim_create_autocmd("BufWritePre", {
			group = vim.api.nvim_create_augroup("LspOrganizeImports", { clear = true }),
			pattern = { "*.py", "*.js", "*.ts", "*.jsx", "*.tsx", "*.go", "*.php" },
			callback = function(args)
				local clients = vim.lsp.get_clients({ bufnr = args.buf })
				local client = clients[1]
				local params = vim.lsp.util.make_range_params(nil, client and client.offset_encoding or "utf-8")
				params.context = { only = { "source.organizeImports" } }
				local result = vim.lsp.buf_request_sync(args.buf, "textDocument/codeAction", params, 500)
				for _, res in pairs(result or {}) do
					for _, action in pairs(res.result or {}) do
						if action.edit then
							vim.lsp.util.apply_workspace_edit(action.edit, "utf-8")
						elseif action.command then
							vim.lsp.buf.execute_command(action.command)
						end
					end
				end
			end,
		})

		-- Enable LSP on-type formatting for supported servers
		vim.api.nvim_create_autocmd("LspAttach", {
			callback = function(args)
				local client = vim.lsp.get_client_by_id(args.data.client_id)
				if client and client.server_capabilities.documentOnTypeFormattingProvider then
					-- Trigger format after certain keys (e.g., ;, }, >)
					vim.keymap.set("i", ";", function()
						vim.api.nvim_feedkeys(";", "n", false)
						vim.lsp.buf.format({ bufnr = args.buf, async = true })
					end, { buffer = args.buf })

					vim.keymap.set("i", "}", function()
						vim.api.nvim_feedkeys("}", "n", false)
						vim.lsp.buf.format({ bufnr = args.buf, async = true })
					end, { buffer = args.buf })

					-- Additional triggers for Python
					if vim.bo[args.buf].filetype == "python" then
						vim.keymap.set("i", ":", function()
							vim.api.nvim_feedkeys(":", "n", false)
							vim.lsp.buf.format({ bufnr = args.buf, async = true })
						end, { buffer = args.buf })

						vim.keymap.set("i", ",", function()
							vim.api.nvim_feedkeys(",", "n", false)
							vim.lsp.buf.format({ bufnr = args.buf, async = true })
						end, { buffer = args.buf })
					end
				end
			end,
		})
	end,
}
