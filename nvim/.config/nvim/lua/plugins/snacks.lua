return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	opts = {
		-- Inline images via the Kitty Graphics Protocol (kitty/ghostty; tmux passthrough is handled by Snacks)
		image = { enabled = true },
		input = { enabled = true },
		notifier = { enabled = false }, -- nvim-notify and noice manage notifications
		picker = {
			enabled = true,
			-- Use the system shared library so Snacks can enable frecency/history SQLite DB
			-- without requiring the unversioned `libsqlite3.so` development symlink.
			db = { sqlite3_path = "libsqlite3.so.0" },
		},
		quickfile = { enabled = true },
		words = { enabled = true },
	},
}
