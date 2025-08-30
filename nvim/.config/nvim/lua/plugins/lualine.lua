return {
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = function(_, opts)
			opts.theme = "tokyonight"

			-- Define default sections
			opts.sections = vim.tbl_deep_extend("force", opts.sections or {}, {
				lualine_a = { "mode" },
				lualine_b = { "branch", "diff" },
				lualine_c = { "filename" },
				lualine_x = { "diagnostics", "encoding", "fileformat", "filetype" },
				lualine_y = { "progress" },
				lualine_z = { "location" },
			})

			-- Optional: Add nicer separators
			opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
				section_separators = { left = "", right = "" },
				component_separators = { left = "", right = "" },
			})
		end,
	},
}
