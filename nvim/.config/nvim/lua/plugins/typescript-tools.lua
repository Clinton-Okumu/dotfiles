-- typescript-tools.nvim
-- Wraps ts_ls for first-class TypeScript auto-imports,
-- organize imports, rename file, go-to-source-definition.
-- Replaces vanilla ts_ls for .ts/.tsx/.js/.jsx files.

return {
	"pmizio/typescript-tools.nvim",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"neovim/nvim-lspconfig",
	},
	opts = function()
		local lsp_on_attach = require("config.lsp_on_attach")
		return {
			on_attach = lsp_on_attach.on_attach,
			capabilities = lsp_on_attach.capabilities(),
			filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
			settings = {
				-- Auto-imports on completion (the key feature for React/RN)
				-- This happens via additionalTextEdits that cmp-nvim-lsp applies
				tsserver_plugins = {},
				tsserver_file_preferences = {
					-- Auto-import completions for React/RN
					includeCompletionsForModuleExports = true,
					includeCompletionsForImportStatements = true,
					includeCompletionsWithInsertText = true,
					-- Inlay hints
					includeInlayParameterNameHints = "all",
					includeInlayParameterNameHintsWhenArgumentMatchesName = false,
					includeInlayFunctionParameterTypeHints = true,
					includeInlayVariableTypeHints = false,
					includeInlayVariableTypeHintsWhenTypeMatchesName = false,
					includeInlayPropertyDeclarationTypeHints = true,
					includeInlayFunctionLikeReturnTypeHints = true,
					includeInlayEnumMemberValueHints = true,
				},
				-- Expose all TS refactorings (extract, move, etc.) as code actions
				expose_as_code_action = "all",
				-- Complete function calls with parentheses
				complete_function_calls = true,
			},
		}
	end,
}
