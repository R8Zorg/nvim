-- LSP Support
return {
	-- LSP Configuration
	-- https://github.com/neovim/nvim-lspconfig
	"neovim/nvim-lspconfig",
	event = "VeryLazy",
	dependencies = {
		-- LSP Management
		-- https://github.com/williamboman/mason.nvim
		{ "williamboman/mason.nvim" },
		-- https://github.com/williamboman/mason-lspconfig.nvim
		{ "williamboman/mason-lspconfig.nvim" },

		-- Auto-Install LSPs, linters, formatters, debuggers
		-- https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim
		{ "WhoIsSethDaniel/mason-tool-installer.nvim" },

		-- Useful status updates for LSP
		-- https://github.com/j-hui/fidget.nvim
		{ "j-hui/fidget.nvim", opts = {} },

		-- Additional lua configuration, makes nvim stuff amazing!
		-- https://github.com/folke/neodev.nvim
		{ "folke/neodev.nvim", opts = {} },
	},
	config = function()
		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
			-- Create a function that lets us more easily define mappings specific LSP related items.
			-- It sets the mode, buffer and description for us each time.
			callback = function(event)
				local map = function(keys, func, desc)
					vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
				end
				-- Jump to the definition of the word under your cursor.
				--  This is where a variable was first declared, or where a function is defined, etc.
				--  To jump back, press <C-T>.
				map("gd", require("telescope.builtin").lsp_definitions, "[G]oto [D]efinition")

				--  For example, in C this would take you to the header
				map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")

				-- Jump to the implementation of the word under your cursor.
				--  Useful when your language has ways of declaring types without an actual implementation.
				map("gI", require("telescope.builtin").lsp_implementations, "[G]oto [I]mplementation")

				-- Jump to the type of the word under your cursor.
				--  Useful when you're not sure what type a variable is and you want to seeAG
				--  the definition of its *type*, not where it was *defined*.
				map("<leader>D", require("telescope.builtin").lsp_type_definitions, "Type [D]efinition")

				-- Find references for the word under your cursor.
				map("gr", require("telescope.builtin").lsp_references, "[G]oto [R]eferences")

				-- Rename the variable under your cursor
				--  Most Language Servers support renaming across files, etc.
				map("rr", vim.lsp.buf.rename, "[R]e[n]ame")

				-- Execute a code action, usually your cursor needs to be on top of an error
				-- or a suggestion from your LSP for this to activate.
				map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")

				-- Fuzzy find all the symbols in your current document.
				--  Symbols are things like variables, functions, types, etc.
				map("<leader>ds", require("telescope.builtin").lsp_document_symbols, "[D]ocument [S]ymbols")

				-- Fuzzy find all the symbols in your current workspace
				--  Similar to document symbols, except searches over your whole project.
				map("<leader>ws", require("telescope.builtin").lsp_dynamic_workspace_symbols, "[W]orkspace [S]ymbols")

				-- Opens a popup that displays documentation about the word under your cursor
				--  See `:help K` for why this keymap
				map("K", vim.lsp.buf.hover, "Hover Documentation")

				map("<leader>wa", vim.lsp.buf.add_workspace_folder, "[W]orkspace [A]dd Folder")
				map("<leader>wr", vim.lsp.buf.remove_workspace_folder, "[W]orkspace [R]emove Folder")
				map("<leader>wl", function()
					print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
				end, "[W]orkspace [L]ist Folders")

				-- The following two autocommands are used to highlight references of the
				-- word under your cursor when your cursor rests there for a little while.
				--    See `:help CursorHold` for information about when this is executed
				--
				-- When you move your cursor, the highlights will be cleared (the second autocommand).
				local client = vim.lsp.get_client_by_id(event.data.client_id)
				if client and client.server_capabilities.documentHighlightProvider then
					vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
						buffer = event.buf,
						callback = vim.lsp.buf.document_highlight,
					})

					vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
						buffer = event.buf,
						callback = vim.lsp.buf.clear_references,
					})
				end
			end,
		})

    local platform = require("core.platform")
    local lsp_capabilities = require("cmp_nvim_lsp").default_capabilities()

    -- Общие capabilities для всех LSP-серверов
    vim.lsp.config("*", {
        capabilities = lsp_capabilities,
    })

    -- LSP-серверы, которыми управляет Mason на Arch Linux
    local masolocal mason_servers = {
      "pylsp",
      "bashls",
      "cssls",
      "html",
      "gradle_ls",
      "jdtls",
      "lua_ls",
      "jsonls",
      "lemminx",
      "marksman",
      "quick_lint_js",
      "yamlls",
    }

    local enabled_servers = {
      "pylsp",
      "bashls",
      "cssls",
      "html",
      "gradle_ls",
      "lua_ls",
      "jsonls",
      "lemminx",
      "marksman",
      "quick_lint_js",
      "yamlls",
    }

    if not platform.is_nixos then
        -- Arch Linux: устанавливаем серверы через Mason
        require("mason").setup()

        require("mason-lspconfig").setup({
            ensure_installed = mason_servers,
            automatic_enable = false,
        })

        require("mason-tool-installer").setup({
            ensure_installed = {
                "java-debug-adapter",
                "java-test",
                "stylua",
            },
        })

        -- Mason Tools Installer не всегда запускается автоматически
        vim.api.nvim_command("MasonToolsInstall")

        -- Включаем серверы вручную
        vim.lsp.enable(enabled_servers)
    else
        -- NixOS: серверы устанавливаются через Home Manager
        -- Пока включаем только lua_ls, поскольку он уже есть в dependencies.nix
        vim.lsp.enable({
          "pylsp",
          "bashls",
          "cssls",
          "html",
          "lua_ls",
          "jsonls",
          "lemminx",
          "marksman",
          "quick_lint_js",
          "yamlls",
        })
    end

    -- Настройки Python LSP
    vim.lsp.config.pylsp = {
        settings = {
            pylsp = {
                plugins = {
                    pycodestyle = {
                        ignore = { "E203" },
                        maxLineLength = 88,
                    },

                    autopep8 = { enabled = false },
                    yapf = { enabled = false },

                    ruff = {
                        enabled = true,
                        formatEnabled = true,
                        extendSelect = { "I" },
                        unfixable = { "F401" },
                    },

                    pylsp_mypy = {
                        enabled = true,
                        live_mode = true,
                    },
                },
            },
        },
    }
		-- Globally configure all LSP floating preview popups (like hover, signature help, etc)
		local open_floating_preview = vim.lsp.util.open_floating_preview
		function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
			opts = opts or {}
			opts.border = opts.border or "rounded" -- Set border to rounded
			return open_floating_preview(contents, syntax, opts, ...)
		end
	end,
}
