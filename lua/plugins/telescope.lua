-- Snacks picker is the main picker (snacks.lua). Telescope stays installed but
-- only loads on demand (:Telescope, <C-p>, or when another plugin requires it,
-- e.g. obsidian.nvim's search).
return {
  {
    "nvim-telescope/telescope-ui-select.nvim",
    lazy = true,
  },
  {
    "nvim-telescope/telescope.nvim",
    tag = "0.1.8",
    cmd = "Telescope",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<C-p>", function() require("telescope.builtin").find_files() end, desc = "Find Files (Telescope)" },
    },
    config = function()
      require("telescope").setup({
        defaults = {
          file_ignore_patterns = { '%__virtual.cs$' },
        },
        extensions = {
          ["ui-select"] = {
            require("telescope.themes").get_dropdown({}),
          },
        },
      })
    end,
  },
}
