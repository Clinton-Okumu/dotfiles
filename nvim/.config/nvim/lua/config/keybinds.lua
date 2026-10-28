-- KEYBINDS
vim.g.mapleader = " "

vim.keymap.set("x", "J", ":m '>+1<CR>gv=gv") -- Alt Up/Down in vscode
vim.keymap.set("x", "K", ":m '<-2<CR>gv=gv")

vim.keymap.set("n", "J", "mzJ`z") -- Remap joining lines
vim.keymap.set("n", "<C-d>", "<C-d>zz") -- Keep cursor in place while moving down page
vim.keymap.set("n", "<C-u>", "<C-u>zz") -- Keep cursor in place while moving up page
vim.keymap.set("n", "n", "nzzzv") -- center screen when looping search results
vim.keymap.set("n", "N", "Nzzzv")

-- paste and don't replace clipboard over deleted text
vim.keymap.set("x", "<leader>p", [["_dP]])
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])

-- sometimes in insert mode, control-c doesn't exactly work like escape
vim.keymap.set("i", "<C-c>", "<Esc>")

vim.keymap.set("n", "<C-k>", "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<C-j>", "<cmd>cprev<CR>zz")

-- What the heck is Ex mode?
vim.keymap.set("n", "Q", "<nop>")

vim.keymap.set("n", "<leader>k", "<cmd>lnext<CR>zz")
vim.keymap.set("n", "<leader>j", "<cmd>lprev<CR>zz")

-- docblocks generator
vim.keymap.set("n", "<leader>dg", "<cmd>DogeGenerate<cr>")

-- lint / format php files for LC
vim.keymap.set("n", "<leader>cc", function()
	local cmd = vim.fn.executable("./vendor/bin/php-cs-fixer") == 1 and "./vendor/bin/php-cs-fixer" or "php-cs-fixer"
	vim.cmd("!" .. cmd .. " fix % --using-cache=no")
end, { desc = "Fix PHP formatting (php-cs-fixer)" })

-- Replace all instances of whatever is under cursor (on line)
-- Note: <leader>sw used so <leader>s (Flash jump) remains instantaneous
vim.keymap.set("n", "<leader>sw", [[:s/\<<C-r><C-w>\>//gI<Left><Left><Left>]], { desc = "Substitute word" })

-- make file executable
vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true })

-- yank into clipboard even if on ssh
vim.keymap.set("n", "<leader>y", "<Plug>OSCYankOperator")
vim.keymap.set("v", "<leader>y", "<Plug>OSCYankVisual")

-- reload current buffer from disk (safe: keeps unsaved changes)
vim.keymap.set("n", "<leader>re", "<cmd>checktime<CR>", { desc = "Reload buffer from disk" })
-- force reload, discarding unsaved changes (same as :e!)
vim.keymap.set("n", "<leader>r!", "<cmd>edit!<CR>", { desc = "Force reload buffer, discard changes" })

-- reload without exiting vim
vim.keymap.set("n", "<leader>rc", function()
	for name, _ in pairs(package.loaded) do
		if name:match("^config") or name:match("^plugins") then
			package.loaded[name] = nil
		end
	end
	dofile(vim.env.MYVIMRC)
end, { desc = "Reload config" })

vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle)

-- source current file (handles both Lua and Vimscript)
vim.keymap.set("n", "<leader><leader>", function()
	if vim.bo.filetype == "lua" or vim.fn.expand("%:e") == "lua" then
		dofile(vim.fn.expand("%:p"))
	else
		vim.cmd("source %")
	end
end, { desc = "Source current file" })

-- Map Ctrl+S in normal mode to save
vim.keymap.set("n", "<C-s>", "<cmd>w<CR>", { desc = "Save" })

-- Map Ctrl+S in insert mode to save (exits insert mode first)
vim.keymap.set("i", "<C-s>", "<Esc><cmd>w<CR>", { desc = "Save" })

-- Copy the contents of a whole file using ctrl+c in normal mode
vim.keymap.set("n", "<C-c>", "<cmd>%y+<CR>", { desc = "Copy whole file" })

-- Delete contents of a whole file safely via <leader>da
vim.keymap.set("n", "<leader>da", "<cmd>%d<CR>", { desc = "Delete whole file" })

-- LSP restart
vim.keymap.set("n", "<leader>lr", "<cmd>LspRestart<CR>", { desc = "Restart LSP" })

-- Mason
vim.keymap.set("n", "<leader>lm", "<cmd>Mason<CR>", { desc = "Open Mason" })

-- Navigate diagnostics
vim.keymap.set("n", "<leader>gl", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Go to next diagnostic" })
vim.keymap.set("n", "<leader>gL", function()
	vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Go to previous diagnostic" })
vim.keymap.set("n", "<leader>ge", vim.diagnostic.open_float, { desc = "Show diagnostic" })

-- Window / Split navigation
vim.keymap.set("n", "<A-h>", "<C-w>h", { desc = "Move to left window" })
vim.keymap.set("n", "<A-j>", "<C-w>j", { desc = "Move to window below" })
vim.keymap.set("n", "<A-k>", "<C-w>k", { desc = "Move to window above" })
vim.keymap.set("n", "<A-l>", "<C-w>l", { desc = "Move to right window" })

-- Also map in terminal mode (after double-esc to leave terminal insert)
vim.keymap.set("t", "<A-h>", "<C-\\><C-N><C-w>h", { desc = "Move to left window" })
vim.keymap.set("t", "<A-j>", "<C-\\><C-N><C-w>j", { desc = "Move to window below" })
vim.keymap.set("t", "<A-k>", "<C-\\><C-N><C-w>k", { desc = "Move to window above" })
vim.keymap.set("t", "<A-l>", "<C-\\><C-N><C-w>l", { desc = "Move to right window" })
