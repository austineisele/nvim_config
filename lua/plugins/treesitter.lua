-- nvim-treesitter `main` branch (the old `master` branch is EOL and breaks on
-- Neovim 0.12). On main the plugin only installs parsers/queries; highlighting
-- is Neovim's own vim.treesitter.start(), turned on per buffer below.
-- Needs: tree-sitter CLI (scoop install tree-sitter) and a C compiler (gcc).

-- Installed up front (the old ensure_installed list plus parsers that were
-- already installed). Anything else is installed the first time its filetype
-- is opened, like the old auto_install = true.
local ensure_installed = {
  "lua", "go", "gomod", "gosum", "c", "cpp", "python", "bash", "html", "css",
  "scss", "javascript", "typescript", "tsx", "json", "yaml", "toml", "xml",
  "markdown", "markdown_inline", "svelte", "query", "vim", "vimdoc",
  "dockerfile", "gitignore", "editorconfig", "c_sharp", "razor", "prisma",
  "graphql", "sql", "java", "php", "powershell", "http", "ini", "ssh_config",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- main does not support lazy-loading
    build = ":TSUpdate",
    init = function()
      -- The Windows tree-sitter CLI defaults to MSVC's cl.exe; use scoop's gcc
      if vim.fn.has("win32") == 1 and not vim.env.CC then
        vim.env.CC = "gcc"
      end
    end,
    config = function()
      local ts = require("nvim-treesitter")
      -- Check/install the list after the UI is up (loading the installer at
      -- startup cost ~20 ms). Async; a no-op for parsers already installed.
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function() ts.install(ensure_installed) end,
      })

      -- Highlight queries that are slow to compile. Measured here, once per
      -- session, blocking the UI: c_sharp 313 ms, razor 384 ms (lua: 7 ms).
      --   skip:  no treesitter highlighting; Vim's cs syntax paints instantly
      --          and Roslyn semantic tokens (richer: classes vs interfaces vs
      --          structs...) layer on once the server attaches.
      --   defer: highlight after the first screen is drawn.
      -- Parsers stay installed either way (selection, injections still work).
      local skip_highlight = { c_sharp = true }
      local defer_highlight = { razor = true }

      local available -- filled on first need: languages nvim-treesitter can install
      local function start(buf, lang)
        if not vim.api.nvim_buf_is_valid(buf) then return end
        if skip_highlight[lang] then return end
        if pcall(vim.treesitter.start, buf, lang) then
          -- treesitter indent replaces the regex indent scripts (experimental on
          -- main), but only where an indents query exists: c_sharp and razor
          -- have none, and setting it anyway broke auto-indent there.
          if #vim.treesitter.query.get_files(lang, "indents") > 0 then
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if not lang then return end
          if vim.treesitter.language.add(lang) then
            if defer_highlight[lang] then
              vim.defer_fn(function() start(args.buf, lang) end, 50)
            else
              start(args.buf, lang)
            end
            return
          end
          -- No parser yet: install it if nvim-treesitter knows it, then start
          available = available or ts.get_available()
          if vim.tbl_contains(available, lang) then
            ts.install({ lang }):await(function()
              vim.schedule(function() start(args.buf, lang) end)
            end)
          end
        end,
      })

      -- Incremental selection (the old <C-space>/<BS> maps), now built into
      -- Neovim 0.12. Visual-mode `an` / `in` / `]n` / `[n` also work.
      vim.keymap.set({ "n", "x" }, "<C-space>", function()
        vim.treesitter.select("parent", vim.v.count1)
      end, { desc = "Select parent node" })
      vim.keymap.set("x", "<BS>", function()
        vim.treesitter.select("child", vim.v.count1)
      end, { desc = "Select child node" })
    end,
  },
  {
    -- Was configured through nvim-treesitter.configs (removed on main)
    "windwp/nvim-ts-autotag",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
  },
}
