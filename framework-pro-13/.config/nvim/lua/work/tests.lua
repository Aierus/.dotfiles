local tools = require('work.tools')
for _, name in ipairs({ 'neotest', 'nvim-nio', 'plenary.nvim', 'nvim-treesitter' }) do
  if not tools.available(name) then return end
end
local test = require('neotest')
local adapters = {}
if tools.available('rustaceanvim') then table.insert(adapters, require('rustaceanvim.neotest')) end
if tools.available('neotest-vitest') then table.insert(adapters, require('neotest-vitest')) end
if tools.available('neotest-jest') then table.insert(adapters, require('neotest-jest')({})) end
if #adapters == 0 then return end
test.setup({ adapters = adapters })
tools.bind('tt', function() test.run.run() end, 'Run nearest test')
tools.bind('tf', function() test.run.run(vim.fn.expand('%:p')) end, 'Run file tests')
tools.bind('ta', function() test.run.run(vim.fn.getcwd()) end, 'Run project tests')
tools.bind('td', function() test.run.run({ strategy = 'dap' }) end, 'Debug nearest test')
tools.bind('ts', function() test.summary.toggle() end, 'Toggle test summary')
tools.bind('to', function() test.output.open({ enter = true }) end, 'Test output')
