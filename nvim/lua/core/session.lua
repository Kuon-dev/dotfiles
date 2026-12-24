-- Per-directory sessions so zellij resurrection can bring nvim back where it was.
-- Saved only for nvim launched via the `vi` alias (g:claudecode_autostart), so
-- git's $EDITOR nvim never clobbers a project session.
-- Restored only when the `zj` launcher resurrects a pane (g:zellij_resurrect).

local M = {}

local dir = vim.fn.stdpath "state" .. "/sessions/"
vim.fn.mkdir(dir, "p")

-- terminal/blank excluded: the Claude split is reopened by claudecode.nvim instead
vim.opt.sessionoptions = { "buffers", "curdir", "folds", "tabpages", "winsize", "help" }

function M.file()
  return dir .. vim.fn.getcwd():gsub("[/\\:]", "%%") .. ".vim"
end

function M.save()
  if vim.v.dying > 1 then return end
  -- skip until at least one real file is open, so an empty start doesn't wipe the session
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[b].buflisted and vim.bo[b].buftype == "" and vim.fn.filereadable(vim.api.nvim_buf_get_name(b)) == 1 then
      pcall(vim.cmd, "mksession! " .. vim.fn.fnameescape(M.file()))
      return
    end
  end
end

-- close windows left holding tree/terminal placeholders after a restore
local function prune()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if #vim.api.nvim_list_wins() > 1 and vim.fn.filereadable(vim.api.nvim_buf_get_name(buf)) == 0 then
      pcall(vim.api.nvim_win_close, win, false)
    end
  end
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.fn.filereadable(vim.api.nvim_buf_get_name(b)) == 0 and not vim.bo[b].modified and vim.fn.bufwinid(b) == -1 then
      pcall(vim.api.nvim_buf_delete, b, {})
    end
  end
end

function M.load()
  local f = M.file()
  if vim.fn.filereadable(f) == 1 then
    vim.cmd("silent! source " .. vim.fn.fnameescape(f))
    prune()
  end
end

if vim.g.claudecode_autostart == 1 then
  local group = vim.api.nvim_create_augroup("zellij_session", { clear = true })
  local timer = vim.uv.new_timer()
  -- debounced autosave: nvim killed by a reboot never reaches VimLeavePre
  vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "WinClosed", "TabClosed", "FocusLost" }, {
    group = group,
    callback = function()
      timer:stop()
      timer:start(2000, 0, vim.schedule_wrap(M.save))
    end,
  })
  vim.api.nvim_create_autocmd("VimLeavePre", { group = group, callback = M.save })
end

if vim.g.zellij_resurrect == 1 then
  vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    nested = true,
    callback = function()
      if vim.fn.argc() == 0 then M.load() end
    end,
  })
end

return M
