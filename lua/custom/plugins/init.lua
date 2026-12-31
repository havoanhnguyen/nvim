-- You can add your own plugins here or in other files in this directory!
--  I promise not to create any merge conflicts in this directory :)
--
-- See the kickstart.nvim README for more information

---@module 'lazy'
---@type LazySpec
return {
  {
    'akinsho/bufferline.nvim',
    version = '*',
    dependencies = 'nvim-tree/nvim-web-devicons',
    event = 'VimEnter',
    opts = {
      options = {
        diagnostics = 'nvim_lsp',
        offsets = {
          { filetype = 'neo-tree', text = 'File Explorer', highlight = 'Directory', separator = true },
        },
        show_close_icon = false,
        separator_style = 'slant',
        custom_filter = function(buf)
          if vim.bo[buf].buftype ~= '' then return false end
          if vim.api.nvim_buf_get_name(buf) == '' and vim.api.nvim_buf_line_count(buf) <= 1 then
            local lines = vim.api.nvim_buf_get_lines(buf, 0, 1, false)
            if #lines == 0 or lines[1] == '' then return false end
          end
          return true
        end,
      },
    },
    keys = {
      { '<S-h>', '<cmd>BufferLineCyclePrev<cr>', desc = 'Prev buffer' },
      { '<S-l>', '<cmd>BufferLineCycleNext<cr>', desc = 'Next buffer' },
      { '<leader>bp', '<cmd>BufferLineTogglePin<cr>', desc = '[B]uffer [P]in' },
      { '<leader>bx', '<cmd>BufferLineCloseOthers<cr>', desc = '[B]uffer close others' },
      { '<leader>bd', function() require('mini.bufremove').delete() end, desc = '[B]uffer [D]elete' },
    },
  },
}
