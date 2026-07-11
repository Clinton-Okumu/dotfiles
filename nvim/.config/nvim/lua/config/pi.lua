-- Pi Integration for Neovim
--
-- Keymap:
--   <leader>pt  - Toggle pi side panel (vertical split beside file)

local M = {}

-- ─── Configuration ─────────────────────────────────────────────────────────

local config = {
	pi_cmd = "pi",
}

-- ─── Side Panel (Vertical Split) ───────────────────────────────────────────

local pi_panel = {
	buf = -1,
	win = -1,
}

--- Toggle pi in a vertical split beside the current file
function M.toggle_pi_panel()
	if vim.api.nvim_win_is_valid(pi_panel.win) then
		vim.api.nvim_win_close(pi_panel.win, true)
		pi_panel.win = -1
		return
	end

	-- Open a vertical split to the right, 40% of screen width
	vim.cmd("rightbelow vertical " .. math.floor(vim.o.columns * 0.4) .. "new")
	local win = vim.api.nvim_get_current_win()
	local buf = vim.api.nvim_get_current_buf()

	pi_panel.win = win
	pi_panel.buf = buf

	-- Open pi in terminal — termopen handles buftype automatically
	vim.bo[buf].bufhidden = "wipe"
	vim.fn.termopen(config.pi_cmd, {
		on_exit = function()
			vim.schedule(function()
				if vim.api.nvim_win_is_valid(win) then
					vim.api.nvim_win_close(win, true)
				end
				pi_panel.win = -1
			end)
		end,
	})
	vim.cmd("startinsert!")
end

-- ─── Setup ─────────────────────────────────────────────────────────────────

function M.setup()
	vim.keymap.set("n", "<leader>pt", M.toggle_pi_panel, { desc = "Toggle pi side panel (right split)" })
end

return M
