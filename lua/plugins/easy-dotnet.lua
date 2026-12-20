return {
	"GustavEikaas/easy-dotnet.nvim",
	dependencies = { "nvim-lua/plenary.nvim", "folke/snacks.nvim" },
	config = function()
    local roslyn = vim.fn.exepath("Microsoft.CodeAnalysis.LanguageServer")

    if roslyn == "" then
        vim.notify("roslyn-ls not found in PATH", vim.log.levels.ERROR)
        return
    end

    roslyn = vim.fn.resolve(roslyn)

    local roslyn_dir = vim.fn.fnamemodify(roslyn, ":h:h")

    vim.env.EASY_DOTNET_ROSLYN_DLL_PATH =
    roslyn_dir .. "/lib/roslyn-ls/Microsoft.CodeAnalysis.LanguageServer.dll"

    local dotnet = require("easy-dotnet")
    dotnet.setup({
      debugger = {
              -- Path to custom coreclr DAP adapter
              -- When set, this fully overrides `engine`; easy-dotnet-server uses this binary as-is.
              -- When nil, easy-dotnet-server falls back to its own bundled debugger selected by `engine`.
              bin_path = vim.fn.exepath("netcoredbg"),
              -- Which bundled debugger to use when `bin_path` is nil.
              --   "netcoredbg" (default) — Samsung netcoredbg
              --   "dncdbg"               — viewizard/dncdbg (a fork of netcoredbg with a richer set of features)
              --   "sharpdbg"             — MattParkerDev/sharpdbg (a new debugger written in C#)
              engine = "netcoredbg",
              console = "integratedTerminal", -- Controls where the target app runs: "integratedTerminal" (Neovim buffer) or "externalTerminal" (OS window)
              apply_value_converters = true,
              auto_register_dap = true,
              -- Sample the debugged process' CPU/memory usage so the `easy-dotnet_cpu` and `easy-dotnet_mem`
              -- dapui widgets have data to draw. Set to false to turn sampling off and unregister the widgets.
              mem_cpu_usage = true,
              mappings = {
                open_variable_viewer = { lhs = "T", desc = "open variable viewer" },
              },
            },
    })
	end,
}

