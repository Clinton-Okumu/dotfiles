return {
    "nvimtools/none-ls.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
        local null_ls = require("null-ls")

        null_ls.setup({
            sources = {
                -- Formatters
                null_ls.builtins.formatting.stylua,
                -- Removed black and isort to avoid conflicts with conform
            },
            on_attach = function(client, bufnr)
                if client.name == "null-ls" then
                    -- Manual formatting keymap
                    vim.keymap.set("n", "<leader>fm", function()
                        vim.lsp.buf.format({ bufnr = bufnr })
                    end, { buffer = bufnr, desc = "Format with Null-LS" })
                end
            end,
        })
    end,
}
