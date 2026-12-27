local M = {
  parsers = { 'rust', 'toml', 'javascript', 'typescript', 'tsx', 'html', 'css', 'json', 'jsdoc' },
  packages = { 'vtsls', 'eslint-lsp', 'codelldb', 'js-debug-adapter' },
}

local plugs = vim.g.plugs
function M.available(name)
  return plugs[name] ~= nil and vim.fn.isdirectory(plugs[name].dir .. '/lua') == 1
end

function M.setup()
  if M.available('mason.nvim') then
    require('mason').setup()
    if M.available('mason-tool-installer.nvim') then
      require('mason-tool-installer').setup({
        ensure_installed = M.packages, run_on_start = false, auto_update = false,
      })
    end
  end
end

function M.bind(keys, action, description)
  vim.keymap.set('n', '<leader>' .. keys, action, { desc = description })
end

return M
