local tools = require('work.tools')
if not tools.available('nvim-dap') then return end
local dap = require('dap')
local bind = tools.bind
bind('db', dap.toggle_breakpoint, 'Toggle breakpoint')
bind('dc', dap.continue, 'Start or continue debugging')
bind('di', dap.step_into, 'Step into')
bind('do', dap.step_over, 'Step over')
bind('du', dap.step_out, 'Step out')
bind('dq', dap.terminate, 'Stop debugging')
if tools.available('nvim-dap-ui') and tools.available('nvim-nio') then
  local ui = require('dapui')
  ui.setup({})
  dap.listeners.after.event_initialized.work = function() ui.open() end
  dap.listeners.before.event_terminated.work = function() ui.close() end
  dap.listeners.before.event_exited.work = function() ui.close() end
  bind('dv', ui.toggle, 'Toggle debugger panes')
end

-- Rustaceanvim discovers CodeLLDB and builds launch targets from Cargo.
local js = {
  type = 'server', host = '127.0.0.1', port = '${port}',
  executable = { command = 'js-debug-adapter', args = { '${port}', '127.0.0.1' } },
}
for _, name in ipairs({ 'pwa-node', 'pwa-chrome', 'node', 'chrome' }) do dap.adapters[name] = js end
for _, ft in ipairs({ 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' }) do
  dap.configurations[ft] = {
    { type = 'pwa-node', request = 'launch', name = 'Node: current file',
      program = '${file}', cwd = '${workspaceFolder}', sourceMaps = true },
    { type = 'pwa-node', request = 'attach', name = 'Node: attach to process',
      processId = require('dap.utils').pick_process, cwd = '${workspaceFolder}' },
    { type = 'pwa-chrome', request = 'launch', name = 'Browser: local development server',
      url = function() return vim.fn.input('URL: ', 'http://localhost:5173') end,
      webRoot = '${workspaceFolder}', sourceMaps = true },
  }
end
