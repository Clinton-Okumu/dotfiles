-- Shared LSP on_attach and capabilities
-- Used by lsp.lua and typescript-tools.lua

local M = {}

local function show_diagnostics()
	local bufnr = vim.api.nvim_get_current_buf()
	local line = vim.api.nvim_win_get_cursor(0)[1] - 1

	local diagnostics = vim.diagnostic.get(bufnr, { lnum = line })

	if #diagnostics > 0 then
		vim.diagnostic.open_float(bufnr, {
			scope = "cursor",
			focus = false,
			border = "rounded",
		})
	else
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

function M.on_attach(client, bufnr)
	-- Keep formatexpr empty so '=' and '==' use Treesitter/Vim indentation (indentexpr)
	-- instead of LSP formatting, which fails when there are syntax errors.
	vim.bo[bufnr].formatexpr = ""

	local opts = { noremap = true, silent = true, buffer = bufnr }

	local function source_action(only)
		vim.lsp.buf.code_action({
			apply = true,
			context = { only = only, diagnostics = {} },
		})
	end

	local function safe_declaration()
		if client:supports_method("textDocument/declaration") then
			vim.lsp.buf.declaration()
		else
			vim.lsp.buf.definition()
		end
	end

	vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
	vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
	vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
	vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)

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
	vim.keymap.set({ "n", "x" }, "<F3>", function()
		vim.lsp.buf.format({ async = true })
	end, opts)
	vim.keymap.set("n", "<F4>", vim.lsp.buf.code_action, opts)
	vim.keymap.set("n", "[d", function()
		vim.diagnostic.jump({ count = -1, float = true })
	end, vim.tbl_extend("force", opts, { desc = "Previous diagnostic" }))
	vim.keymap.set("n", "]d", function()
		vim.diagnostic.jump({ count = 1, float = true })
	end, vim.tbl_extend("force", opts, { desc = "Next diagnostic" }))

	if client:supports_method("textDocument/inlayHint") and vim.lsp.inlay_hint then
		vim.keymap.set("n", "<leader>th", function()
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
		end, vim.tbl_extend("force", opts, { desc = "Toggle inlay hints" }))
	end

	if client:supports_method("textDocument/codeAction") then
		vim.keymap.set("n", "<leader>li", function()
			source_action({ "source.organizeImports" })
		end, vim.tbl_extend("force", opts, { desc = "Organize imports" }))

		vim.keymap.set("n", "<leader>lf", function()
			source_action({ "source.fixAll" })
		end, vim.tbl_extend("force", opts, { desc = "Fix all" }))
	end
end

function M.capabilities()
	local capabilities = require("cmp_nvim_lsp").default_capabilities()
	capabilities.workspace = capabilities.workspace or {}
	-- Tell LSP servers (gopls, pyright, rust_analyzer, etc.) that Neovim
	-- dynamically watches files so they automatically pick up newly created
	-- or deleted files on disk without needing an LSP restart.
	capabilities.workspace.didChangeWatchedFiles = {
		dynamicRegistration = true,
	}
	return capabilities
end

return M
