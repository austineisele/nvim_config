-- LSP setup runs when the first file buffer opens (BufReadPre/BufNewFile), not
-- while lazy.nvim parses specs: doing it at spec time loaded vim.lsp and
-- cmp_nvim_lsp before the first screen was drawn (~30 ms).
--
-- C# is NOT configured here: easy-dotnet.nvim runs its own Roslyn client
-- (plugins/easy-dotnet.lua).

local function setup()
	-- Shared capabilities (nvim-cmp) for every server, including easy-dotnet's Roslyn
	local base_capabilities = vim.lsp.protocol.make_client_capabilities()
	local cmp_ok, cmp = pcall(require, "cmp_nvim_lsp")
	if cmp_ok then
		base_capabilities = cmp.default_capabilities(base_capabilities)
	end
	vim.lsp.config("*", { capabilities = base_capabilities })

	-- Capabilities for HTML/JSON that need snippet support merged with base caps
	local capabilities_html = vim.tbl_deep_extend("force", base_capabilities, {
		textDocument = {
			completion = {
				completionItem = { snippetSupport = true },
			},
		},
	})

	-- clangd benefits from explicit offsetEncoding
	local capabilities_clangd = vim.deepcopy(base_capabilities)
	capabilities_clangd.offsetEncoding = { "utf-16" }

	-- Per-attach setup for every client (was a per-server on_attach)
	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
		callback = function(args)
			local client = vim.lsp.get_client_by_id(args.data.client_id)
			if not client then
				return
			end
			local bufnr = args.buf

			-- IMPORTANT: let none-ls/prettier handle formatting for TS/JS
			if client.name == "ts_ls" or client.name == "tsserver" then
				client.server_capabilities.documentFormattingProvider = false
				client.server_capabilities.documentRangeFormattingProvider = false
			end

			vim.api.nvim_buf_create_user_command(bufnr, "Format", function(_)
				vim.lsp.buf.format({
					filter = function(c)
						-- null-ls owns formatting for every filetype we care about
						-- (csharpier for C#, prettier/stylua/rubocop elsewhere).
						return c.name == "null-ls"
					end,
				})
			end, { desc = "Format current buffer", force = true })

			if client:supports_method("textDocument/foldingRange") then
				vim.o.foldmethod = "expr"
				vim.o.foldexpr = "v:lua.vim.lsp.foldexpr()"
			end
		end,
	})

	vim.lsp.inlay_hint.enable()

	-- LUA ------------------------------------------------------------------------
	vim.lsp.enable("lua_ls")

	-- C / C++ (clangd) -----------------------------------------------------------
	vim.lsp.config("clangd", {
		cmd = { "clangd", "--background-index", "--clang-tidy" },
		filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
		root_markers = { "compile_commands.json", "compile_flags.txt", ".clangd", ".git" },
		capabilities = capabilities_clangd,
	})
	vim.lsp.enable("clangd")

	-- Go (gopls) -----------------------------------------------------------------
	vim.lsp.config("gopls", {
		cmd = { "gopls" },
		filetypes = { "go", "gomod", "gowork", "gotmpl" },
		root_markers = { "go.work", "go.mod", ".git" },
	})
	vim.lsp.enable("gopls")

	-- HTML -----------------------------------------------------------------------
	vim.lsp.config("html", {
		filetypes = { "html", "tmpl" },
		capabilities = capabilities_html,
	})
	vim.lsp.enable("html")

	-- Tailwind -------------------------------------------------------------------
	vim.lsp.config("tailwind_ls", {
		cmd = { "tailwindcss-language-server", "--stdio" },
		-- Custom name, so lspconfig's defaults don't apply: without these it
		-- attached to every buffer (Lua, Go, C#...) and started a Node server.
		filetypes = {
			"html",
			"css",
			"scss",
			"javascriptreact",
			"typescriptreact",
			"svelte",
			"razor",
		},
		root_markers = {
			"tailwind.config.js",
			"tailwind.config.ts",
			"tailwind.config.cjs",
			"tailwind.config.mjs",
			"postcss.config.js",
			"postcss.config.cjs",
			"postcss.config.mjs",
			"package.json",
		},
	})
	vim.lsp.enable("tailwind_ls")

	-- Emmet (emmet_ls) -----------------------------------------------------------
	vim.lsp.config("emmet_ls", {
		filetypes = {
			"html",
			"css",
			"scss",
			"sass",
			"less",
			"javascriptreact",
			"typescriptreact",
			"svelte",
		},
		init_options = {
			html = {
				options = {
					["bem.enabled"] = true,
				},
			},
		},
	})
	vim.lsp.enable("emmet_ls")

	-- TypeScript/JavaScript ------------------------------------------------------
	vim.lsp.config("ts_ls", {
		cmd = { "typescript-language-server", "--stdio" },
		filetypes = {
			"typescript",
			"typescriptreact",
			"typescript.tsx",
			"javascript",
			"javascriptreact",
			"javascript.jsx",
		},
		root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
	})
	vim.lsp.enable("ts_ls")

	-- YAML -----------------------------------------------------------------------
	vim.lsp.config("yamlls", {
		settings = {
			yaml = {
				schemas = {
					["https://raw.githubusercontent.com/OAI/OpenAPI-Specification/main/schemas/v3.0/schema.yaml"] = "/*",
				},
			},
		},
	})
	vim.lsp.enable("yamlls")

	-- JSON (jsonls) -------------------------------------------------------------
	vim.lsp.config("jsonls", {
		-- json5: easy-dotnet marks appsettings*.json / launchSettings.json as json5
		filetypes = { "json", "jsonc", "json5" },
		settings = {
			json = {
				validate = { enable = true },
			},
		},
		capabilities = capabilities_html,
	})
	vim.lsp.enable("jsonls")

	-- Keymaps & minor UX ---------------------------------------------------------
	vim.keymap.set("n", "K", vim.lsp.buf.hover, {}) -- Hover
	-- No <leader>gd here: it belongs to Snacks "Git Diff" (definition is `gd`).
	-- Setting it here, now that this runs on the first file open, replaced Snacks' map.
	vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, {})
	vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, {})
	vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })
	vim.keymap.set("n", "<leader>ee", vim.diagnostic.open_float, {})
