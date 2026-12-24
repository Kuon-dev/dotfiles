-- Treesitter configuration (nvim-treesitter main branch)
-- Highlight and indent are now built into Neovim 0.12+
local parsers = {
  "vim",
  "lua",
  "vimdoc",
  "html",
  "css",
  "javascript",
  "typescript",
  "tsx",
  "yaml",
  "rust",
  "toml",
  "python",
}

-- Treesitter is only started on FileType (see NvChad's autocmds), so a parser
-- that finishes installing after a buffer is already open is ignored until that
-- buffer is reopened. Attach it directly instead.
local function start_in_open_buffers()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) then
      pcall(vim.treesitter.start, buf)
    end
  end
end

-- Ensure parsers are installed (deferred to let the plugin fully load)
vim.defer_fn(function()
  local installed = require("nvim-treesitter").get_installed()
  local missing = {}
  for _, lang in ipairs(parsers) do
    if not vim.tbl_contains(installed, lang) then
      table.insert(missing, lang)
    end
  end
  if #missing > 0 then
    require("nvim-treesitter").install(missing):await(function()
      vim.schedule(start_in_open_buffers)
    end)
  end
end, 500)
