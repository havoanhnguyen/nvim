return {
  {
    'nvim-neotest/neotest',
    dependencies = {
      'nvim-neotest/nvim-nio',
      'nvim-lua/plenary.nvim',
      'nvim-treesitter/nvim-treesitter',
      { 'fredrikaverpil/neotest-golang', version = '*' },
      'nvim-neotest/neotest-jest',
      'marilari88/neotest-vitest',
    },
    keys = {
      { '<leader>rr', function() require('neotest').run.run() end, desc = '[R]un nearest test' },
      { '<leader>rf', function() require('neotest').run.run(vim.fn.expand '%') end, desc = 'Run [F]ile' },
      { '<leader>ra', function() require('neotest').run.run(vim.uv.cwd()) end, desc = 'Run [A]ll tests' },
      { '<leader>rd', function() require('neotest').run.run { strategy = 'dap' } end, desc = '[D]ebug nearest test' },
      { '<leader>rl', function() require('neotest').run.run_last() end, desc = 'Run [L]ast' },
      { '<leader>rs', function() require('neotest').summary.toggle() end, desc = 'Toggle [S]ummary' },
      { '<leader>ro', function() require('neotest').output.open { enter = true, auto_close = true } end, desc = 'Show [O]utput' },
      { '<leader>rS', function() require('neotest').run.stop() end, desc = '[S]top' },
    },
    config = function()
      require('neotest').setup {
        adapters = {
          require 'neotest-golang' {},
          require 'neotest-jest' {},
          require 'neotest-vitest' {},
        },
      }
    end,
  },
}
