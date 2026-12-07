return {
    "soemre/commentless.nvim",
    cmd = "Commentless",
    keys = {
        {
            "<leader>ch",
            function()
                require("commentless").toggle()
                -- vim.wo.foldlevel = require("commentless").is_hidden() and 0 or 99
            end,
            desc = "Toggle Comments",
        },
    },
    dependencies = {
        "nvim-treesitter/nvim-treesitter",
    },
    opts = {
        -- Customize Configuration
    },
}
