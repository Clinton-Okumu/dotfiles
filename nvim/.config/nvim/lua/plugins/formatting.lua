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
				astro = { "prettierd", "prettier" },
				php = { "php_cs_fixer" },
				python = function(bufnr)
					if conform.get_formatter_info("ruff_format", bufnr).available then
						return { "ruff_format" }
					else
						return { "isort", "black" }
					end
				end,
				sql = { "sqlfluff" },
				["*"] = { "codespell" },
				["_"] = { "trim_whitespace" },
			},
			-- Format on save for all supported languages
			format_on_save = {
				timeout_ms = 2000,
				lsp_fallback = true,
			},
			formatters = {
				black = { prepend_args = { "--fast" } },
				php_cs_fixer = {
					command = "php-cs-fixer",
					args = { "fix", "--quiet", "$FILENAME" },
					stdin = false,
					env = {
						PHP_CS_FIXER_IGNORE_ENV = "1",
					},
				},
			},
		})

		vim.keymap.set({ "n", "v" }, "<leader>cf", function()
			conform.format({ lsp_fallback = true, timeout_ms = 2000 })
		end, { desc = "Format (Conform)" })

		-- VSCode-like on-type formatting for JS/TS: triggers small formatting changes
		-- on characters like `;` and `}` using textDocument/onTypeFormatting.
		vim.api.nvim_create_autocmd("LspAttach", {
			callback = function(args)
				local client = vim.lsp.get_client_by_id(args.data.client_id)
				if not client then
					return
				end

				local ft = vim.bo[args.buf].filetype
				local is_js_ts = ft == "javascript"
					or ft == "javascriptreact"
					or ft == "typescript"
					or ft == "typescriptreact"
					or ft == "jsx"
					or ft == "tsx"
					or ft == "astro"
				if not is_js_ts then
					return
				end

				local provider = client.server_capabilities.documentOnTypeFormattingProvider
				if not provider then
					return
				end

				if vim.b[args.buf].on_type_format_setup then
					return
				end
				vim.b[args.buf].on_type_format_setup = true

				local triggers = { [provider.firstTriggerCharacter] = true }
				for _, ch in ipairs(provider.moreTriggerCharacter or {}) do
					triggers[ch] = true
				end

				vim.api.nvim_create_autocmd("InsertCharPre", {
					buffer = args.buf,
					callback = function()
						local ch = vim.v.char
						if not triggers[ch] then
							return
						end

						if vim.b[args.buf].on_type_formatting then
							return
						end
						vim.b[args.buf].on_type_formatting = true

						vim.schedule(function()
							local ok, params = pcall(vim.lsp.util.make_position_params, 0, client.offset_encoding)
							if not ok then
								vim.b[args.buf].on_type_formatting = false
								return
							end

							params.ch = ch
							params.options = vim.lsp.util.make_formatting_params().options

							vim.lsp.buf_request(args.buf, "textDocument/onTypeFormatting", params, function(_, res)
								if res then
									vim.lsp.util.apply_text_edits(res, args.buf, client.offset_encoding)
								end
								vim.b[args.buf].on_type_formatting = false
							end)
						end)
					end,
				})
			end,
		})
	end,
}
