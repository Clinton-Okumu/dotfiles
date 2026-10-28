return {
	"supermaven-inc/supermaven-nvim",
	event = "InsertEnter",
	config = function()
		require("supermaven-nvim").setup({
			keymaps = {
				accept_suggestion = "<A-m>",
				clear_suggestion = "<A-s>",
				accept_word = "<A-w>",
			},
			ignore_filetypes = { cpp = true },
			color = {
				suggestion_color = "#6A737D",
				cterm = 244,
			},
			log_level = "info",
			disable_inline_completion = false,
			disable_keymaps = false,
		})
	end,
}
