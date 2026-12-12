-- GitLens-style blame: who last changed the current line, when, and in which commit, in grey at the end of the line.

-- gitsigns hides the blame in insert mode and has no option for it. VS Code always shows it, so find the plugin's local
-- insert_mode() check and make it always false. If gitsigns changes, nothing is found and the blame hides again.
local function show_in_insert_mode()
  local blame = require("gitsigns.current_line_blame")
  local function patch(fn, depth)
    for i = 1, 60 do
      local name, value = debug.getupvalue(fn, i)
      if not name then return end
      if name == "insert_mode" then
        debug.setupvalue(fn, i, function() return false end)
        return true
      end
      if type(value) == "function" and depth < 4 and patch(value, depth + 1) then return true end
    end
  end
  if patch(blame.update, 1) then
    vim.api.nvim_create_autocmd("InsertEnter", {
      group = vim.api.nvim_create_augroup("blame_in_insert", { clear = true }),
      callback = function(ev) blame.update(ev.buf) end,
    })
  end
end

return {
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      current_line_blame = true,
      current_line_blame_opts = { delay = 300, ignore_whitespace = true },
      current_line_blame_formatter = "      <author>, <author_time:%R> • <summary>",
      current_line_blame_formatter_nc = "      You • Uncommitted changes",
    },
    config = function(_, opts)
      require("gitsigns").setup(opts)
      pcall(show_in_insert_mode)
    end,
    keys = {
      { "<leader>uB", "<cmd>Gitsigns toggle_current_line_blame<cr>", desc = "Toggle Line Blame (GitLens)" },
    },
  },
  -- lazygit fills all of Neovim instead of a floating box: long branch names and diffs need the width (0 = full size)
  { "folke/snacks.nvim", opts = { lazygit = { win = { width = 0, height = 0 } } } },
}
