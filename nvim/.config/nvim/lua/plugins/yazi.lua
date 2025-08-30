---@type LazySpec
return {
	"mikavilpas/yazi.nvim",
	event = "VeryLazy",
	dependencies = { "folke/snacks.nvim" },
	keys = {
		{ "<leader>cd", "<cmd>Yazi<cr>", desc = "Open Yazi at current file", mode = { "n", "v" } },
		{ "<leader>cw", "<cmd>Yazi cwd<cr>", desc = "Open Yazi at cwd" },
		{ "<C-Up>", "<cmd>Yazi toggle<cr>", desc = "Resume last Yazi session" },
	},
	opts = {
		open_for_directories = false,
		keymaps = {
			show_help = "<f1>",
			open_file_in_vertical_split = "<c-v>",
			open_file_in_horizontal_split = "<c-x>",
			open_file_in_tab = "<c-t>",
			grep_in_directory = "<c-s>",
			replace_in_directory = "<c-g>",
			cycle_open_buffers = "<tab>",
			copy_relative_path_to_selected_files = "<c-y>",
			send_to_quickfix_list = "<c-q>",
			change_working_directory = "<c-\\>",
			open_and_pick_window = "<c-o>",
		},
	},
	init = function()
		vim.g.loaded_netrwPlugin = 1
	end,
}
