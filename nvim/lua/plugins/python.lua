-- basedpyright defaults to its strictest "recommended" mode, which flags every unannotated class constant.
-- "standard" matches pyright's normal checks: real type errors, bad imports, wrong calls.
return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      basedpyright = {
        settings = {
          basedpyright = {
            analysis = { typeCheckingMode = "standard" },
          },
        },
      },
    },
  },
}
