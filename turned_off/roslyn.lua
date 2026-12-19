return {
    "seblyng/roslyn.nvim",
    ft = { "cs" },
    dependencies = {
        "neovim/nvim-lspconfig",
    },

    opts = {
        filewatching = "auto",
        broad_search = true,
    },

    config = function(_, opts)
        local capabilities =
            require("cmp_nvim_lsp").default_capabilities()

        vim.lsp.config("roslyn", {
            cmd = {
              vim.fn.exepath("Microsoft.CodeAnalysis.LanguageServer"),
              "--stdio",
            },
            capabilities = capabilities,

            settings = {
                ["csharp|background_analysis"] = {
                    dotnet_analyzer_diagnostics_scope = "openFiles",
                    dotnet_compiler_diagnostics_scope = "openFiles",
                },

                ["csharp|inlay_hints"] = {
                    csharp_enable_inlay_hints_for_implicit_object_creation = true,
                    csharp_enable_inlay_hints_for_implicit_variable_types = true,
                    csharp_enable_inlay_hints_for_lambda_parameter_types = true,
                    csharp_enable_inlay_hints_for_types = true,
                },

                ["csharp|code_lens"] = {
                    dotnet_enable_references_code_lens = true,
                    dotnet_enable_tests_code_lens = true,
                },

                ["csharp|formatting"] = {
                    dotnet_organize_imports_on_format = true,
                },
            },
        })

        require("roslyn").setup(opts)

        vim.lsp.codelens.enable(true)
    end,
}
