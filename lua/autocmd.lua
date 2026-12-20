-- vim-pencil init lives in lua/plugins/pencil.lua so it runs after the
-- plugin is loaded (avoids an E117 race with lazy's ft loader).

-- Strip stray carriage returns before saving (they show up as ^M when a file
-- has mixed line endings). Runs only when one exists, so normal saves cost
-- nothing, and runs *before* the write so the cleaned text is what gets saved.
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*",
  callback = function()
    if vim.fn.search([[\r$]], "nw") > 0 then
      local view = vim.fn.winsaveview()
      vim.cmd([[keepjumps keeppatterns %s/\r$//e]])
      vim.fn.winrestview(view)
    end
  end,
})
