-- Metals is not managed by Mason; nvim-metals installs it through coursier (`cs`) on first use.
return {
  {
    'scalameta/nvim-metals',
    dependencies = { 'nvim-lua/plenary.nvim', 'mfussenegger/nvim-dap' },
    ft = { 'scala', 'sbt' },
    opts = function()
      local metals_config = require('metals').bare_config()
      metals_config.settings = {
        showImplicitArguments = true,
        showInferredType = true,
        excludedPackages = { 'akka.actor.typed.javadsl', 'com.github.swagger.akka.javadsl' },
      }
      metals_config.init_options.statusBarProvider = 'off'
      -- nvim-metals starts its own client, so it misses blink's global vim.lsp.config('*') capabilities.
      metals_config.capabilities = require('blink.cmp').get_lsp_capabilities()
      metals_config.on_attach = function(_, bufnr)
        require('metals').setup_dap()
        local map = function(keys, func, desc) vim.keymap.set('n', keys, func, { buffer = bufnr, desc = 'Metals: ' .. desc }) end
        map('<leader>mc', function() require('telescope').extensions.metals.commands() end, '[C]ommands')
        map('<leader>mi', '<cmd>MetalsImportBuild<cr>', '[I]mport build')
        map('<leader>mo', '<cmd>MetalsOrganizeImports<cr>', '[O]rganize imports')
        map('<leader>mw', function() require('metals').hover_worksheet() end, 'Hover [W]orksheet')
      end
      return metals_config
    end,
    config = function(self, metals_config)
      local dap = require 'dap'
      dap.configurations.scala = {
        { type = 'scala', request = 'launch', name = 'Run or test file', metals = { runType = 'runOrTestFile' } },
        { type = 'scala', request = 'launch', name = 'Test target', metals = { runType = 'testTarget' } },
      }

      vim.api.nvim_create_autocmd('FileType', {
        pattern = self.ft,
        group = vim.api.nvim_create_augroup('nvim-metals', { clear = true }),
        callback = function() require('metals').initialize_or_attach(metals_config) end,
      })
    end,
  },
}
