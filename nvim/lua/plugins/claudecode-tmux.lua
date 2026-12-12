-- Claude Code in Neovim (LazyVim's ai.claudecode extra, <leader>a…), with parts borrowed from
-- github.com/thakurnishu/.dotfiles: Claude opens in its own tmux window named "<project>-claude" instead of a split,
-- and its proposed edits show as an inline red/green diff.

local function win_name()
  return vim.fn.fnamemodify(vim.fn.getcwd(), ":t") .. "-claude"
end

local function win_exists(name)
  for line in vim.fn.system("tmux list-windows -F '#{window_name}'"):gmatch("[^\n]+") do
    if line == name then return true end
  end
  return false
end

local tmux = {}
function tmux.setup(config) tmux.config = config or {} end
function tmux.is_available() return vim.env.TMUX ~= nil and vim.env.TMUX ~= "" end
function tmux.get_active_bufnr() return nil end -- Claude runs in a tmux window, not a Neovim buffer
function tmux.open(cmd, env)
  if not tmux.is_available() then
    vim.notify("Not inside a tmux session", vim.log.levels.WARN)
    return
  end
  local name = win_name()
  if win_exists(name) then
    vim.fn.system({ "tmux", "select-window", "-t", name })
    return
  end
  local parts = {}
  for k, v in pairs(env or {}) do parts[#parts + 1] = k .. "=" .. vim.fn.shellescape(tostring(v)) end
  vim.fn.system({ "tmux", "new-window", "-n", name, table.concat(parts, " ") .. " " .. cmd })
end
function tmux.close()
  if win_exists(win_name()) then vim.fn.system({ "tmux", "kill-window", "-t", win_name() }) end
end
tmux.simple_toggle, tmux.focus_toggle, tmux.toggle = tmux.open, tmux.open, tmux.open

local function diff_colors()
  vim.api.nvim_set_hl(0, "ClaudeCodeInlineDiffAdd", { bg = "#2a4a2a" })
  vim.api.nvim_set_hl(0, "ClaudeCodeInlineDiffDelete", { bg = "#4a2a2a", strikethrough = true })
end

return {
  "coder/claudecode.nvim",
  opts = {
    terminal = { provider = tmux },
    diff_opts = { layout = "unified" },
  },
  init = function()
    diff_colors()
    vim.api.nvim_create_autocmd("ColorScheme", { callback = diff_colors })
  end,
  keys = {
    { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
  },
}
