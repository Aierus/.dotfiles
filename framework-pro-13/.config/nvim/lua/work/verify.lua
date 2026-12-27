local function check()
  local tools = require('work.tools')
  for _, cmd in ipairs({ 'vtsls', 'vscode-eslint-language-server', 'codelldb', 'js-debug-adapter',
                         'prettier', 'rust-analyzer', 'cargo', 'cargo-clippy', 'rustfmt', 'rg' }) do
    assert(vim.fn.executable(cmd) == 1, 'Missing executable: ' .. cmd)
  end
  for _, lang in ipairs(tools.parsers) do
    local ok, err = vim.treesitter.language.add(lang)
    assert(ok, err or 'Missing parser: ' .. lang)
    vim.treesitter.query.get(lang, 'highlights')
  end
  for _, mod in ipairs({ 'conform', 'telescope', 'gitsigns', 'which-key', 'trouble', 'crates',
                         'rustaceanvim.neotest', 'neotest', 'neotest-jest', 'neotest-vitest',
                         'dap', 'dapui', 'nvim-ts-autotag', 'treesitter-context' }) do
    require(mod)
  end
  assert(vim.lsp.is_enabled('vtsls') and not vim.lsp.is_enabled('ts_ls'), 'Check TypeScript servers')
  assert(vim.lsp.is_enabled('eslint'), 'ESLint server disabled')
  assert(vim.g.rustaceanvim and not vim.lsp.is_enabled('rust_analyzer'), 'Check Rust server ownership')
  for _, keys in ipairs({ 'ff', 'fg', 'fs', 'gb', 'xx', 'fm', 'tt', 'tf', 'db', 'dc', 'ih' }) do
    assert(vim.fn.maparg(',' .. keys, 'n') ~= '', 'Missing mapping: ,' .. keys)
  end
end

-- Exercise actual buffers only in the installer's temporary project.
local function project()
  local function ready(pattern)
    assert(vim.wait(20000, function()
      for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
        if client.initialized and client.name:match(pattern) then return true end
      end
    end, 100), 'No ' .. pattern .. ' client attached to ' .. vim.bo.filetype)
  end
  local function sample(path, before, after, server)
    vim.cmd.edit(path)
    ready(server)
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { before })
    vim.cmd.write()
    assert(vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] == after, 'Format-on-save failed for ' .. path)
  end
  sample('example.ts', 'const message="hello"', "const message = 'hello';", 'vtsls')
  sample('src/main.rs', 'fn main(){}', 'fn main() {}', 'rust')
end

return { check = check, project = project }
