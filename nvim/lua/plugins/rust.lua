-- Keep rust-analyzer from taking over the laptop in big workspaces.
return {
  "mrcjkb/rustaceanvim",
  init = function()
    -- By default it runs `cargo build` for every binary as soon as a project opens, to prepare the debugger. Off:
    -- <leader>dr builds when you actually debug. Set here because LazyVim overwrites opts.dap.
    vim.g.rustaceanvim = { dap = { autoload_configurations = false } }
  end,
  opts = {
    server = {
      default_settings = {
        ["rust-analyzer"] = {
          -- clippy and build scripts use 4 of the 12 threads; cargo in a terminal still uses all of them
          cargo = { extraEnv = { CARGO_BUILD_JOBS = "4" } },
          check = { extraEnv = { CARGO_BUILD_JOBS = "4" } },
        },
      },
    },
  },
}
