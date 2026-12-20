return {
	"epwalsh/obsidian.nvim",
	version = "*", -- recommended, use latest release instead of latest commit
	lazy = true,
	-- Only for markdown inside the vaults (loading it pulls in nvim-cmp and
	-- re-runs markdown syntax, which made every .md file open slowly).
	event = {
		"BufReadPre " .. vim.fs.normalize(vim.fn.expand("~")) .. "/vaults/**.md",
		"BufNewFile " .. vim.fs.normalize(vim.fn.expand("~")) .. "/vaults/**.md",
	},
	cmd = { "ObsidianOpen", "ObsidianNew", "ObsidianSearch", "ObsidianQuickSwitch", "ObsidianToday", "ObsidianWorkspace" },
	dependencies = {
		-- Required.
		"nvim-lua/plenary.nvim",

		-- see below for full list of optional dependencies 👇
	},
	opts = {
		workspaces = {
			{
				name = "personal",
				path = "~/vaults/personal",
			},
			{
				name = "work",
				path = "~/vaults/work",
			},
		},

		-- see below for full list of options 👇
	},
}
