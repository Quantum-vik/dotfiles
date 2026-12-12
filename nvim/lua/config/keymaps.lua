-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- auto-save itself is in autocmds.lua
Snacks.toggle({
  name = "Auto Save",
  get = function() return vim.g.autosave end,
  set = function(on) vim.g.autosave = on end,
}):map("<leader>uv")

-- Pick a repo or worktree and open lazygit in it. From a folder that holds several (~/Solytics) it lists each one; inside
-- a repo it lists that repo's worktrees. <leader>gg still opens the current file's repo directly.
vim.keymap.set("n", "<leader>gw", function()
  local cwd, dirs = vim.fn.getcwd(), {}
  local listed = vim.system({ "git", "worktree", "list", "--porcelain" }, { cwd = cwd, text = true }):wait()
  if listed.code == 0 then
    for dir in listed.stdout:gmatch("worktree ([^\n]+)") do dirs[#dirs + 1] = dir end
  else
    for name in vim.fs.dir(cwd) do
      if vim.uv.fs_stat(cwd .. "/" .. name .. "/.git") then dirs[#dirs + 1] = cwd .. "/" .. name end
    end
  end
  if #dirs == 0 then return vim.notify("No git repos in " .. cwd, vim.log.levels.WARN) end
  local current = LazyVim.root.git()
  table.sort(dirs, function(a, b) -- the current file's repo first, then by name
    if (a == current) ~= (b == current) then return a == current end
    return a:lower() < b:lower()
  end)
  vim.ui.select(dirs, {
    prompt = "Lazygit in",
    format_item = function(dir)
      local head = vim.system({ "git", "symbolic-ref", "--short", "-q", "HEAD" }, { cwd = dir, text = true }):wait()
      return ("%-36s %s"):format(vim.fs.basename(dir), head.code == 0 and vim.trim(head.stdout) or "(detached)")
    end,
  }, function(dir)
    if dir then Snacks.lazygit({ cwd = dir }) end
  end)
end, { desc = "Lazygit (pick repo/worktree)" })

-- Ctrl+click: go to the definition, or open the link, under the mouse (Ctrl+O goes back). kitty passes the click on to
-- Neovim in omarchy/kitty/ctrl_click.py.
vim.keymap.set({ "n", "i" }, "<C-LeftMouse>", function()
  local mouse = vim.fn.getmousepos()
  if mouse.winid == 0 or mouse.line == 0 or vim.bo[vim.api.nvim_win_get_buf(mouse.winid)].buftype ~= "" then return end
  vim.cmd.stopinsert()
  vim.schedule(function()
    vim.api.nvim_set_current_win(mouse.winid)
    vim.api.nvim_win_set_cursor(mouse.winid, { mouse.line, math.max(mouse.column - 1, 0) })
    local url = vim.fn.expand("<cWORD>"):match("https?://[^%s\"'<>%)%]]+")
    if url then vim.ui.open(url) else vim.api.nvim_feedkeys("gd", "m", false) end
  end)
end, { desc = "Go to definition (Ctrl+click)" })
