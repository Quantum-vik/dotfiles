-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- auto-save itself is in autocmds.lua
Snacks.toggle({
  name = "Auto Save",
  get = function() return vim.g.autosave end,
  set = function(on) vim.g.autosave = on end,
}):map("<leader>uv")
