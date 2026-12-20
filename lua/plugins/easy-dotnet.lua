-- C# / .NET: the Rider replacement.
-- easy-dotnet.nvim runs Roslyn itself (LSP client name "easy_dotnet") and adds
-- build/run/watch, a test runner, debugging (netcoredbg via nvim-dap), NuGet,
-- user secrets, `dotnet new` and solution management.
--
-- Needs two global dotnet tools. The work NuGet feed 404s on public tools,
-- so install/update them from nuget.org:
--   dotnet tool install -g EasyDotnet --source https://api.nuget.org/v3/index.json --ignore-failed-sources
--   dotnet tool install -g roslyn-language-server --prerelease --source https://api.nuget.org/v3/index.json --ignore-failed-sources
-- (`update` instead of `install` to upgrade.) :checkhealth easy-dotnet verifies.

local dotnet_files = { "*.cs", "*.razor", "*.cshtml", "*.csproj", "*.fsproj", "*.sln", "*.slnx", "*.props" }

-- Loading easy-dotnet (+ nvim-dap, which it registers with) takes ~250 ms.
-- Rather than block the first screen of every C# file, load it right after
-- the file is drawn. vim.lsp.enable() in its setup attaches Roslyn to the
-- buffers that are already open.
local function load_after_paint()
	local function load()
		local buf = vim.api.nvim_get_current_buf()
		require("lazy").load({ plugins = { "easy-dotnet.nvim" } })
		-- Namespace bootstrap fills empty .cs files that exist on disk (e.g. made
		-- in the file explorer). If the first .cs opened is one of those, it was
		-- read before easy-dotnet's autocmd existed: replay BufReadPost for it.
		local name = vim.api.nvim_buf_get_name(buf)
		if
			vim.api.nvim_buf_is_valid(buf)
			and name:match("%.cs$")
			and vim.uv.fs_stat(name)
			and vim.api.nvim_buf_line_count(buf) == 1
			and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
		then
			vim.api.nvim_exec_autocmds("BufReadPost", { buffer = buf, modeline = false })
		end
	end
	if vim.v.vim_did_enter == 1 then
		vim.schedule(load)
	else
		-- lazy.nvim fires VeryLazy after the UI has drawn
		vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", once = true, callback = load })
	end
end

local function cmd(c)
	return "<cmd>Dotnet " .. c .. "<cr>"
end

return {
	"GustavEikaas/easy-dotnet.nvim",
	dependencies = { "nvim-lua/plenary.nvim", "folke/snacks.nvim" },
	-- Only .NET files (or :Dotnet / a <leader>D key) load it; it starts Roslyn.
	lazy = true,
	cmd = "Dotnet",
	init = function()
		vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
			group = vim.api.nvim_create_augroup("easy_dotnet_lazy", { clear = true }),
			pattern = dotnet_files,
			once = true,
			callback = load_after_paint,
		})
	end,
	keys = {
		{ "<leader>Db", cmd("build"), desc = "Build project" },
		{ "<leader>DB", cmd("build solution quickfix"), desc = "Build solution (errors to quickfix)" },
		{ "<leader>Dr", cmd("run"), desc = "Run project" },
		{ "<leader>DR", cmd("run profile"), desc = "Run with launch profile" },
		{ "<leader>Dw", cmd("watch"), desc = "dotnet watch" },
		{ "<leader>Dd", cmd("debug"), desc = "Debug project" },
		{ "<leader>Dt", cmd("testrunner"), desc = "Test runner" },
		{ "<leader>DT", cmd("test"), desc = "Run tests" },
		{ "<leader>Dn", cmd("new"), desc = "New project/item from template" },
		{ "<leader>Da", cmd("add package"), desc = "Add NuGet package" },
		{ "<leader>Do", cmd("outdated"), desc = "Outdated NuGet packages" },
		{ "<leader>Ds", cmd("secrets"), desc = "User secrets" },
		{ "<leader>DS", cmd("solution select"), desc = "Select solution" },
		{ "<leader>De", cmd("diagnostic errors"), desc = "Solution-wide errors" },
		{ "<leader>Dc", cmd("clean"), desc = "Clean" },
		{ "<leader>Du", cmd("restore"), desc = "Restore" },
		{ "<leader>Dx", cmd("terminal toggle"), desc = "Toggle build/run terminal" },
		{ "<leader>D<space>", "<cmd>Dotnet<cr>", desc = "All dotnet commands" },
	},
	config = function()
		-- Roslyn server settings (merged over easy-dotnet's defaults)
		vim.lsp.config("easy_dotnet", {
			settings = {
				["csharp|inlay_hints"] = {
					csharp_enable_inlay_hints_for_implicit_object_creation = true,
					csharp_enable_inlay_hints_for_implicit_variable_types = true,
					csharp_enable_inlay_hints_for_lambda_parameter_types = true,
				},
				["csharp|code_lens"] = {
					dotnet_enable_references_code_lens = true,
				},
				["csharp|completion"] = {
					-- Rider-style: complete types from namespaces you haven't imported yet
					dotnet_show_completion_items_from_unimported_namespaces = true,
				},
				["csharp|background_analysis"] = {
					-- Analyze open files only; whole-solution analysis pegs the CPU on
					-- big solutions. `<leader>De` lists solution-wide errors on demand.
					dotnet_analyzer_diagnostics_scope = "openFiles",
					dotnet_compiler_diagnostics_scope = "openFiles",
				},
			},
		})

		require("easy-dotnet").setup({
			picker = "snacks",
			lsp = {
				enabled = true,
				roslynator_enabled = true, -- Rider-like inspections/refactorings
				auto_refresh_codelens = true,
			},
			debugger = {
				-- Bundled netcoredbg; registers a "easy-dotnet" config with nvim-dap,
				-- so <F5> picks the project and builds the DLL path itself.
				auto_register_dap = true,
			},
			test_runner = {
				-- Don't run test discovery across the whole solution every time a
				-- .cs file is opened; it starts when the runner opens.
				auto_start_testrunner = false,
				viewmode = "float",
			},
			auto_bootstrap_namespace = {
				-- Empty new .cs files get `namespace X;` + a class
				type = "file_scoped",
				enabled = true,
			},
		})
	end,
}
