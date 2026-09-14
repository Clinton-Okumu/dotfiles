return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	opts = {
		input = { enabled = true },
		notifier = { enabled = false }, -- nvim-notify and noice manage notifications
		quickfile = { enabled = true },
		words = { enabled = true },
	},
}
