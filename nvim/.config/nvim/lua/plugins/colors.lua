local function enable_transparency()
	for _, group in ipairs({ "Normal", "NormalFloat", "LineNr", "Directory", "SignColumn" }) do
		local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
		hl.bg = nil
		hl.ctermbg = nil
		vim.api.nvim_set_hl(0, group, hl)
	end
end

return {
	{
		"Mofiqul/vscode.nvim",
		name = "vscode",
		lazy = false,
		priority = 1000,
		config = function()
			vim.cmd.colorscheme("vscode")
			enable_transparency()
		end,
	},
}
