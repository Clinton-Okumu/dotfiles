-- Disable optional providers to avoid warnings
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_python3_provider = 0

-- OPTIONS
local set = vim.opt

--line nums
set.relativenumber = true
set.number = true

-- indentation and tabs
set.tabstop = 4
set.shiftwidth = 4
set.autoindent = true
set.expandtab = true

-- search settings
set.ignorecase = true
set.smartcase = true

-- appearance
set.termguicolors = true
set.background = "dark"
set.signcolumn = "yes"
set.cmdheight = 1
set.fillchars = { eob = " " }

-- cursor line
set.cursorline = true

-- 80th column
set.colorcolumn = "80"

-- clipboard (scheduled to defer external provider probe off the critical startup path)
vim.schedule(function()
	set.clipboard = "unnamedplus"
end)

-- backspace
set.backspace = "indent,eol,start"

-- split windows
set.splitbelow = true
set.splitright = true

-- dw/diw/ciw works on full-word
set.iskeyword:append("-")

-- keep cursor at least 8 rows from top/bot
set.scrolloff = 8

-- undo dir settings
set.swapfile = false
set.backup = false
set.undodir = os.getenv("HOME") .. "/.vim/undodir"
set.undofile = true

-- incremental search
set.incsearch = true

-- faster cursor hold without excessive wakeups (standard: 250-300ms)
set.updatetime = 300

-- Extra filetype detection
vim.filetype.add({
	extension = {
		astro = "astro",
		gotmpl = "gotmpl",
	},
	pattern = {
		-- YAML subfiletypes expected by nvim-lspconfig (yamlls)
		[".*docker%-compose[^/]*%.ya?ml"] = "yaml.docker-compose",
		["compose[^/]*%.ya?ml"] = "yaml.docker-compose",
		[".*/compose[^/]*%.ya?ml"] = "yaml.docker-compose",
		["%.gitlab%-ci%.ya?ml"] = "yaml.gitlab",
		[".*/%.gitlab%-ci%.ya?ml"] = "yaml.gitlab",
		["%.gitlab/.*%.ya?ml"] = "yaml.gitlab",
		[".*/%.gitlab/.*%.ya?ml"] = "yaml.gitlab",
		["values[-_.]?[^/]*%.ya?ml"] = "yaml.helm-values",
		[".*/values[-_.]?[^/]*%.ya?ml"] = "yaml.helm-values",
	},
})

-- statusline and tabline
set.laststatus = 2
set.showtabline = 0

-- auto-reload buffers when files change outside of nvim (AI tools, git, etc.)
set.autoread = true

-- Active background timer to check for external file changes (e.g. AI edits)
-- continuously every 500ms even when idle without needing keypresses or :e!
local auto_reload_timer = (vim.uv or vim.loop).new_timer()
if auto_reload_timer then
	auto_reload_timer:start(
		500,
		500,
		vim.schedule_wrap(function()
			if vim.o.autoread and vim.api.nvim_get_mode().mode ~= "c" then
				vim.cmd("checktime")
			end
		end)
	)
end

-- Also check immediately on focus, buffer switch, or cursor idle
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
	pattern = "*",
	callback = function()
		if vim.o.autoread and vim.api.nvim_get_mode().mode ~= "c" then
			vim.cmd("checktime")
		end
	end,
	desc = "Reload buffers on external file changes",
})

-- Clean up timer on exit
vim.api.nvim_create_autocmd("VimLeavePre", {
	callback = function()
		if auto_reload_timer and not auto_reload_timer:is_closing() then
			auto_reload_timer:stop()
			auto_reload_timer:close()
		end
	end,
})
