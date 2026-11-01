return {
	"nvim-telescope/telescope.nvim",
	cmd = "Telescope",
	keys = {
		{ "<leader>ff", desc = "Telescope find files" },
		{ "<leader>fa", desc = "Telescope find all files (hidden & ignored)" },
		{ "<leader>fG", desc = "Telescope git files" },
		{ "<leader>fo", desc = "Telescope recent files" },
		{ "<leader>fq", desc = "Telescope quickfix" },
		{ "<leader>fh", desc = "Telescope help tags" },
		{ "<leader>fb", desc = "Telescope buffers" },
		{ "<leader>fg", desc = "Telescope live grep" },
		{ "<leader>fc", desc = "Find current file name occurrences" },
		{ "<leader>fs", desc = "Find current string" },
		{ "<leader>fi", desc = "Find files in nvim config" },
		{ "<leader>fk", desc = "Telescope search keymaps" },
		{ "<leader>?", desc = "Telescope search keymaps" },
	},
	dependencies = {
		"nvim-lua/plenary.nvim",
		{
			"nvim-telescope/telescope-fzf-native.nvim",
			build = "make",
			cond = function()
				return vim.fn.executable("make") == 1
			end,
		},
	},
	config = function()
		local telescope = require("telescope")
		local actions = require("telescope.actions")

		telescope.setup({
			defaults = {
				mappings = {
					i = {
						["<C-k>"] = actions.move_selection_previous, -- move to prev result
						["<C-j>"] = actions.move_selection_next, -- move to next result
						["<C-q>"] = actions.send_selected_to_qflist + actions.open_qflist, -- send selected to quickfixlist
					},
				},
			},
			pickers = {
				find_files = {
					hidden = true,
				},
			},
		})

		pcall(telescope.load_extension, "fzf")

		local builtin = require("telescope.builtin")
		vim.keymap.set("n", "<leader>ff", function()
			builtin.find_files({ hidden = true })
		end, { desc = "Telescope find files" })
		vim.keymap.set("n", "<leader>fa", function()
			builtin.find_files({ hidden = true, no_ignore = true })
		end, { desc = "Telescope find all files (hidden & ignored)" })
		vim.keymap.set("n", "<leader>fG", builtin.git_files, { desc = "Telescope git files" })
		vim.keymap.set("n", "<leader>fo", builtin.oldfiles, { desc = "Telescope recent files" })
		vim.keymap.set("n", "<leader>fq", builtin.quickfix, { desc = "Telescope quickfix" })
		vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Telescope help tags" })
		vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Telescope buffers" })

		-- Rip grep + Fzf
		vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Telescope live grep" })

		-- Find instance of current view being included
		vim.keymap.set("n", "<leader>fc", function()
			local filename_without_extension = vim.fn.expand("%:t:r")
			builtin.grep_string({ search = filename_without_extension })
		end, { desc = "Find current file name occurrences" })

		-- Grep current string (for when gd doesn't work)
		vim.keymap.set("n", "<leader>fs", function()
			builtin.grep_string({})
		end, { desc = "Find current string" })

		-- Find files in vim config
		vim.keymap.set("n", "<leader>fi", function()
			builtin.find_files({ cwd = vim.fn.stdpath("config"), hidden = true })
		end, { desc = "Find files in nvim config" })

		-- Search all keybindings in a floating window prompt
		vim.keymap.set("n", "<leader>fk", builtin.keymaps, { desc = "Search keymaps" })
		vim.keymap.set("n", "<leader>?", builtin.keymaps, { desc = "Search keymaps" })
	end,
}
