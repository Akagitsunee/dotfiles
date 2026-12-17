-- Mason's registry links to a snapshot build, and Eclipse deletes those after a while (404).
-- Milestones stay. Remove this override once Mason's own jdtls installs again.
-- For an update, take the file name from https://download.eclipse.org/jdtls/milestones/<version>/latest.txt
-- and the launcher's name from plugins/ in that archive.
local files = {
  ['jdtls.tar.gz'] = 'https://download.eclipse.org/jdtls/milestones/1.64.0/jdt-language-server-1.64.0-202612071418.tar.gz',
  ['lombok.jar'] = 'https://projectlombok.org/downloads/lombok.jar',
}

return {
  schema = 'registry+v1',
  name = 'jdtls',
  description = 'Java language server.',
  homepage = 'https://github.com/eclipse/eclipse.jdt.ls',
  licenses = { 'EPL-2.0' },
  languages = { 'Java' },
  categories = { 'LSP' },
  source = {
    id = 'pkg:generic/eclipse/eclipse.jdt.ls@v1.64.0',
    download = {
      { target = { 'darwin_x64', 'darwin_arm64' }, files = files, config = 'config_mac/' },
      { target = 'linux', files = files, config = 'config_linux/' },
      { target = 'win', files = files, config = 'config_win/' },
    },
  },
  schemas = { lsp = 'vscode:https://raw.githubusercontent.com/redhat-developer/vscode-java/master/package.json' },
  bin = { jdtls = 'python:bin/jdtls' },
  share = {
    ['jdtls/lombok.jar'] = 'lombok.jar',
    ['jdtls/plugins/'] = 'plugins/',
    ['jdtls/plugins/org.eclipse.equinox.launcher.jar'] = 'plugins/org.eclipse.equinox.launcher_1.8.0.v20260804-1928.jar',
    ['jdtls/config/'] = '{{source.download.config}}',
  },
  neovim = { lspconfig = 'jdtls' },
}
