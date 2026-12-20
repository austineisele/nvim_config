return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	cmd = "Neotree",
	keys = {
		{ "<F2>", ":Neotree filesystem reveal left<CR>" },
		{ "<F3>", ":Neotree toggle focus<CR>" },
		{ "<F4>", ":Neotree close<CR>" },
	},
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons",
		"MunifTanjim/nui.nvim",
		-- image.nvim removed: it was loaded at every startup and needs ImageMagick
		-- (luarocks), which this Windows setup doesn't have
	},
	config = function()
		--neotree keymaps
		vim.keymap.set("n", "< / >", ":Neotree toggle curent_reveal_force_cwd<CR>", {})

		require("neo-tree").setup({
			event_handlers = {
				{
					event = "neo_tree_buffer_enter",
					handler = function()
						vim.opt_local.number = true
						vim.opt_local.relativenumber = true
					end,
				},
			},
		})
	end,
}
