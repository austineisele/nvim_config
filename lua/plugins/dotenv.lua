return {
  "tpope/vim-dotenv",
  -- After first paint instead of during startup
  event = "VeryLazy",
  cmd = "Dotenv",
  init = function()
    -- Load .env automatically when entering a project
    vim.g.dotenv_file = ".env"
  end,
  config = function()
    -- Load ~/.config/.env globally (dadbod connection strings)
    local global_env = vim.fn.expand("~/.config/.env")
    if vim.fn.filereadable(global_env) == 1 then
      vim.cmd("Dotenv " .. global_env)
    end
  end,
}

