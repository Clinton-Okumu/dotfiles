return {
	"windwp/nvim-ts-autotag",
	event = "VeryLazy", -- or "InsertEnter" if you want lazy loading
	config = function()
		require("nvim-ts-autotag").setup({
			filetypes = {
				"html",
				"xml",
				"javascript",
				"typescript",
				"javascriptreact",
				"typescriptreact",
				"svelte",
				"vue",
				"tsx",
				"jsx",
				"astro",
				"php",
				"blade",
			},
		})
	end,
}
