return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	keys = {
		{
			"<leader>cf",
			function()
				require("conform").format({ lsp_format = "fallback", timeout_ms = 2000 })
			end,
			mode = { "n", "v" },
			desc = "Format (Conform)",
		},
	},
	config = function()
		local conform = require("conform")
		local util = require("conform.util")

		conform.setup({
			formatters_by_ft = {
				html = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				css = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				scss = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				javascript = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				javascriptreact = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				typescript = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				typescriptreact = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				vue = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				svelte = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				astro = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				json = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				jsonc = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				yaml = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				markdown = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
				lua = { "stylua" },
				go = { "goimports", "gofumpt" },
				php = { "pint", "php_cs_fixer", stop_after_first = true },
				blade = { "blade-formatter", stop_after_first = true },
				python = function(bufnr)
					if conform.get_formatter_info("ruff_format", bufnr).available then
						return { "ruff_organize_imports", "ruff_format" }
					else
						return { "isort", "black" }
					end
				end,
				rust = { "rustfmt", lsp_format = "fallback" },
				toml = { "taplo" },
				sh = { "shfmt" },
				bash = { "shfmt" },
				zsh = { "shfmt" },
				sql = { "sqlfluff" },
				["_"] = { "trim_whitespace" },
			},
			-- Format on save for all supported languages
			format_on_save = {
				timeout_ms = 2000,
				lsp_format = "fallback",
			},
			formatters = {
				oxfmt = {
					command = function(self, bufnr)
						local local_oxfmt = util.from_node_modules("oxfmt")(self, bufnr)
						if vim.fn.executable(local_oxfmt) == 1 then
							return local_oxfmt
						end
						if vim.fn.executable("oxfmt") == 1 then
							return "oxfmt"
						end
						if vim.fn.executable("vp") == 1 then
							return "vp"
						end
						return "oxfmt"
					end,
					args = function(self, ctx)
						local cmd = self.command
						if type(cmd) == "function" then
							cmd = cmd(self, ctx.bufnr)
						end
						if cmd == "vp" or (type(cmd) == "string" and cmd:match("vp$")) then
							return { "fmt", "--stdin-filepath", "$FILENAME" }
						end
						return { "--stdin-filepath", "$FILENAME" }
					end,
					stdin = true,
					cwd = util.root_file({
						".oxfmtrc.json",
						".oxfmtrc.jsonc",
						"oxfmt.config.ts",
						"vite.config.ts",
						"vite.config.js",
						"vite.config.mjs",
						"vite.config.mts",
						"vp.config.ts",
						"vp.config.js",
						"package.json",
					}),
					condition = function(self, ctx)
						-- Check for explicit oxfmt / vite configs
						local root = vim.fs.find({
							".oxfmtrc.json",
							".oxfmtrc.jsonc",
							"oxfmt.config.ts",
							"vite.config.ts",
							"vite.config.js",
							"vite.config.mjs",
							"vite.config.mts",
							"vp.config.ts",
							"vp.config.js",
						}, { path = ctx.filename, upward = true })[1]
						if root then
							return true
						end
						-- Check if package.json specifies vite-plus or oxfmt
						local pkg = vim.fs.find({ "package.json" }, { path = ctx.filename, upward = true })[1]
						if pkg then
							local f = io.open(pkg, "r")
							if f then
								local content = f:read("*a")
								f:close()
								if content:find("vite%-plus") or content:find("oxfmt") then
									return true
								end
							end
						end
						return false
					end,
				},
				black = { prepend_args = { "--fast" } },
				php_cs_fixer = {
					env = {
						PHP_CS_FIXER_IGNORE_ENV = "1",
					},
				},
				sqlfluff = {
					command = "sqlfluff",
					args = { "fix", "--dialect", "ansi", "-" },
					stdin = true,
					require_cwd = false,
				},
				shfmt = {
					prepend_args = { "-i", "2", "-ci" },
				},
			},
		})

		vim.keymap.set({ "n", "v" }, "<leader>cf", function()
			conform.format({ lsp_format = "fallback", timeout_ms = 2000 })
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

				if not client:supports_method("textDocument/onTypeFormatting") then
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
							if not vim.api.nvim_buf_is_valid(args.buf) then
								return
							end
							local ok, params = pcall(vim.lsp.util.make_position_params, 0, client.offset_encoding)
							if not ok then
								vim.b[args.buf].on_type_formatting = false
								return
							end

							params.ch = ch
							params.options = vim.lsp.util.make_formatting_params().options

							client:request("textDocument/onTypeFormatting", params, function(_, res)
								if res and vim.api.nvim_buf_is_valid(args.buf) then
									vim.lsp.util.apply_text_edits(res, args.buf, client.offset_encoding)
								end
								if vim.api.nvim_buf_is_valid(args.buf) then
									vim.b[args.buf].on_type_formatting = false
								end
							end, args.buf)
						end)
					end,
				})
			end,
		})
	end,
}
