-- filesystemFirst applies lineLength only where the project's rumdl config leaves it at 80; 0 turns MD013 off.
return {
  init_options = {
    configurationPreference = 'filesystemFirst',
    settings = { lineLength = 0 },
    enableLinkNavigation = false,
    enableSymbols = false,
  },
}
