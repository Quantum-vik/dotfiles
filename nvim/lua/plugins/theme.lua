-- Neovim looks like VS Code's "Hyper" theme (One Dark Pro's vivid colours on black), whatever the Omarchy theme is.
-- The font is the terminal's; `mvim` (~/dotfiles/linux/shell/aliases.zsh) opens Neovim in the Minecraft font.
-- This file replaced a link to the active Omarchy theme; to follow Omarchy again:
--   ln -sf ../../../../.local/state/omarchy/current/theme/neovim.lua ~/.config/nvim/lua/plugins/theme.lua
-- Previous theme: catppuccin/nvim with colorscheme "catppuccin-macchiato".
return {
  {
    "olimorris/onedarkpro.nvim",
    priority = 1000,
    init = function()
      vim.opt.guicursor:append("a:Cursor") -- let the theme colour the cursor
      vim.lsp.semantic_tokens.enable(false) -- Hyper colours by syntax only, not by the language server
      -- plugin/after/transparency.lua clears CursorLine at startup; VS Code shows the current line
      vim.api.nvim_create_autocmd("VimEnter", {
        callback = function()
          vim.api.nvim_set_hl(0, "CursorLine", { bg = "#1c1f26" })
          vim.api.nvim_set_hl(0, "NeoTreeCursorLine", { bg = "#2c313a", bold = true }) -- the open file in the file tree
        end,
      })
    end,
    opts = {
      colors = {
        onedark_vivid = {
          bg = "#000000", fg = "#aab1c0", blue = "#52adf2", orange = "#d8985f",
          comment = "#5c6370", line_number = "#495162",
        },
      },
      options = { cursorline = true },
      highlights = {
        Cursor = { bg = "#14fa50", fg = "#000000" },
        Visual = { bg = "#363a44" },
        CursorLineNr = { fg = "#ffffff" },
        SnacksIndent = { fg = "#23272e" },
        SnacksIndentScope = { fg = "#3b4048" },
        LspReferenceText = { bg = "#272b33" },
        LspReferenceRead = { bg = "#272b33" },
        LspReferenceWrite = { bg = "#272b33" },
        -- Rust: i32, bool, str are purple; String stays yellow; punctuation and & are grey
        ["@type.builtin.rust"] = { fg = "${purple}" },
        ["@operator.rust"] = { fg = "${fg}" },
        ["@operator.python"] = { fg = "${fg}" },
        ["@odp.punctuation_token_bracket.rust"] = { fg = "#da70d6" }, -- println!( )
        -- bracket pair colours, as VS Code draws them
        RainbowDelimiterYellow = { fg = "#ffd700" },
        RainbowDelimiterViolet = { fg = "#da70d6" },
        RainbowDelimiterBlue = { fg = "#179fff" },
      },
    },
  },
  {
    "HiPhish/rainbow-delimiters.nvim",
    event = "LazyFile",
    init = function()
      vim.g.rainbow_delimiters = {
        highlight = { "RainbowDelimiterYellow", "RainbowDelimiterViolet", "RainbowDelimiterBlue" },
      }
    end,
  },
  { "LazyVim/LazyVim", opts = { colorscheme = "onedark_vivid" } },
}
