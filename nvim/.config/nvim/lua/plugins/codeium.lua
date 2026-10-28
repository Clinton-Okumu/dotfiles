return {
	"Exafunction/codeium.nvim",
	cmd = "Codeium",
	event = "InsertEnter",
	dependencies = {
		"nvim-lua/plenary.nvim",
	},
	config = function()
		require("codeium").setup({
			virtual_text = {
				enabled = true,
				map_keys = true,
				filetypes = {
					cpp = false,
				},
				key_bindings = {
					accept = "<A-m>",
					clear = "<A-s>",
					accept_word = "<A-w>",
					next = "<M-]>",
					prev = "<M-[>",
				},
			},
		})
	end,
}
