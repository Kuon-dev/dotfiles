-- AI and completion plugins configuration
return {
  {
    "hrsh7th/nvim-cmp",
    config = function()
      require("config.completion.cmp").cmp()
    end,
    dependencies = {
      "delphinus/cmp-ctags",
      "hrsh7th/cmp-nvim-lsp-document-symbol",
      "roobert/tailwindcss-colorizer-cmp.nvim",
      "ray-x/cmp-treesitter",
    },
  },

  -- Claude Code IDE integration
  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    opts = function()
      return require "config.ai.claudecode"
    end,
    cmd = {
      "ClaudeCode",
      "ClaudeCodeFocus",
      "ClaudeCodeSelectModel",
      "ClaudeCodeAdd",
      "ClaudeCodeSend",
      "ClaudeCodeTreeAdd",
      "ClaudeCodeStatus",
      "ClaudeCodeStart",
      "ClaudeCodeStop",
      "ClaudeCodeOpen",
      "ClaudeCodeClose",
      "ClaudeCodeDiffAccept",
      "ClaudeCodeDiffDeny",
      "ClaudeCodeCloseAllDiffs",
    },
    keys = {
      { "<leader>a", nil, desc = "AI/Claude Code" },
      { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
      { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
      { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude" },
      { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue Claude" },
      { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
      { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
      { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send to Claude" },
      {
        "<leader>as",
        "<cmd>ClaudeCodeTreeAdd<cr>",
        desc = "Add file",
        ft = { "NvimTree", "neo-tree", "oil", "minifiles", "netrw", "snacks_picker_list" },
      },
      { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
      { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny diff" },
    },
    init = function()
      -- The `vi` shell alias launches nvim with --cmd "let g:claudecode_autostart = 1".
      -- Plain `nvim` (e.g. as $EDITOR for git) leaves this unset and never auto-opens Claude.
      if vim.g.claudecode_autostart == 1 then
        vim.api.nvim_create_autocmd("VimEnter", {
          once = true,
          desc = "Auto-open Claude Code when launched via the vi alias",
          callback = function()
            -- scheduled so it opens after core/session.lua restores the window layout
            vim.schedule(function()
              -- zellij resurrection (`zj`) continues the cwd's last conversation, if one exists
              local project = vim.fn.expand "~/.claude/projects/" .. vim.fn.getcwd():gsub("[^%w]", "-")
              if vim.g.zellij_resurrect == 1 and #vim.fn.glob(project .. "/*.jsonl", false, true) > 0 then
                vim.cmd "ClaudeCode --continue"
              else
                vim.cmd "ClaudeCodeOpen"
              end
            end)
          end,
        })
      end
    end,
  },
}
