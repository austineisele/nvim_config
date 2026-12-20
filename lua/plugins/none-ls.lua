return {
  "nvimtools/none-ls.nvim",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local null_ls = require("null-ls")
    null_ls.setup({
      sources = {
        null_ls.builtins.formatting.stylua,
        null_ls.builtins.formatting.prettier.with({
          command = vim.fn.has("win32") == 1 and "prettier.cmd" or "prettier",
          filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
          extra_args = { "--use-tabs", "--tab-width", "2" },
        }),
        null_ls.builtins.formatting.csharpier,
        null_ls.builtins.diagnostics.erb_lint,
        null_ls.builtins.diagnostics.rubocop,
        null_ls.builtins.formatting.rubocop,
      },
    })
  end,
}
