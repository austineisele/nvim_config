return {
  "coder/claudecode.nvim",
  dependencies = { "folke/snacks.nvim" },
  -- Drives the `claude` CLI over the same IDE-integration protocol the
  -- official VS Code / JetBrains extensions use: selection context,
  -- open-buffer awareness, and in-editor diff review.
  opts = {
    terminal = {
      provider = "snacks",
      split_side = "right",
      split_width_percentage = 0.35,
    },
  },
  keys = {
    { "<leader>Cc", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
    { "<leader>Cf", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
    { "<leader>Cr", "<cmd>ClaudeCode --resume<cr>", desc = "Resume session" },
    { "<leader>CC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue last session" },
    { "<leader>Cb", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
    { "<leader>Cs", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send selection" },
    -- Send the file/dir under the cursor from neo-tree
    {
      "<leader>Cs",
      "<cmd>ClaudeCodeTreeAdd<cr>",
      desc = "Add file from tree",
      ft = { "neo-tree", "netrw", "oil" },
    },
    -- Diff review (only active inside a Claude-proposed diff)
    { "<leader>Ca", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
    { "<leader>Cd", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny diff" },
  },
}
