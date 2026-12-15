-- filesystemFirst applies lineLength only where the project's rumdl config leaves it at 80; 0 turns MD013 off.
return {
  init_options = {
    configurationPreference = 'filesystemFirst',
    settings = { lineLength = 0 },
  },
  -- marksman answers these too: gd listed every target twice and rename asked twice.
  on_init = function(client)
    for _, provider in ipairs { 'definition', 'references', 'rename', 'hover', 'documentSymbol', 'workspaceSymbol' } do
      client.server_capabilities[provider .. 'Provider'] = nil
    end
  end,
}
