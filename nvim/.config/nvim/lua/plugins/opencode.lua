 return {
 	"NickvanDyke/opencode.nvim",
 	dependencies = { "folke/snacks.nvim" },

 	config = function()
 		vim.g.opencode_opts = {
 			-- Your configuration, if any
 		}

 		-- Required for auto_reload
 		vim.opt.autoread = true

 		-- stylua: ignore
 		vim.keymap.set("n", "<leader>ot", function()
 			require("opencode").toggle()
 		end, { desc = "Toggle embedded opencode" })
 		vim.keymap.set("n", "<leader>oa", function()
 			require("opencode").ask("@cursor: ")
 		end, { desc = "Ask opencode" })
 		vim.keymap.set("v", "<leader>oa", function()
 			require("opencode").ask("@selection: ")
 		end, { desc = "Ask opencode about selection" })
 		vim.keymap.set({ "n", "v" }, "<leader>op", function()
 			require("opencode").select_prompt()
 		end, { desc = "Select prompt" })
 		vim.keymap.set("n", "<leader>on", function()
 			require("opencode").command("session_new")
 		end, { desc = "New session" })
 		vim.keymap.set("n", "<leader>oy", function()
 			require("opencode").command("messages_copy")
 		end, { desc = "Copy last message" })
 		vim.keymap.set("n", "<S-C-u>", function()
 			require("opencode").command("messages_half_page_up")
 		end, { desc = "Scroll messages up" })
 		vim.keymap.set("n", "<S-C-d>", function()
 			require("opencode").command("messages_half_page_down")
 		end, { desc = "Scroll messages down" })
 	end,
 }
