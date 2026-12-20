-- Byte-compile and cache every Lua module (lazy.nvim, vim-options, ...).
-- Must be first: lazy.nvim only enables it after it has loaded itself.
vim.loader.enable()

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  -- bootstrap lazy.nvim
  -- stylua: ignore
  vim.fn.system({ "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)
-- Mason-installed LSP servers/tools on PATH without loading mason.nvim at startup
vim.env.PATH = vim.fn.stdpath("data") .. "/mason/bin;" .. vim.env.PATH
vim.opt.shadafile = vim.fn.stdpath("data") .. "/shada/main.shada"

-- Shell ----------------------------------------------------------------------
-- Every process start here is scanned (Defender + CrowdStrike). Measured cost
-- of one shell-out: Git Bash ~0.28 s, pwsh -NoProfile ~1.07 s. So:
--   * shell-outs (:!, :make, :grep, dadbod, plugins' system()) use Git Bash
--   * interactive terminals (Snacks terminal, toggleterm) open pwsh with the
--     profile, same as a WezTerm tab: see vim.g.terminal_shell below
vim.opt.shellslash = true
vim.o.shell = '"C:/Users/aeisele/AppData/Local/Programs/Git/bin/bash.exe"'
vim.o.shellcmdflag = "-c"
vim.o.shellxquote = '""'
vim.g.terminal_shell = { "C:/Program Files/PowerShell/7/pwsh.exe", "-NoLogo" }

require("vim-options")
require("autocmd")
require("lazy").setup("plugins", {
  change_detection = { notify = false },
  -- No plugin here needs luarocks; skips the hererocks check
  rocks = { enabled = false },
  performance = {
    rtp = {
      -- Built-in runtime plugins this config replaces or never uses (~15 ms)
      disabled_plugins = {
        "gzip",
        "matchit", -- % still jumps between brackets; this only adds if/else/endif words
        "netrwPlugin", -- snacks explorer / neo-tree open directories instead
        "rplugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
-- colorscheme is applied in plugins/catppuccin.lua

vim.opt.list = true

-- Temporary shellslash fix for sqlcmd (Windows)
vim.api.nvim_create_autocmd("User", {
  pattern = { "DBUIOpened", "DBQuery" },
  callback = function()
    vim.opt.shellslash = false
  end,
})

vim.api.nvim_create_autocmd("User", {
  pattern = { "DBUIClosed", "DBQueryFinished" },
  callback = function()
    vim.opt.shellslash = true
  end,
})
