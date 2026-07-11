-- Pi Integration for Neovim
--
-- Provides floating terminal, quick ask, and code review features
-- using the pi coding agent CLI.
--
-- Keymaps (all under <leader>p):
--   pt  - Toggle pi floating terminal
--   pa  - Ask pi a question (prompts for input)
--   ps  - Ask pi about visual selection (in visual mode)
--   pf  - Ask pi about current file
--   pr  - Review/audit current file

local M = {}

-- ─── Configuration ─────────────────────────────────────────────────────────

local config = {
	-- Default pi command (adjust if pi is installed elsewhere)
	pi_cmd = "pi",
	-- Additional args for quick ask mode
	quick_args = { "-p" },
	-- Floating terminal dimensions (% of editor)
	term_width = 0.8,
	term_height = 0.8,
	-- Window border style
	border = "rounded",
}

-- ─── Helpers ───────────────────────────────────────────────────────────────

--- Get the visual selection text
---@return string
function M.get_visual_selection()
	local save = vim.fn.getreg("v")
	local save_mode = vim.fn.getregmode("v")
	vim.cmd('noautocmd sil norm! "vy"')
	local selected = vim.fn.getreg("v")
	vim.fn.setreg("v", save, save_mode)
	return selected
end

--- Get current buffer info for context
---@return table
function M.get_buffer_context()
	local bufnr = vim.api.nvim_get_current_buf()
	local filepath = vim.api.nvim_buf_get_name(bufnr)
	local filename = vim.fn.fnamemodify(filepath, ":t")
	local filetype = vim.bo[bufnr].filetype
	local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
	local content = table.concat(lines, "\n")
	local line_count = #lines
	local cursor_line = vim.fn.line(".")
	return {
		filepath = filepath,
		filename = filename,
		filetype = filetype,
		content = content,
		line_count = line_count,
		cursor_line = cursor_line,
	}
end

--- Create a scratch buffer with content
---@param content string  Text to show
---@param filetype string Optional filetype for syntax highlighting
---@param title string    Optional window title
---@return integer bufnr
function M.create_scratch_buffer(content, filetype, title)
	local buf = vim.api.nvim_create_buf(false, true) -- nofile, scratch
	vim.api.nvim_buf_set_option(buf, "buftype", "nofile")
	vim.api.nvim_buf_set_option(buf, "bufhidden", "wipe")
	vim.api.nvim_buf_set_option(buf, "modifiable", true)
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(content, "\n"))
	vim.api.nvim_buf_set_option(buf, "modifiable", false)
	if filetype and filetype ~= "" then
		vim.api.nvim_buf_set_option(buf, "filetype", filetype)
	end
	-- Close with q or Escape
	vim.api.nvim_buf_set_keymap(buf, "n", "q", "<cmd>close!<CR>", { noremap = true, silent = true })
	vim.api.nvim_buf_set_keymap(buf, "n", "<ESC>", "<cmd>close!<CR>", { noremap = true, silent = true })
	return buf
end

--- Open a floating window for a buffer
---@param bufnr integer
---@param opts table|nil  overrides: width, height, title, border
---@return integer win_id
function M.open_floating_window(bufnr, opts)
	opts = opts or {}
	local width = opts.width or math.floor(vim.o.columns * config.term_width)
	local height = opts.height or math.floor(vim.o.lines * config.term_height)
	local row = math.floor((vim.o.lines - height) / 2)
	local col = math.floor((vim.o.columns - width) / 2)

	local win_id = vim.api.nvim_open_win(bufnr, true, {
		relative = "editor",
		width = width,
		height = height,
		row = row,
		col = col,
		style = "minimal",
		border = opts.border or config.border,
		title = opts.title or "Pi",
		title_pos = "center",
	})
	return win_id
end

