local tools = require('work.tools')
local installed = tools.available('nvim-tree.lua')

if installed then
  vim.g.loaded_netrw = 1
  vim.g.loaded_netrwPlugin = 1
  require('nvim-tree').setup({
    on_attach = function(buf)
      local api = require('nvim-tree.api')
      api.map.on_attach.default(buf)

      -- Let the press focus the sidebar and position the cursor first.
      vim.keymap.set('n', '<LeftRelease>', function()
        local mouse = vim.fn.getmousepos()
        if mouse.winid ~= vim.api.nvim_get_current_win() or mouse.line ~= vim.fn.line('.') then return end
        local node = api.tree.get_node_under_cursor()
        if node and node.type == 'directory' then api.node.open.edit(node) end
      end, { buffer = buf, desc = 'Toggle folder on click' })
      vim.keymap.set('n', '<2-LeftMouse>', function()
        local node = api.tree.get_node_under_cursor()
        if node and node.type ~= 'directory' then api.node.open.edit(node) end
      end, { buffer = buf, desc = 'Open file on double-click' })
    end,
    view = { side = 'left', width = 30 },
    update_focused_file = { enable = true },
    renderer = { indent_markers = { enable = true }, highlight_git = 'name' },
    filters = { dotfiles = false, custom = { '^\\.git$' } },
    actions = { open_file = { quit_on_open = false } },
  })
  tools.bind('fe', '<cmd>NvimTreeFindFile<CR>', 'Reveal current file in explorer')
end

-- Keep directory browsing available before the first PlugInstall.
local toggle = installed and '<cmd>NvimTreeFindFileToggle<CR>' or '<cmd>Lexplore<CR>'
for _, key in ipairs({ '<C-b>', '<C-n>' }) do
  vim.keymap.set('n', key, toggle, { desc = 'Toggle file explorer' })
end
