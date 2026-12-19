return {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    branch = "main",

    config = function()
        require("nvim-treesitter").setup()

        require("nvim-treesitter").install({
            "lua",
            "python",
            "javascript",
            "typescript",
            "vimdoc",
            "vim",
            "regex",
            "terraform",
            "sql",
            "dockerfile",
            "toml",
            "json",
            "gitignore",
            "graphql",
            "yaml",
            "make",
            "cmake",
            "markdown",
            "markdown_inline",
            "bash",
            "tsx",
            "css",
            "html",
            "c_sharp",
            "razor",
        })

        vim.api.nvim_create_autocmd("FileType", {
            pattern = "*",
            callback = function(args)
                pcall(vim.treesitter.start, args.buf)
            end,
        })

        vim.api.nvim_create_autocmd("FileType", {
            pattern = "java",
            callback = function(args)
                vim.treesitter.stop(args.buf)
            end,
        })
    end,
}
