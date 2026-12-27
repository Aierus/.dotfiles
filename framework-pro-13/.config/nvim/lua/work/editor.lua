local tools = require('work.tools')
local bind, available = tools.bind, tools.available

bind('rn', vim.lsp.buf.rename, 'Rename symbol')
bind('ca', vim.lsp.buf.code_action, 'Code actions')
bind('ih', function()
  local scope = { bufnr = vim.api.nvim_get_current_buf() }
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(scope), scope)
end, 'Toggle inlay hints')

if available('nvim-treesitter') then
  require('nvim-treesitter').setup({})
  local objects = available('nvim-treesitter-textobjects')
  if objects then
    require('nvim-treesitter-textobjects').setup({ select = { lookahead = true } })
  end
  vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'rust', 'toml', 'javascript', 'javascriptreact', 'typescript', 'typescriptreact',
                'html', 'css', 'json' },
    callback = function(ev)
      if not vim.treesitter.get_parser(ev.buf, nil, { error = false }) then return end
      vim.treesitter.start(ev.buf)
      local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
      if vim.treesitter.query.get(lang, 'indents') then
        vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
      if objects and vim.treesitter.query.get(lang, 'textobjects') then
        for keys, query in pairs({ af = '@function.outer', ['if'] = '@function.inner',
                                   ac = '@class.outer', ic = '@class.inner' }) do
          vim.keymap.set({ 'x', 'o' }, keys, function()
            require('nvim-treesitter-textobjects.select').select_textobject(query, 'textobjects')
          end, { buffer = ev.buf, desc = 'Select ' .. query })
        end
      end
    end,
  })
end
if available('nvim-treesitter-context') then
  require('treesitter-context').setup({ max_lines = 3, min_window_height = 15 })
end
if available('nvim-ts-autotag') then require('nvim-ts-autotag').setup({}) end

if available('telescope.nvim') and available('plenary.nvim') then
  require('telescope').setup({})
  local picker = require('telescope.builtin')
  bind('ff', picker.find_files, 'Find files')
  bind('fg', picker.live_grep, 'Search project text')
  bind('fs', picker.lsp_document_symbols, 'Document symbols')
  bind('fr', picker.lsp_references, 'References')
  bind('fd', picker.diagnostics, 'Search diagnostics')
end
if available('gitsigns.nvim') then
  local git = require('gitsigns')
  git.setup({})
  bind('gb', git.toggle_current_line_blame, 'Toggle Git blame')
  bind('gp', git.preview_hunk, 'Preview Git hunk')
  bind('gs', git.stage_hunk, 'Stage Git hunk')
end
if available('trouble.nvim') then
  require('trouble').setup({})
  bind('xx', '<cmd>Trouble diagnostics toggle<CR>', 'Toggle diagnostics')
end
if available('which-key.nvim') then
  local wk = require('which-key')
  wk.setup({ delay = 400 })
  wk.add({
    { '<leader>f', group = 'Find / format' }, { '<leader>d', group = 'Debug' },
    { '<leader>t', group = 'Tests' }, { '<leader>r', group = 'Rust / rename' },
  })
end
