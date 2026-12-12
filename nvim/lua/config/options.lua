-- Options are automatically loaded before lazy.nvim startup.
require("config.remote_clipboard").setup()

vim.opt.relativenumber = false
vim.opt.listchars:remove("trail") -- no "-" drawn for spaces at the end of a line, such as a new line's indent
vim.g.autoformat = false

-- Python: basedpyright (a faster, stricter pyright fork) for completion, go-to-definition and type checks; ruff lints and formats.
vim.g.lazyvim_python_lsp = "basedpyright"

-- Prettier only formats projects that have their own Prettier config, so it never reformats a repo to its own defaults.
vim.g.lazyvim_prettier_needs_config = true