--- Run pi -p asynchronously, streaming output to a scratch buffer
---@param prompt string  The question/prompt for pi
---@param args table     Additional args (e.g., {"@filename"})
---@param opts table|nil { title, filetype }
function M.run_pi_async(prompt, args, opts)
	opts = opts or {}
	-- Create output buffer
	local buf = M.create_scratch_buffer("⏳ Running pi...\n", opts.filetype, opts.title)
	local win = M.open_floating_window(buf, { title = opts.title or "Pi" })

	-- Build command: pi -p "prompt" [args...]
	local cmd_args = {}
	for _, a in ipairs(config.quick_args) do
		table.insert(cmd_args, a)
	end
	table.insert(cmd_args, prompt)
	if args then
		for _, a in ipairs(args) do
			table.insert(cmd_args, a)
		end
	end

	-- Run asynchronously with vim.system (Neovim 0.10+)
	local stdout_data = {}
	local stderr_data = {}

	local on_exit = function(result)
		local output = table.concat(stdout_data, "")
		local err = table.concat(stderr_data, "")

		vim.schedule(function()
			if not vim.api.nvim_buf_is_valid(buf) then
				return
			end
			vim.api.nvim_buf_set_option(buf, "modifiable", true)
			if result.code ~= 0 then
				local lines = vim.split(err .. "\n" .. output, "\n")
				vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
			else
				-- Remove trailing newline from output
				local lines = vim.split(vim.trim(output), "\n")
				if #lines == 0 then
					lines = { "(no output)" }
				end
				vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
			end
			vim.api.nvim_buf_set_option(buf, "modifiable", false)
			-- Try to set markdown filetype for pretty rendering
			pcall(function()
				vim.api.nvim_buf_set_option(buf, "filetype", "markdown")
			end)
		end)
	end

	local system = vim.system({
		config.pi_cmd,
		table.unpack(cmd_args),
	}, {
		text = true,
	}, function(result)
		on_exit(result)
	end)

	-- Capture stdout incrementally (replaces the buffer content)
	-- We use on_stdout callback to update the buffer
	-- But vim.system doesn't support streaming callbacks directly
	-- For streaming, we'd need jobstart. Let's use jobstart for better UX.

	-- Actually, let's switch to vim.fn.jobstart for streaming output
	-- Cancel the system call and use jobstart instead
	system:close()

	-- Use jobstart for streaming output
	local job_id = vim.fn.jobstart({
		config.pi_cmd,
		"-p",
		prompt,
		table.unpack(args or {}),
	}, {
		stdout_buffered = false,
		stderr_buffered = true,
		on_stdout = function(_, data)
			if not data then
				return
			end
			vim.schedule(function()
				if not vim.api.nvim_buf_is_valid(buf) then
					return
				end
				vim.api.nvim_buf_set_option(buf, "modifiable", true)
				-- Replace "⏳ Running pi..." with first output
				local first_line = vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1]
				if first_line and first_line:match("^⏳") then
					vim.api.nvim_buf_set_lines(buf, 0, -1, false, data)
				else
					local existing = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
					if #data > 0 and data[#data] == "" then
						data[#data] = nil -- Remove trailing empty
					end
					for _, line in ipairs(data) do
						table.insert(existing, line)
					end
					vim.api.nvim_buf_set_lines(buf, 0, -1, false, existing)
				end
				vim.api.nvim_buf_set_option(buf, "modifiable", false)
			end)
		end,
		on_stderr = function(_, data)
			if not data then
				return
			end
			for _, line in ipairs(data) do
				if line ~= "" then
					table.insert(stderr_data, line)
				end
			end
		end,
		on_exit = function(_, code)
			vim.schedule(function()
				if not vim.api.nvim_buf_is_valid(buf) then
					return
				end
				vim.api.nvim_buf_set_option(buf, "modifiable", true)
				if code ~= 0 and #stderr_data > 0 then
					local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
					table.insert(lines, "")
					table.insert(lines, "─── stderr ───")
					for _, line in ipairs(stderr_data) do
						table.insert(lines, line)
					end
					vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
				end
				-- Set markdown filetype on completion
				pcall(function()
					vim.api.nvim_buf_set_option(buf, "filetype", "markdown")
				end)
				vim.api.nvim_buf_set_option(buf, "modifiable", false)
			end)
		end,
	})

	return buf, win, job_id
end

-- ─── Floating Terminal for Pi ──────────────────────────────────────────────

local pi_terminal = {
	buf = -1,
	win = -1,
}

