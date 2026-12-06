-- Rust development support:
-- - rustaceanvim: supercharged rust-analyzer integration (replaces vanilla lspconfig rust_analyzer)
-- - crates.nvim: Cargo.toml dependency versions, completion, upgrades, and docs

return {
	{
		"mrcjkb/rustaceanvim",
		version = "^9",
		lazy = false, -- rustaceanvim handles its own lazy-loading via ftplugin
		init = function()
			vim.g.rustaceanvim = function()
				local lsp_on_attach = require("config.lsp_on_attach")
				local ra_capabilities = require("rustaceanvim.config.server").create_client_capabilities()
				local capabilities = vim.tbl_deep_extend("force", ra_capabilities, lsp_on_attach.capabilities())

				return {
					tools = {
						enable_clippy = true,
						float_win_config = {
							border = "rounded",
						},
						code_actions = {
							ui_select_fallback = true,
						},
					},
					server = {
						capabilities = capabilities,
						on_attach = function(client, bufnr)
							lsp_on_attach.on_attach(client, bufnr)

							local map = function(mode, lhs, rhs, desc)
								vim.keymap.set(mode, lhs, rhs, {
									noremap = true,
									silent = true,
									buffer = bufnr,
									desc = desc,
								})
							end

							-- Override standard hover & code actions with rustaceanvim's enhanced versions
							map("n", "K", "<cmd>RustLsp hover actions<CR>", "Rust hover actions")
							map("n", "<leader>ca", "<cmd>RustLsp codeAction<CR>", "Rust code actions")

							-- Rust-specific LSP commands
							map("n", "<leader>Rr", "<cmd>RustLsp runnables<CR>", "Rust runnables")
							map("n", "<leader>Rt", "<cmd>RustLsp testables<CR>", "Rust testables")
							map("n", "<leader>Rm", "<cmd>RustLsp expandMacro<CR>", "Rust expand macro")
							map("n", "<leader>Rc", "<cmd>RustLsp openCargo<CR>", "Rust open Cargo.toml")
							map("n", "<leader>Re", "<cmd>RustLsp explainError<CR>", "Rust explain error")
							map("n", "<leader>Rd", "<cmd>RustLsp renderDiagnostic<CR>", "Rust render diagnostic")
							map("n", "<leader>Rp", "<cmd>RustLsp parentModule<CR>", "Rust parent module")
							map("n", "<leader>Rj", "<cmd>RustLsp joinLines<CR>", "Rust join lines")
						end,
						default_settings = {
							["rust-analyzer"] = {
								cargo = {
									allFeatures = true,
									loadOutDirsFromCheck = true,
									buildScripts = {
										enable = true,
									},
								},
								procMacro = {
									enable = true,
								},
								diagnostics = {
									enable = true,
								},
								files = {
									excludeDirs = {
										".direnv",
										".git",
										".github",
										".gitlab",
										"bin",
										"node_modules",
										"target",
										"venv",
										".venv",
									},
								},
							},
						},
					},
				}
			end
		end,
	},
	{
		"saecki/crates.nvim",
		event = { "BufRead Cargo.toml" },
		opts = function()
			local lsp_on_attach = require("config.lsp_on_attach")
			return {
				popup = {
					border = "rounded",
				},
				lsp = {
					enabled = true,
					actions = true,
					completion = true,
					hover = true,
					on_attach = function(client, bufnr)
						lsp_on_attach.on_attach(client, bufnr)

						local crates = require("crates")
						local map = function(mode, lhs, rhs, desc)
							vim.keymap.set(mode, lhs, rhs, {
								noremap = true,
								silent = true,
								buffer = bufnr,
								desc = desc,
							})
						end

						map("n", "<leader>Rt", crates.toggle, "Crates toggle")
						map("n", "<leader>Rr", crates.reload, "Crates reload")
						map("n", "<leader>Rv", crates.show_versions_popup, "Crates versions")
						map("n", "<leader>Rf", crates.show_features_popup, "Crates features")
						map("n", "<leader>Rd", crates.show_dependencies_popup, "Crates dependencies")
						map("n", "<leader>Ru", crates.update_crate, "Crates update")
						map("v", "<leader>Ru", crates.update_crates, "Crates update selected")
						map("n", "<leader>Ra", crates.update_all_crates, "Crates update all")
						map("n", "<leader>RU", crates.upgrade_crate, "Crates upgrade")
						map("v", "<leader>RU", crates.upgrade_crates, "Crates upgrade selected")
						map("n", "<leader>RA", crates.upgrade_all_crates, "Crates upgrade all")
						map("n", "<leader>RD", crates.open_documentation, "Crates open docs.rs")
						map("n", "<leader>RC", crates.open_crates_io, "Crates open crates.io")
						map("n", "<leader>RR", crates.open_repository, "Crates open repository")
					end,
				},
			}
		end,
	},
}
