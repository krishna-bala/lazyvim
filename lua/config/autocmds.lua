-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here

local function augroup(name)
  return vim.api.nvim_create_augroup("lazyvim_config_" .. name, { clear = true })
end

vim.api.nvim_create_autocmd("FileType", {
  group = augroup("formatoptions"),
  pattern = {
    "*",
  },
  callback = function()
    -- vim.opt.formatoptions = vim.opt.formatoptions - "r"
    vim.opt.formatoptions = vim.opt.formatoptions - "o"
    vim.opt.formatoptions = vim.opt.formatoptions - "l"
  end,
  desc = "Don't continue comments on new lines, with o, or with O",
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup("git"),
  pattern = {
    "gitcommit",
    "gitrebase",
    "gitconfig",
  },
  callback = function()
    vim.opt.bufhidden = "delete"
  end,
})

vim.api.nvim_create_autocmd("BufFilePost", {
  group = augroup("claude-code"),
  pattern = {
    "*",
  },
  callback = function()
    local buf_name = vim.api.nvim_buf_get_name(0)
    if buf_name:match("claude%-code$") then
      vim.bo.buflisted = false
    end
  end,
  desc = "Hide Claude Code buffer from buffer list",
})

-- Diagnostics start hidden in every buffer; <leader>ud shows them for the current buffer.
-- Set vim.g.diagnostics_on_by_default = true to restore Neovim's default.
-- A global vim.diagnostic.enable(false) can't be used: it also blocks per-buffer enable.
vim.g.diagnostics_on_by_default = false

local function apply_diagnostics_default(buf)
  if not vim.g.diagnostics_on_by_default then
    vim.diagnostic.enable(false, { bufnr = buf })
  end
end

vim.api.nvim_create_autocmd({ "BufNew", "BufAdd" }, {
  group = augroup("diagnostics_default"),
  callback = function(ev)
    apply_diagnostics_default(ev.buf)
  end,
  desc = "Hide diagnostics in new buffers until toggled with <leader>ud",
})

-- Buffers that already exist when this file loads (the startup buffer)
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  apply_diagnostics_default(buf)
end
