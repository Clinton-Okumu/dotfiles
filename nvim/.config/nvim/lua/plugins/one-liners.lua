return {
	{ -- This helps with php/html for indentation
		"captbaritone/better-indent-support-for-php-with-html",
		ft = { "php", "html" },
	},
	{ -- This helps with ssh tunneling and copying to clipboard
		"ojroques/vim-oscyank",
	},
	{ -- This generates docblocks
		"kkoomen/vim-doge",
		cmd = "DogeGenerate",
		keys = {
			{ "<leader>dg", "<cmd>DogeGenerate<cr>", desc = "Generate docblocks" },
		},
		build = ":call doge#install()",
	},
	{ -- Git plugin
		"tpope/vim-fugitive",
		cmd = { "G", "Git" },
	},
	{ -- Show historical versions of the file locally
		"mbbill/undotree",
		cmd = "UndotreeToggle",
		keys = {
			{ "<leader>u", "<cmd>UndotreeToggle<cr>", desc = "Toggle Undotree" },
		},
	},
	{ -- Show CSS Colors
		"brenoprata10/nvim-highlight-colors",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			require("nvim-highlight-colors").setup({})
		end,
	},
	{ -- auto clear
		"romainl/vim-cool",
	},
	{
		-- Comment plugin (Neovim 0.10+ also has native gc/gcc built-in)
		"numToStr/Comment.nvim",
		keys = { "gc", "gcc", "gb", "gbc" },
		config = function()
			require("Comment").setup()
		end,
	},
}
