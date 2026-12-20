return {
  "iamcco/markdown-preview.nvim",
  ft = { "markdown" },
  build = "cd app && yarn install",
  keys = {
    { "<leader>v", "<cmd>MarkdownPreview<CR>", noremap = true, silent = true, mode = "n" },
  },

  init = function()
    -- No mkdp_browserfunc: the plugin opens the preview in the default
    -- browser on Windows (the old one ran macOS's `open -a Safari`).
    vim.g.mkdp_filetypes = { "markdown" }
    vim.g.mkdp_echo_preview_url = 1
  end,
}
