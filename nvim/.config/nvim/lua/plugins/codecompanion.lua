---@diagnostic disable: missing-fields

return {
	{
		"olimorris/codecompanion.nvim",
		lazy = false, -- Always load so commands are available
		cmd = {
			"CodeCompanion",
			"CodeCompanionActions",
			"CodeCompanionChat",
			-- "CodeCompanionInline",
			"CodeCompanionCmd",
		},
		ft = "codecompanion", -- Enable treesitter + syntax features
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-treesitter/nvim-treesitter",
			{
				"j-hui/fidget.nvim",
				opts = {
					progress = {
						display = { done_icon = "✔" },
					},
				},
			},
			{
				"MeanderingProgrammer/render-markdown.nvim",
				ft = { "markdown", "codecompanion" },
			},
			{
				"echasnovski/mini.diff",
				version = "*",
				config = function()
					require("mini.diff").setup()
				end,
			},
		},
		opts = function()
			local adapters = require("codecompanion.adapters")

			-- Extend Gemini adapter
			adapters.extend("gemini", {
				schema = {
					model = {
						default = "gemini-2.0-flash",
					},
				},
				tools = { "edit" }, -- Required for inline editing
				env = {
					api_key = "GEMINI_API_KEY",
				},
			})

			return {
				strategies = {
					chat = {
						adapter = "gemini",
						tools = {
							explain = {
								description = "Explain the selected code in simple terms",
								prompt = "Explain what this code does in simple terms.",
								callback = function() end,
							},
							summarize = {
								description = "Summarize code purpose and structure",
								prompt = "Summarize this code's purpose and structure.",
								callback = function() end,
							},
							rewrite = {
								description = "Refactor code to be more idiomatic and readable",
								prompt = "Rewrite this code to be more readable and idiomatic.",
								callback = function() end,
							},
							test = {
								description = "Generate unit tests for the selected code",
								prompt = "Write unit tests for this code using the appropriate testing framework.",
								callback = function() end,
							},
						},
					},
					inline = {
						adapter = "gemini",
						tool = "edit",
					},
				},
				display = {
					diff = {
						provider = "mini_diff",
					},
				},
				log_level = "debug",
			}
		end,
		config = function(_, opts)
			local key = os.getenv("GEMINI_API_KEY")
			if not key or key == "" then
				vim.notify("[CodeCompanion] Missing GEMINI_API_KEY", vim.log.levels.ERROR)
				return
			end
			vim.env.GEMINI_API_KEY = key

			require("codecompanion").setup(opts)

			-- Keybindings
			local map = vim.keymap.set
			map("n", "<leader>cc", "<cmd>CodeCompanionChat<CR>", { desc = "Chat with Gemini" })
			map("v", "<leader>cv", "<cmd>CodeCompanionChat<CR>", { desc = "Visual Gemini Chat" })
			-- map("n", "<leader>ge", "<cmd>CodeCompanionInline<CR>", { desc = "Inline Gemini Edit" })
			map("n", "<leader>cs", function()
				require("codecompanion").chat({
					system = "You are a senior developer helping with code improvements and explanations.",
				})
			end, { desc = "Senior Gemini Chat" })
		end,
	},
}
