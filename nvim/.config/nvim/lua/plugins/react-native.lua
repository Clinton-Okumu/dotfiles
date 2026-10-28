-- React Native development tooling
-- Keymaps for Metro bundler, simulator, Jest, and common RN workflows.
-- Lazy-loaded with plenary (already installed). lazy.nvim merges specs
-- so this adds an init hook to plenary's existing config.

return {
	dir = vim.fn.stdpath("config"),
	name = "react-native-tools",
	ft = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
	config = function()
		local rn = vim.keymap.set

		-- Utility: find RN project root (package.json up the tree)
		local function find_rn_root()
			local cwd = vim.fn.getcwd()
			local root = vim.fn.findfile("package.json", cwd .. ";")
			if root == "" then
				vim.notify("No package.json — not a React Native project?", vim.log.levels.WARN)
				return nil
			end
			return vim.fn.fnamemodify(root, ":h")
		end

		-- Utility: run a terminal command in a split
		local function rn_terminal(cmd)
			local root = find_rn_root()
			if not root then
				return
			end
			vim.cmd("belowright new")
			local bufh = vim.api.nvim_get_current_buf()
			vim.fn.termopen(cmd, {
				cwd = root,
				on_exit = function()
					pcall(vim.api.nvim_buf_delete, bufh, { force = true })
				end,
			})
			vim.cmd("startinsert!")
		end

		-- Metro bundler
		rn("n", "<leader>rns", function()
			rn_terminal("npx react-native start")
		end, { desc = "Start Metro" })

		rn("n", "<leader>rnr", function()
			rn_terminal("npx react-native start --reset-cache")
		end, { desc = "Restart Metro (reset cache)" })

		-- Simulator
		rn("n", "<leader>rni", function()
			rn_terminal("npx react-native run-ios")
		end, { desc = "Run on iOS" })

		rn("n", "<leader>rna", function()
			rn_terminal("npx react-native run-android")
		end, { desc = "Run on Android" })

		-- Dev menu
		rn("n", "<leader>rnd", function()
			local root = find_rn_root()
			if root then
				vim.fn.system("npx react-native open-debug-menu 2>/dev/null &")
				vim.notify("Dev menu triggered", vim.log.levels.INFO)
			end
		end, { desc = "Open dev menu" })

		-- Clear caches
		rn("n", "<leader>rnc", function()
			local root = find_rn_root()
			if not root then
				return
			end
			vim.fn.system({
				"rm",
				"-rf",
				root .. "/node_modules/.cache",
				root .. "/ios/build",
				root .. "/android/.gradle",
				root .. "/android/app/build",
			})
			vim.notify("RN caches cleared", vim.log.levels.INFO)
		end, { desc = "Clear RN caches" })

		-- Jest
		rn("n", "<leader>rnt", function()
			rn_terminal("npx jest --watch")
		end, { desc = "Test (Jest watch)" })

		rn("n", "<leader>rnf", function()
			local file = vim.fn.expand("%:p")
			rn_terminal("npx jest --watch " .. vim.fn.shellescape(file))
		end, { desc = "Test current file (Jest)" })

		-- Lint
		rn("n", "<leader>rnl", function()
			rn_terminal("npx eslint . --ext .js,.jsx,.ts,.tsx")
		end, { desc = "Lint project" })

		-- Logs
		rn("n", "<leader>rnla", function()
			rn_terminal("adb logcat -s ReactNative:V ReactNativeJS:V")
		end, { desc = "Android logcat (RN)" })

		rn("n", "<leader>rnli", function()
			rn_terminal("npx react-native log-ios")
		end, { desc = "iOS system logs" })
	end,
}
