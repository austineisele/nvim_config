return {
  {
    "catppuccin/nvim",
    lazy = false,
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        background = {
          dark = "mocha"
        },
        transparent_background = true,
        -- auto_integrations scanned every installed plugin on each startup
        -- (~15-30 ms). This is the list it detected, plus noice/treesitter.
        -- Add an entry here when you add a plugin catppuccin supports.
        auto_integrations = false,
        integrations = {
          cmp = true,
          dadbod_ui = true,
          dap = true,
          dap_ui = true,
          gitsigns = true,
          harpoon = true,
          mason = true,
          neotree = true,
          noice = true,
          snacks = { enabled = true },
          telescope = { enabled = true },
          treesitter = true,
          which_key = true,
        }
      })
      vim.cmd.colorscheme "catppuccin"
    end
  }
}
