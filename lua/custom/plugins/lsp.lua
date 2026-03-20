return {
  {
    'neovim/nvim-lspconfig',
    config = function()
      vim.lsp.config('gopls', {
        settings = {
          gopls = {
            analyses = {
              unusedparams = true,
              shadow = true,
            },
            staticcheck = true,
          },
        },
      })
      vim.lsp.enable('gopls')
    end,
  },
}
