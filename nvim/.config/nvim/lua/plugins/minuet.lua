return {
	"milanglacier/minuet-ai.nvim",
	event = "InsertEnter",
	dependencies = {
		"nvim-lua/plenary.nvim",
	},
	config = function()
		local function get_api_key()
			local key = os.getenv("CODESTRAL_API_KEY") or os.getenv("MISTRAL_API_KEY")
			return (key and key ~= "") and key or "MISSING_API_KEY"
		end

		require("minuet").setup({
			provider = "codestral",
			provider_options = {
				codestral = {
					model = "codestral-latest",
					end_point = "https://codestral.mistral.ai/v1/fim/completions",
					api_key = get_api_key,
					stream = true,
					optional = {
						max_tokens = 256,
					},
				},
			},
			virtualtext = {
				-- Empty table ensures it NEVER auto-suggests while typing
				auto_trigger_ft = {},
				keymap = {
					-- Accept full ghost text completion
					accept = "<A-y>",
					-- Accept single line of completion
					accept_line = "<A-l>",
					-- Cycle to next suggestion / invoke if none shown
					next = "<A-]>",
					-- Cycle to previous suggestion
					prev = "<A-[>",
					-- Dismiss suggestion
					dismiss = "<A-e>",
				},
			},
		})

		local function trigger_codestral()
			local key = os.getenv("CODESTRAL_API_KEY") or os.getenv("MISTRAL_API_KEY")
			if not key or key == "" then
				vim.notify(
					"Codestral API key not found.\nPlease run: export CODESTRAL_API_KEY='...' (or restart your terminal after updating .zshrc)",
					vim.log.levels.WARN,
					{ title = "Codestral" }
				)
				return
			end
			require("minuet.virtualtext").action.next()
		end

		-- Dedicated keybinding to manually trigger Codestral suggestion in Insert mode
		vim.keymap.set("i", "<A-i>", trigger_codestral, { desc = "Prompt Codestral AI suggestion" })

		-- Normal mode shortcut to trigger suggestion
		vim.keymap.set("n", "<leader>ai", function()
			local key = os.getenv("CODESTRAL_API_KEY") or os.getenv("MISTRAL_API_KEY")
			if not key or key == "" then
				vim.notify(
					"Codestral API key not found.\nPlease run: export CODESTRAL_API_KEY='...' (or restart your terminal after updating .zshrc)",
					vim.log.levels.WARN,
					{ title = "Codestral" }
				)
				return
			end
			vim.cmd("startinsert")
			vim.schedule(function()
				require("minuet.virtualtext").action.next()
			end)
		end, { desc = "Prompt Codestral AI suggestion" })
	end,
}
