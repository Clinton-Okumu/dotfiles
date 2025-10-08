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
		hooks = {
			yazi_opened = function(preselected_path, yazi_buffer_id, config)
				-- Check if yazi started properly after a short delay
				vim.defer_fn(function()
					local lines = vim.api.nvim_buf_get_lines(yazi_buffer_id, 0, 1, false)
					if #lines == 0 or lines[1] == "" then
						-- Empty buffer, likely yazi failed to start; close the window
						local win_id = vim.fn.bufwinid(yazi_buffer_id)
						if win_id ~= -1 then
							vim.api.nvim_win_close(win_id, true)
						end
					end
				end, 200) -- 200ms delay to allow yazi to populate the buffer
			end,
			yazi_closed_successfully = function(chosen_file, config, state)
				-- If no file was chosen and the current buffer is empty/unnamed, close it to ease quitting
				if not chosen_file then
					local buf = vim.api.nvim_get_current_buf()
					if vim.fn.bufname(buf) == "" and #vim.api.nvim_buf_get_lines(buf, 0, -1, false) <= 1 then
						vim.cmd("bd!")
					end
				end
			end,
		},
	},
	init = function()
		vim.g.loaded_netrwPlugin = 1
	end,
}
