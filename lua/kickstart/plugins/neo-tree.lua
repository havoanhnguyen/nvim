-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim

-- Collapse all expanded directories in the tree.
local function collapse_all(state)
  local renderer = require 'neo-tree.ui.renderer'
  for _, node in pairs(state.tree.nodes.by_id) do
    if node.type == 'directory' then
      node:collapse()
    end
  end
  renderer.redraw(state)
end

-- Scan immediate subdirectories for nested git repos and populate git_status_lookup.
-- Needed when the tree root is not itself a git repo (e.g. a multi-repo workspace).
local function scan_nested_git_repos(state)
  local root = state.path
  if not root or vim.fn.isdirectory(root) == 0 then return end

  -- Root is already a git repo — neo-tree handles this natively.
  local native = vim.fn.trim(
    vim.fn.system('git -C ' .. vim.fn.shellescape(root) .. ' rev-parse --show-toplevel 2>/dev/null')
  )
  if native ~= '' then return end

  state.git_status_lookup = state.git_status_lookup or {}
  local changed = false

  local ok, entries = pcall(vim.fn.readdir, root)
  if not ok then return end

  for _, name in ipairs(entries) do
    local subdir = root .. '/' .. name
    if vim.fn.isdirectory(subdir) == 1 then
      local git_root = vim.fn.trim(
        vim.fn.system('git -C ' .. vim.fn.shellescape(subdir) .. ' rev-parse --show-toplevel 2>/dev/null')
      )
      if git_root ~= '' then
        local lines = vim.fn.systemlist(
          'git -C ' .. vim.fn.shellescape(git_root) .. ' status --porcelain 2>/dev/null'
        )
        if #lines > 0 then
          -- Mark the top-level folder itself so the collapsed indicator shows.
          state.git_status_lookup[subdir] = ' M'
          changed = true
          for _, line in ipairs(lines) do
            if #line >= 4 then
              local xy = line:sub(1, 2)
              local path_part = line:sub(4)
              -- Renames are "old -> new"; take the destination.
              local dest = path_part:match('.+ %-> (.+)') or path_part
              dest = vim.fn.trim(dest):gsub('^"', ''):gsub('"$', '')
              state.git_status_lookup[git_root .. '/' .. dest] = xy
            end
          end
        end
      end
    end
  end

  if changed then
    require('neo-tree.ui.renderer').redraw(state)
  end
end

-- Copy various forms of a node's path/name to the system clipboard.
-- Canonical neo-tree wiki recipe: one key opens a picker so you choose what to copy.
local function copy_path(state)
  local node = state.tree:get_node()
  local filepath = node:get_id()
  local filename = node.name
  local modify = vim.fn.fnamemodify

  local vals = {
    ['BASENAME'] = modify(filename, ':r'),
    ['EXTENSION'] = modify(filename, ':e'),
    ['FILENAME'] = filename,
    ['PATH (CWD)'] = modify(filepath, ':.'),
    ['PATH (HOME)'] = modify(filepath, ':~'),
    ['PATH'] = filepath,
    ['URI'] = vim.uri_from_fname(filepath),
  }

  local options = vim.tbl_filter(function(val)
    return vals[val] ~= ''
  end, vim.tbl_keys(vals))
  if vim.tbl_isempty(options) then
    vim.notify('No values to copy', vim.log.levels.WARN)
    return
  end
  table.sort(options)
  vim.ui.select(options, {
    prompt = 'Choose to copy to clipboard:',
    format_item = function(item)
      return ('%s: %s'):format(item, vals[item])
    end,
  }, function(choice)
    local result = vals[choice]
    if result then
      vim.notify(('Copied: `%s`'):format(result))
      vim.fn.setreg('+', result)
    end
  end)
end

---@module 'lazy'
---@type LazySpec
return {
  'nvim-neo-tree/neo-tree.nvim',
  version = '*',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-tree/nvim-web-devicons', -- not strictly required, but recommended
    'MunifTanjim/nui.nvim',
  },
  lazy = false,
  keys = {
    { '\\', ':Neotree reveal<CR>', desc = 'NeoTree reveal', silent = true },
  },
  ---@module 'neo-tree'
  ---@type neotree.Config
  opts = {
    sources = { 'filesystem', 'buffers', 'git_status' },
    enable_git_status = true,
    git_status_async = true,
    event_handlers = {
      {
        event = 'neo_tree_window_after_open',
        handler = function(args)
          if args and args.source_name ~= 'filesystem' then return end
          vim.defer_fn(function()
            local ok, manager = pcall(require, 'neo-tree.sources.manager')
            if not ok then return end
            local s = manager.get_state 'filesystem'
            if s then scan_nested_git_repos(s) end
          end, 100)
        end,
      },
    },
    default_component_configs = {
      git_status = {
        symbols = {
          added     = '✚',
          modified  = '',
          deleted   = '✖',
          renamed   = '󰁕',
          untracked = '',
          ignored   = '',
          unstaged  = '󰄱',
          staged    = '',
          conflict  = '',
        },
      },
    },
    window = {
      mappings = {
        ['Y'] = copy_path,
        ['W'] = collapse_all,
      },
    },
    filesystem = {
      follow_current_file = {
        enabled = true,
        leave_dirs_open = true,
      },
      use_libuv_file_watcher = false,
      filtered_items = {
        visible = true,
        hide_dotfiles = false,
        hide_gitignored = false,
      },
      window = {
        mappings = {
          ['\\'] = 'close_window',
        },
      },
    },
  },
}
