return {
  "preservim/vim-pencil",
  ft = { "markdown", "text" },
  init = function()
    -- Hard-wrap at textwidth (matches the markdown textwidth=80 autocmd)
    vim.g["pencil#wrapModeDefault"] = "hard"
    vim.g["pencil#textwidth"] = 80
  end,
  config = function()
    -- Registered after the plugin loads, so pencil#init() is defined.
    -- lazy re-fires FileType after loading, so this also inits the
    -- buffer that triggered the load.
    vim.api.nvim_create_augroup("pencil", { clear = true })
    vim.api.nvim_create_autocmd("FileType", {
      group = "pencil",
      pattern = { "markdown", "text" },
      command = "call pencil#init()",
    })
  end,
}