end

-- Plugins list ---------------------------------------------------------------
-- Keep lspconfig installed (for its lsp/*.lua configs), but don't call its framework.
return {
	{
		"williamboman/mason.nvim",
		-- mason/bin is put on PATH in init.lua, so servers start without loading mason
		cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonUpdate", "MasonLog" },
		config = function()
			require("mason").setup({
				PATH = "prepend",
				registries = {
					"github:mason-org/mason-registry",
					"github:crashdummyy/mason-registry",
				},
			})
		end,
	},
	{
		"williamboman/mason-lspconfig.nvim",
		lazy = true,
		opts = {
			auto_install = true,
			-- We enable servers ourselves via vim.lsp.enable() above.
			-- Without this, mason-lspconfig (v2) auto-enables EVERY installed
			-- server, which attaches vtsls alongside ts_ls (two TS servers on
			-- one buffer) and tailwindcss alongside tailwind_ls.
			automatic_enable = false,
		},
	},
	{
		-- Pins non-LSP tools (formatters, debuggers) so a fresh machine
		-- installs them automatically.
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		event = "VeryLazy", -- after first paint
		dependencies = { "williamboman/mason.nvim" },
		opts = {
			ensure_installed = {
				-- NOTE: csharpier is NOT here — the internal NuGet feed 404s
				-- on it, so it's installed globally instead:
				--   dotnet tool install -g csharpier \
				--     --add-source https://api.nuget.org/v3/index.json
				"netcoredbg", -- C# debug adapter (used by easy-dotnet + nvim-dap)
			},
		},
	},
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		config = setup,
	},
}
