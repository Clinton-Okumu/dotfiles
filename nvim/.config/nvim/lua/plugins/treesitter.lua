return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	dependencies = {
		{ "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" },
	},
	config = function()
		local ts = require("nvim-treesitter")
		ts.setup()

		local ensure_installed = {
			"json",
			"javascript",
			"query",
			"typescript",
			"tsx",
			"php",
			"php_only",
			"blade",
			"yaml",
			"html",
			"css",
			"markdown",
			"markdown_inline",
			"bash",
			"lua",
			"vim",
			"vimdoc",
			"c",
			"go",
			"gomod",
			"gowork",
			"gosum",
			"gotmpl",
			"python",
			"dockerfile",
			"gitignore",
			"astro",
			"svelte",
			"vue",
			"rust",
			"sql",
			"prisma",
			"toml",
			"kdl",
			"latex",
			"typst",
			"regex",
		}

		local installed = ts.get_installed("parsers")
		local missing = vim.tbl_filter(function(lang)
			return not vim.list_contains(installed, lang)
		end, ensure_installed)
		if #missing > 0 then
			ts.install(missing)
		end

		-- Enable native Treesitter highlighting and indentation
		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("TreesitterSetup", { clear = true }),
			callback = function(args)
				if pcall(vim.treesitter.start, args.buf) then
					vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end
			end,
		})

		-- Incremental selection using Neovim 0.12 built-in treesitter selection
		local ts_select = require("vim.treesitter._select")
		vim.keymap.set("n", "gnn", function()
			ts_select.select_parent(vim.v.count1)
		end, { desc = "Init treesitter selection" })
		vim.keymap.set("x", "grn", function()
			ts_select.select_parent(vim.v.count1)
		end, { desc = "Increment treesitter node selection" })
		vim.keymap.set("x", "grc", function()
			require("nvim-treesitter-textobjects.select").select_textobject("@local.scope", "locals")
		end, { desc = "Increment treesitter scope selection" })
		vim.keymap.set("x", "grm", function()
			ts_select.select_child(vim.v.count1)
		end, { desc = "Decrement treesitter node selection" })

		-- Textobjects (nvim-treesitter-textobjects main branch)
		require("nvim-treesitter-textobjects").setup({
			select = {
				lookahead = true,
			},
			move = {
				set_jumps = true,
			},
		})

		local select = require("nvim-treesitter-textobjects.select")
		local select_maps = {
			["af"] = "@function.outer",
			["if"] = "@function.inner",
			["ac"] = "@class.outer",
			["ic"] = "@class.inner",
			["aa"] = "@parameter.outer",
			["ia"] = "@parameter.inner",
		}
		for key, query in pairs(select_maps) do
			vim.keymap.set({ "x", "o" }, key, function()
				select.select_textobject(query, "textobjects")
			end, { desc = "Select " .. query })
		end

		local move = require("nvim-treesitter-textobjects.move")
		local move_maps = {
			goto_next_start = {
				["]m"] = "@function.outer",
				["]]"] = "@class.outer",
			},
			goto_next_end = {
				["]M"] = "@function.outer",
				["]["] = "@class.outer",
			},
			goto_previous_start = {
				["[m"] = "@function.outer",
				["[["] = "@class.outer",
			},
			goto_previous_end = {
				["[M"] = "@function.outer",
				["[]"] = "@class.outer",
			},
		}
		for fn_name, maps in pairs(move_maps) do
			for key, query in pairs(maps) do
				vim.keymap.set({ "n", "x", "o" }, key, function()
					move[fn_name](query, "textobjects")
				end, { desc = fn_name .. " " .. query })
			end
		end
	end,
}
