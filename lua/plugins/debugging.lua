return {
	"mfussenegger/nvim-dap",
	-- Loaded on first use; the rest of the maps are set in config once loaded.
	cmd = { "DapContinue", "DapToggleBreakpoint", "DapNew" },
	keys = { "<F5>", "<Leader>bp", "<Leader>B", "<Leader>lp", "<Leader>dr", "<Leader>dl" },
	dependencies = {
		"leoluz/nvim-dap-go",
		"rcarriga/nvim-dap-ui",
		"theHamsta/nvim-dap-virtual-text",
		"nvim-neotest/nvim-nio",
	},
	config = function()
		require("dapui").setup()
		require("dap-go").setup()
		require("nvim-dap-virtual-text").setup()

		local dap, dapui = require("dap"), require("dapui")

		dap.listeners.before.attach.dapui_config = function()
			dapui.open()
		end
		dap.listeners.before.launch.dapui_config = function()
			dapui.open()
		end
		dap.listeners.before.event_terminated.dapui_config = function()
			dapui.close()
		end
		dap.listeners.before.event_exited.dapui_config = function()
			dapui.close()
		end

		-- TRACE wrote every DAP message to disk; WARN keeps errors only
		dap.set_log_level("WARN")

		-- C#: easy-dotnet.nvim registers its own "easy-dotnet" adapter and
		-- configuration (project picker, builds and finds the DLL itself).

		dap.configurations.go = {
			{
				type = "go",
				name = "Debug",
				request = "launch",
				program = "${fileDirname}",
			},
		}

		vim.fn.sign_define("DapBreakpoint", { text = "🛑", texthl = "", linehl = "", numhl = "" })

		vim.keymap.set("n", "<Leader>dx", ":DapTerminate<CR>")

		vim.keymap.set("n", "<F5>", function()
			require("dap").continue()
		end)
		vim.keymap.set("n", "<F6>", dap.step_into)
		vim.keymap.set("n", "<F7>", dap.step_over)
		vim.keymap.set("n", "<F8>", dap.step_back)
		vim.keymap.set("n", "<F9>", dap.step_out)
		vim.keymap.set("n", "<Leader>dc", function()
			require("dap").run_to_cursor()
		end)
		vim.keymap.set("n", "<Leader>bp", function()
			require("dap").toggle_breakpoint()
		end)
		vim.keymap.set("n", "<Leader>?", function()
			require("dapui").eval(nil, { enter = true })
		end)
		vim.keymap.set("n", "<Leader>cb", function()
			require("dap").clear_breakpoints()
		end)
		vim.keymap.set("n", "<Leader>B", dap.set_breakpoint)
		vim.keymap.set("n", "<Leader>lp", function()
			require("dap").set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
		end)
		vim.keymap.set("n", "<Leader>dr", function()
			require("dap").repl.open()
		end)
		vim.keymap.set("n", "<Leader>dl", function()
			require("dap").run_last()
		end)
		vim.keymap.set({ "n", "v" }, "<Leader>dh", function()
			require("dap.ui.widgets").hover()
		end)
		vim.keymap.set({ "n", "v" }, "<Leader>dp", function()
			require("dap.ui.widgets").preview()
		end)
		vim.keymap.set("n", "<Leader>df", function()
			local widgets = require("dap.ui.widgets")
			widgets.centered_float(widgets.frames)
		end)
		vim.keymap.set("n", "<Leader>ds", function()
			local widgets = require("dap.ui.widgets")
			widgets.centered_float(widgets.scopes)
		end)
	end,
}
