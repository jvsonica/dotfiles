local eslint_config_files = {
    "eslint.config.js",
    "eslint.config.mjs",
    "eslint.config.cjs",
    "eslint.config.ts",
    ".eslintrc",
    ".eslintrc.js",
    ".eslintrc.cjs",
    ".eslintrc.json",
    ".eslintrc.yaml",
    ".eslintrc.yml",
}

local function has_eslint_config(ctx)
    return vim.fs.find(eslint_config_files, { path = ctx.dirname, upward = true })[1] ~= nil
end

return {
    "mfussenegger/nvim-lint",
    opts = {
        linters_by_ft = {
            -- python = { "pylint" },
            javascript = { "eslint", "biomejs" },
            javascriptreact = { "eslint", "biomejs" },
            typescript = { "eslint", "biomejs" },
            typescriptreact = { "eslint", "biomejs" },
            markdown = { "markdownlint-cli2" },
        },
        linters = {
            ["markdownlint-cli2"] = {
                args = {
                    "--config",
                    vim.fn.expand("~/.markdownlint.json"),
                },
            },
            eslint = {
                condition = has_eslint_config,
            },
            biomejs = {
                condition = function(ctx)
                    return not has_eslint_config(ctx)
                end,
            },
        },
    },
}
