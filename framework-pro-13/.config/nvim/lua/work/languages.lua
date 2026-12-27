local rust_settings = {
  ["rust-analyzer"] = {
    cargo = { features = "all" },
    checkOnSave = true,
    check = { command = "clippy" },

    inlayHints = {
      bindingModeHints = { enable = true },
      chainingHints = { enable = true },
      closingBraceHints = { enable = true },
      closureReturnTypeHints = { enable = "always" },
      lifetimeElisionHints = {
        enable = "always",
        useParameterNames = true,
      },
      parameterHints = { enable = true },
      typeHints = { enable = true },
    },
  },
}

local function hints(_, buf)
  vim.lsp.inlay_hint.enable(true, { bufnr = buf })
end

local function setup(capabilities)
  local available = require('work.tools').available
  if available('rustaceanvim') then
    -- The plugin starts rust-analyzer itself, including the workspace root lookup.
    vim.g.rustaceanvim = {
      server = { capabilities = capabilities, on_attach = hints, default_settings = rust_settings },
    }
    vim.api.nvim_create_autocmd('FileType', {
      pattern = 'rust',
      callback = function(ev)
        for key, command in pairs({ rr = 'runnables', rd = 'debuggables', rm = 'expandMacro' }) do
          vim.keymap.set('n', '<leader>' .. key, '<cmd>RustLsp ' .. command .. '<CR>',
            { buffer = ev.buf, desc = 'Rust ' .. command })
        end
      end,
    })
  elseif vim.fn.executable('rust-analyzer') == 1 then
    vim.lsp.config('rust_analyzer', {
      cmd = { 'rust-analyzer' }, filetypes = { 'rust' }, root_markers = { 'Cargo.toml' },
      capabilities = capabilities, on_attach = hints, settings = rust_settings,
    })
    vim.lsp.enable('rust_analyzer')
  end

  if available('crates.nvim') then
    require('crates').setup({ completion = { cmp = { enabled = true } } })
    if available('nvim-cmp') then
      require('cmp').setup.filetype('toml', { sources = { { name = 'crates' }, { name = 'buffer' } } })
    end
  end

  local ts_hints = {
    includeInlayParameterNameHints = 'all',
    includeInlayParameterNameHintsWhenArgumentMatchesName = false,
    includeInlayFunctionParameterTypeHints = true,
    includeInlayVariableTypeHints = true,
    includeInlayPropertyDeclarationTypeHints = true,
    includeInlayFunctionLikeReturnTypeHints = true,
    includeInlayEnumMemberValueHints = true,
  }
  local prefs = { includeCompletionsForModuleExports = true, includeCompletionsForImportStatements = true }
  if vim.fn.executable('vtsls') == 1 and available('nvim-lspconfig') then
    local config = {
      inlayHints = {
        parameterNames = { enabled = 'literals' }, parameterTypes = { enabled = true },
        variableTypes = { enabled = true }, functionLikeReturnTypes = { enabled = true },
      },
    }
    vim.lsp.config('vtsls', {
      capabilities = capabilities,
      settings = {
        vtsls = { autoUseWorkspaceTsdk = true },
        typescript = config, javascript = vim.deepcopy(config),
      },
    })
    vim.lsp.enable('vtsls')
  elseif vim.fn.executable('typescript-language-server') == 1 then
    vim.lsp.config('ts_ls', {
      capabilities = capabilities, cmd = { 'typescript-language-server', '--stdio' },
      filetypes = { 'typescript', 'typescriptreact', 'javascript', 'javascriptreact' },
      root_markers = { 'tsconfig.json', 'jsconfig.json', 'package.json' },
      init_options = { hostInfo = 'neovim', preferences = prefs },
      settings = { typescript = { inlayHints = ts_hints }, javascript = { inlayHints = vim.deepcopy(ts_hints) } },
    })
    vim.lsp.enable('ts_ls')
  end
  if available('nvim-lspconfig') and vim.fn.executable('vscode-eslint-language-server') == 1 then
    vim.lsp.config('eslint', { capabilities = capabilities })
    vim.lsp.enable('eslint')
    vim.api.nvim_create_autocmd('LspAttach', {
      callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client.name == 'eslint' then
          vim.keymap.set('n', '<leader>ef', '<cmd>LspEslintFixAll<CR>',
            { buffer = ev.buf, desc = 'Fix ESLint issues' })
        end
      end,
    })
  end
end

return { setup = setup }
