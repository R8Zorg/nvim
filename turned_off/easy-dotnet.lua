return {
	"GustavEikaas/easy-dotnet.nvim",
	dependencies = { "nvim-lua/plenary.nvim", "folke/snacks.nvim" },
	config = function()
		local roslyn = vim.fn.exepath("Microsoft.CodeAnalysis.LanguageServer")

		if roslyn == "" then
			vim.notify("roslyn-ls not found in PATH", vim.log.levels.ERROR)
			return
		end

		local roslyn_dir = vim.fn.fnamemodify(roslyn, ":h:h")
		vim.env.EASY_DOTNET_ROSLYN_DLL_PATH =
			roslyn_dir .. "/lib/roslyn-ls/Microsoft.CodeAnalysis.LanguageServer.dll"

		require("easy-dotnet").setup()
	end,
}

