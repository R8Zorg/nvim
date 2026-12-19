return {
    {
        "alvan/vim-closetag",
        init = function()
            vim.g.closetag_filetypes = "html,razor,cshtml"
            vim.g.closetag_filenames = "*.html,*.cshtml"
        end,
    },
}
