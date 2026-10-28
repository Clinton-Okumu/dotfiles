return {
	{
		"folke/noice.nvim",
		event = "VeryLazy",
		dependencies = {
			"MunifTanjim/nui.nvim",
			"rcarriga/nvim-notify",
		},
		config = function()
			-- Setup nvim-notify (floating notifications)
			require("notify").setup({
				stages = "fade_in_slide_out", -- Animation style
				timeout = 3000, -- Duration in ms
				background_colour = "#1e1e2e", -- Background color for popups
				render = "default",
			})
			vim.notify = require("notify")

			-- Setup noice
			require("noice").setup({
				cmdline = {
					enabled = true, -- Replace command-line UI
					view = "cmdline_popup", -- Floating popup for commands
				},
				messages = {
					enabled = true,
					view = "notify", -- Errors, warnings, etc. in popups
					view_error = "notify", -- Error messages in notify view
					view_warn = "notify", -- Warning messages in notify view
				},
				lsp = {
					progress = { enabled = true }, -- LSP progress in floating UI
					hover = { enabled = true }, -- Floating hover docs
					signature = { enabled = false }, -- Handled by cmp-nvim-lsp-signature-help to prevent double popups
				},
				presets = {
					bottom_search = false, -- Don't show search in cmdline
					command_palette = true,
					lsp_doc_border = true,
				},
			})
		end,
	},
}
