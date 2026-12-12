-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Auto-save, like VS Code's "files.autoSave": one second after the last change outside insert mode, and on leaving the
-- file or the window. It never overwrites a file that changed on disk since it was read here (Claude and git edit the
-- same repos): it warns once and leaves the choice to you. <leader>uv turns it off and on.
vim.g.autosave = true
local autosave = vim.api.nvim_create_augroup("autosave", { clear = true })

local function remember_mtime(ev)
  vim.b[ev.buf].disk_mtime = vim.fn.getftime(vim.api.nvim_buf_get_name(ev.buf))
end
vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "FileChangedShellPost" }, { group = autosave, callback = remember_mtime })
for _, buf in ipairs(vim.api.nvim_list_bufs()) do -- files opened before this file was loaded
  if vim.api.nvim_buf_is_loaded(buf) then remember_mtime({ buf = buf }) end
end

local function save(buf)
  if not (vim.g.autosave and vim.api.nvim_buf_is_valid(buf)) then return end
  local bo, name = vim.bo[buf], vim.api.nvim_buf_get_name(buf)
  if not bo.modified or bo.readonly or not bo.modifiable or bo.buftype ~= "" or vim.fn.filereadable(name) == 0 then return end
  if vim.fn.getftime(name) ~= vim.b[buf].disk_mtime then
    if not vim.b[buf].autosave_warned then
      vim.b[buf].autosave_warned = true
      vim.notify(vim.fn.fnamemodify(name, ":t") .. " changed on disk, so it was not auto-saved.\n:e! loads the disk version, :w! keeps yours.", vim.log.levels.WARN)
    end
    return
  end
  vim.b[buf].autosave_warned = nil
  vim.api.nvim_buf_call(buf, function() vim.cmd("silent! update") end)
end

local timer = assert(vim.uv.new_timer())
vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged" }, {
  group = autosave,
  callback = function(ev)
    timer:start(1000, 0, vim.schedule_wrap(function()
      if vim.api.nvim_get_mode().mode:sub(1, 1) ~= "i" then save(ev.buf) end
    end))
  end,
})
vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost" }, {
  group = autosave,
  callback = function(ev) vim.schedule(function() save(ev.buf) end) end,
})
Snacks.toggle({
  name = "Auto Save",
  get = function() return vim.g.autosave end,
  set = function(on) vim.g.autosave = on end,
}):map("<leader>uv")
