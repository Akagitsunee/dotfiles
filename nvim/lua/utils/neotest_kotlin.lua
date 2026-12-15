-- neotest adapter for JUnit tests in Kotlin, built and run by kotlin-lsp (Maven and Gradle).
local kotlin = require 'utils.kotlin'
local lib = require 'neotest.lib'
local nio = require 'nio'
local project = require 'utils.jvm_project'

---@class neotest.Adapter
local M = { name = 'neotest-kotlin' }

local SKIPPED_DIRS = { target = true, build = true, node_modules = true }

local QUERY = [[
  (class_declaration (type_identifier) @namespace.name) @namespace.definition

  (function_declaration
    (modifiers
      (annotation [
        (user_type (type_identifier) @annotation)
        (constructor_invocation (user_type (type_identifier) @annotation))
      ]))
    (simple_identifier) @test.name
    (#any-of? @annotation "Test" "ParameterizedTest" "RepeatedTest" "TestFactory" "TestTemplate")) @test.definition
]]

function M.root(dir)
  return project.root(dir)
end

function M.filter_dir(name)
  return not SKIPPED_DIRS[name] and name:sub(1, 1) ~= '.'
end

function M.is_test_file(path)
  return path:find '/src/%a*[Tt]est/.*%.kt$' ~= nil
end

-- ============================================================================
-- Discovery: positions carry the server's test ids, as in pkg.Class$Nested#method.
-- Two modules can have the same class, so the position id has the path too.
-- ============================================================================

---@param node TSNode
---@param type string
---@return TSNode?
local function child_of_type(node, type)
  for child in node:iter_children() do
    if child:type() == type then
      return child
    end
  end
end

function M.build_position(path, source, nodes)
  local kind = nodes['test.name'] and 'test' or 'namespace'
  local definition = nodes[kind .. '.definition']
  local function text(node)
    return (vim.treesitter.get_node_text(node, source):gsub('`', ''))
  end
  if kind == 'namespace' and not text(definition):find '@%a*Test' then
    return
  end

  local classes = {}
  local node = definition ---@type TSNode?
  while node do
    if node:type() == 'class_declaration' then
      table.insert(classes, 1, text(child_of_type(node, 'type_identifier')))
    end
    node = node:parent()
  end
  local id = table.concat(classes, '$')
  local package = child_of_type(definition:tree():root(), 'package_header')
  if package then
    id = text(package:named_child(0)) .. '.' .. id
  end

  local name = text(nodes[kind .. '.name'])
  return {
    type = kind,
    path = path,
    name = name,
    range = { definition:range() },
    test_id = kind == 'test' and id .. '#' .. name or id,
  }
end

function M.position_id(position)
  return position.test_id and position.path .. '::' .. position.test_id or position.path
end

function M.discover_positions(path)
  return lib.treesitter.parse_positions(path, QUERY, {
    nested_tests = false,
    -- Strings, because neotest parses in a subprocess.
    build_position = "require('utils.neotest_kotlin').build_position",
    position_id = "require('utils.neotest_kotlin').position_id",
  })
end

-- ============================================================================
-- Running
-- ============================================================================

---@param tree neotest.Tree
---@return string[]
local function test_ids(tree)
  if tree:data().test_id then
    return { tree:data().test_id }
  end
  local ids = {}
  for _, node in tree:iter_nodes() do
    local data = node:data()
    if data.type == 'namespace' and node:parent():data().type == 'file' then
      ids[#ids + 1] = data.test_id
    end
  end
  return ids
end

---@async
---@param client vim.lsp.Client
---@param ids string[]
---@return table[] one launch per test framework
local function resolve_launches(client, ids)
  local done = nio.control.future()
  kotlin.execute(client, 'intellij.jvm.resolveTestLaunch', { testIds = ids }, function(err, launches)
    if err then
      done.set_error(err.message)
    else
      done.set(launches)
    end
  end)
  return done.wait()
end

-- Two builds of one project at the same time overwrite each other's output.
local build_lock = nio.control.semaphore(1)

---@param config dap.Configuration
---@return neotest.Strategy
local function launch(config)
  return function(spec, context)
    build_lock.acquire()
    local process = require 'neotest.client.strategies.dap'({ strategy = config, cwd = spec.cwd }, context)
    local wait_for_result = process.result
    process.result = function()
      local code = wait_for_result()
      build_lock.release()
      return code
    end
    return process
  end
end

function M.build_spec(args)
  local client = kotlin.client(args.tree:data().path)
  if not client then
    error('kotlin-lsp runs the tests: open a Kotlin file of this project first', 0)
  end
  -- Any file of the module tells the server what to build.
  local file
  for _, position in args.tree:iter() do
    file = file or (position.type ~= 'dir' and position.path)
  end
  local specs = {}
  for _, test in ipairs(resolve_launches(client, test_ids(args.tree))) do
    local config = kotlin.launch_config(file, {
      -- nvim-dap restarts a running session of the same name instead of starting another.
      name = 'Kotlin tests in ' .. vim.fs.basename(project.module(file)),
      noDebug = args.strategy ~= 'dap',
      mainClass = test.mainClass,
      args = test.args,
      additionalClassPaths = vim.list_extend(test.runtimeClasspath, test.runtimeModulePath),
    })
    specs[#specs + 1] = { cwd = project.module(file), strategy = launch(config) }
  end
  if #specs == 0 then
    error('kotlin-lsp found no tests to run here', 0)
  end
  return specs
end

-- ============================================================================
-- Results: JUnitStarter reports as TeamCity messages, ##teamcity[testFailed key='value' ...]
-- ============================================================================

local ESCAPES = { n = '\n', r = '\r', ['['] = '[', [']'] = ']' }

---@param attributes string
---@return table<string, string>
local function parse_attributes(attributes)
  local values = {}
  attributes = attributes:gsub('||', '\1'):gsub("|'", '\2')
  for key, value in attributes:gmatch "(%w+)='([^']*)'" do
    values[key] = value:gsub('|(.)', ESCAPES):gsub('\1', '|'):gsub('\2', "'")
  end
  return values
end

---@param failure table<string, string>
---@param path string
---@return neotest.Error
local function to_error(failure, path)
  local message = vim.trim(failure.message or '')
  if failure.expected then
    message = ('%s\nexpected: %s\n but was: %s'):format(message, failure.expected, failure.actual)
  end
  local frame = vim.pesc('(' .. vim.fs.basename(path) .. ':') .. '(%d+)%)'
  local line = (failure.details or ''):match(frame)
  return { message = message, line = line and tonumber(line) - 1 }
end

function M.results(_, result, tree)
  local results = {} ---@type table<string, neotest.Result>
  local id_of_test = {} ---@type table<string, string>
  for _, position in tree:iter() do
    if position.test_id then
      id_of_test[position.test_id] = position.id
    end
  end
  local test_of_node = {} ---@type table<string, string>
  local log = {}

  for _, line in ipairs(vim.split(lib.files.read(result.output), '\n')) do
    local event, attributes = line:match '^##teamcity%[(%w+) ?(.*)%]%s*$'
    if not event then
      log[#log + 1] = line
    else
      local values = parse_attributes(attributes)
      local class, method = (values.locationHint or ''):match '^java:test://(.-)/(.+)$'
      if class then
        test_of_node[values.nodeId] = id_of_test[class .. '#' .. method]
      end
      local id = test_of_node[values.nodeId]
      local node = id and tree:get_key(id)
      if node and event == 'testStarted' then
        results[id] = results[id] or { status = 'passed' }
      elseif node and event == 'testIgnored' then
        results[id] = { status = 'skipped' }
      elseif node and event == 'testFailed' then
        local failed = results[id].status == 'failed' and results[id] or { status = 'failed', errors = {}, output = nio.fn.tempname() }
        local err = to_error(values, node:data().path)
        table.insert(failed.errors, err)
        local report = {}
        for _, e in ipairs(failed.errors) do
          report[#report + 1] = e.message
        end
        report[#report + 1] = values.details
        lib.files.write(failed.output, table.concat(report, '\n'))
        failed.short = failed.errors[1].message
        results[id] = failed
      end
    end
  end

  lib.files.write(result.output, table.concat(log, '\n'))
  return results
end

return M
