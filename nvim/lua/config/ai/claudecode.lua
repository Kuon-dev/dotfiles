-- claudecode.nvim configuration
-- https://github.com/coder/claudecode.nvim
return {
  auto_start = true, -- start the WebSocket server on setup so the CLI can attach
  log_level = "warn",
  terminal_cmd = nil, -- resolved from PATH (~/.local/bin/claude)

  terminal = {
    split_side = "right",
    split_width_percentage = 0.50,
    provider = "snacks",
    auto_close = true,
    -- Keys local to the Claude terminal window. <M-c> from the editor is in core/keymaps.lua.
    snacks_win_opts = {
      keys = {
        claude_back_to_editor = {
          "<M-c>",
          function()
            vim.cmd "stopinsert"
            vim.cmd "wincmd p"
          end,
          mode = { "t", "n" },
          desc = "Back to editor",
        },
      },
    },
  },

  diff_opts = {
    layout = "vertical",
    open_in_new_tab = false,
    keep_terminal_focus = false,
  },
}