--- Toggle a floating terminal running pi
function M.toggle_pi_terminal()
	if vim.api.nvim_win_is_valid(pi_terminal.win) then
		vim.api.nvim_win_hide(pi_terminal.win)
		return
	end

	local width = math.floor(vim.o.columns * config.term_width)
	local height = math.floor(vim.o.lines * config.term_height)
	local row = math.floor((vim.o.lines - height) / 2)
	local col = math.floor((vim.o.columns - width) / 2)

	local buf = pi_terminal.buf
	if not vim.api.nvim_buf_is_valid(buf) then
		buf = vim.api.nvim_create_buf(false, true)
		pi_terminal.buf = buf
	end

	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = row,
		col = col,
		style = "minimal",
		border = config.border,
		title = " Pi ",
		title_pos = "center",
	})
	pi_terminal.win = win

	-- Start terminal if this is a fresh buffer
	if vim.bo[buf].buftype ~= "terminal" then
		vim.fn.termopen(config.pi_cmd, {
			on_exit = function()
				-- Auto-close the window when pi exits
				vim.schedule(function()
					if vim.api.nvim_win_is_valid(win) then
						vim.api.nvim_win_close(win, true)
					end
					pi_terminal.win = -1
				end)
			end,
		})
		vim.cmd("startinsert!")
	end
end

-- ─── Quick Actions ─────────────────────────────────────────────────────────

--- Ask pi a question (prompts for input)
function M.ask_question()
	vim.ui.input({ prompt = "Ask pi: " }, function(input)
		if not input or input == "" then
			return
		end
		M.run_pi_async(input, {}, { title = "Pi - Question" })
	end)
end

--- Ask pi about the current file
function M.ask_about_file()
	local ctx = M.get_buffer_context()
	if ctx.filepath == "" then
		vim.notify("Buffer has no file path", vim.log.levels.WARN)
		return
	end

	vim.ui.input({ prompt = "Ask pi about " .. ctx.filename .. ": " }, function(input)
		if not input or input == "" then
			return
		end

		local prompt = string.format(
			"Regarding the file %s (%s, %d lines):\n\n```%s\n%s\n```\n\n%s",
			ctx.filename,
			ctx.filepath,
			ctx.line_count,
			ctx.filetype,
			ctx.content,
			input
		)
		M.run_pi_async(prompt, {}, { title = "Pi - " .. ctx.filename })
	end)
end

--- Ask pi about the current visual selection
function M.ask_about_selection()
	local selected = M.get_visual_selection()
	if selected == "" then
		vim.notify("No selection", vim.log.levels.WARN)
		return
	end

	local ctx = M.get_buffer_context()
	local filename = ctx.filename ~= "" and ctx.filename or "buffer"

	vim.ui.input({ prompt = "Ask pi about selection: " }, function(input)
		if not input or input == "" then
			return
		end

		local prompt = string.format(
			"Regarding this code from %s (line %d):\n\n```%s\n%s\n```\n\n%s",
			filename,
			ctx.cursor_line,
			ctx.filetype,
			selected,
			input
		)
		M.run_pi_async(prompt, {}, { title = "Pi - Selection" })
	end)
end

--- Ask pi to review the current file
function M.review_file()
	local ctx = M.get_buffer_context()
	if ctx.filepath == "" then
		vim.notify("Buffer has no file path", vim.log.levels.WARN)
		return
	end

	local prompt = string.format(
		"Review this file (%s):\n\n```%s\n%s\n```\n\n" ..
		"Please analyze it for:\n" ..
		"1. Bugs and logic errors\n" ..
		"2. Security vulnerabilities\n" ..
		"3. Performance issues\n" ..
		"4. Code style and best practices\n" ..
		"5. Suggestions for improvement\n\n" ..
		"Format the response as a structured review with clear sections.",
		ctx.filepath,
		ctx.filetype,
		ctx.content
	)
	M.run_pi_async(prompt, {}, { title = "Pi - Review: " .. ctx.filename })
end

-- ─── Setup ─────────────────────────────────────────────────────────────────

function M.setup()
	local map = vim.keymap.set

	-- Floating terminal
	map("n", "<leader>pt", M.toggle_pi_terminal, { desc = "Toggle pi floating terminal" })

	-- Quick actions
	map("n", "<leader>pa", M.ask_question, { desc = "Ask pi a question" })
	map("n", "<leader>pf", M.ask_about_file, { desc = "Ask pi about current file" })
	map("v", "<leader>ps", function()
		M.ask_about_selection()
	end, { desc = "Ask pi about selection" })
	map("n", "<leader>pr", M.review_file, { desc = "Review file with pi" })
end

return M
