# Keymap cheat sheet

The leader key is <kbd>Space</kbd>. Press it and wait half a second: which-key shows every
group, and each group lists its keys. <kbd>Space</kbd> <kbd>?</kbd> shows the keys that only
exist in the current buffer, such as LSP and git keys.

In the tables, `<leader>ff` means <kbd>Space</kbd> <kbd>f</kbd> <kbd>f</kbd>, `<C-x>` means
<kbd>Ctrl</kbd>+<kbd>x</kbd> and `<M-x>` means <kbd>Opt</kbd>+<kbd>x</kbd> (Option acts as Alt in
Ghostty). The last column names the JetBrains action with the same job (macOS keymap).

## Leader groups

| Key | Group | | Key | Group |
|---|---|---|---|---|
| `<leader>b` | Buffers | | `<leader>q` | Quit |
| `<leader>c` | Code | | `<leader>r` | Run (tasks) |
| `<leader>d` | Debug | | `<leader>s` | Search / replace |
| `<leader>f` | Find | | `<leader>t` | Test |
| `<leader>g` | Git | | `<leader>u` | UI toggles |
| `<leader>l` | Lazy / Mason | | `<leader>x` | Problems |

## Find and move around

| Key | What it does | JetBrains |
|---|---|---|
| `<leader><space>` | Search everywhere: open buffers, recent and project files | Shift Shift |
| `<leader>ff` | Files in the project | Go to File (Cmd+Shift+O) |
| `<leader>fr` | Recent files | Recent Files (Cmd+E) |
| `<leader>fg`, `<leader>/` | Grep the project | Find in Files (Cmd+Shift+F) |
| `<leader>fw` | Grep the word under the cursor (or the selection) | |
| `<leader>fs` / `<leader>fS` | Symbols in the file / the project | File Structure (Cmd+F12) / Go to Symbol (Cmd+Opt+O) |
| `<leader>fb` | Open buffers | Switcher (Ctrl+Tab) |
| `<leader>fu` | Undo history of the file | Local History |
| `<leader>fc` | Commands | Find Action (Cmd+Shift+A) |
| `<leader>fk` / `<leader>fh` | Keymaps / help pages | |
| `<leader>fR` | Reopen the last picker | |
| `s` / `S` | Jump anywhere on screen by label / select a syntax node | |
| `<C-o>` / `<C-i>` | Back / forward in the jump list | Back / Forward (Cmd+[ / Cmd+]) |
| `<S-h>` / `<S-l>` | Previous / next buffer | |
| `<C-h/j/k/l>` | Move to the split or tmux pane on the left/down/up/right | |

In a picker: type to filter, <kbd>Enter</kbd> opens, `<C-v>` / `<C-s>` open in a vertical /
horizontal split, <kbd>Esc</kbd> closes, <kbd>?</kbd> lists the picker keys.

## Explorer and files

| Key | What it does | JetBrains |
|---|---|---|
| `<leader>e` | Toggle the explorer (project view on the left) | Project (Cmd+1) |
| `-` | Edit the current file's folder with oil (float) | |
| `nvim .` | Opens the explorer on that folder | |

The **explorer** is for looking around. Inside it: `l` or <kbd>Enter</kbd> opens, `h` closes a
folder, `a` adds a file (end the name with `/` for a folder), `r` renames, `d` deletes, `c` copies,
`m` moves, `H` shows hidden files, `I` shows git-ignored files, `?` lists all keys, `q` closes.
It follows the file you are editing.

**oil** is for bulk changes. The folder opens as a text buffer: add a line to create a file (`name/`
for a folder), edit a name to rename, delete a line to delete, and cut a line in one folder and paste
it in another to move. `:w` shows the changes and asks before it applies them. `-` goes up a folder,
<kbd>Enter</kbd> opens, `q` closes without changes.

## Code

These keys exist once a language server is attached to the buffer.

| Key | What it does | JetBrains |
|---|---|---|
| `gd` | Go to definition | Cmd+B |
| `gy` | Go to type definition | Cmd+Shift+B |
| `<leader>cu`, `grr` | Find usages | Alt+F7 |
| `<leader>ci`, `gri` | Implementations | Cmd+Opt+B |
| `K` | Documentation popup | F1 |
| `<S-F6>`, `<leader>cr` | Rename symbol | Shift+F6 |
| `<M-CR>`, `<leader>ca` | Code actions and quick fixes | Opt+Enter |
| `<C-M-o>`, `<leader>co` | Organize imports | Ctrl+Opt+O |
| `<M-L>`, `<leader>cf` | Reformat file or selection (Ghostty sends Cmd+Opt+L as `<M-L>`) | Cmd+Opt+L |
| `<leader>cR` | Rename the file and update imports | |
| `<leader>cs` / `<leader>cS` | Symbols in the file / the project | |
| `<leader>ch` / `<leader>cH` | Incoming / outgoing calls | Call Hierarchy |
| `<leader>cc` | Run code lens | |
| `<leader>cd` | Diagnostics of the current line | Ctrl+F1 |
| `]d` / `[d` | Next / previous problem | F2 / Shift+F2 |
| `<leader>cl` / `<leader>cL` | Lint now / which linters run | |
| `<leader>cp` / `<leader>cP` | Swap argument with the next / previous one | Move Element Right / Left |
| `<leader>cj` / `<leader>ck` | Move the function down / up | Move Statement Down / Up |
| `<M-j>` / `<M-k>` | Move the line or selection down / up | Opt+Shift+Down / Up |
| `gcc`, `gc` + motion | Comment line / range | Cmd+/ |
| `gsa`, `gsd`, `gsr` | Add / delete / replace surrounding quotes or brackets | |

## Problems, search and replace

| Key | What it does | JetBrains |
|---|---|---|
| `<leader>xx` / `<leader>xb` | Problems of the project / the file | Problems (Cmd+6) |
| `<leader>xs` | Structure outline | Structure (Cmd+7) |
| `<leader>xL` / `<leader>xQ` | Location list / quickfix list | |
| `<leader>sr` | Find and replace in files (selection in visual mode) | Replace in Files (Cmd+Shift+R) |
| `<leader>sw` | Replace the word under the cursor in files | |
| `<leader>sf` | Find and replace in the current file | Replace (Cmd+R) |
| `<leader>ss` | Search the lines of the buffer | |
| <kbd>Esc</kbd> | Clear the search highlight | |

## Git

| Key | What it does | JetBrains |
|---|---|---|
| `<leader>gg` | lazygit: stage, commit, push, branches | Commit (Cmd+K) |
| `<leader>gd` | Changes view; during a merge, a 3-way merge per file (again to close) | Resolve Conflicts |
| `<leader>gh` / `<leader>gH` | History of the file (or selection) / of the branch | Show History |
| `<leader>gc` / `<leader>gl` | Changed files / log | |
| `<leader>go` | Open the file on GitHub | |
| `]c` / `[c` | Next / previous changed hunk | |
| `<leader>gp` | Preview the hunk | |
| `<leader>gs` / `<leader>gr` | Stage (or unstage) / reset the hunk or selected lines | Rollback |
| `<leader>gS` / `<leader>gR` | Stage / reset the whole file | |
| `<leader>gb` / `<leader>gB` | Blame the line / toggle inline blame | Annotate |
| `ih` | Text object for a hunk, as in `vih` or `dih` | |

In diffview, `q` closes it.

## Debug, test, run

| Key | What it does | JetBrains |
|---|---|---|
| `<F9>` | Start or resume debugging | F9 / Ctrl+D |
| `<F8>` / `<F7>` / `<S-F8>` | Step over / into / out | F8 / F7 / Shift+F8 |
| `<C-F8>` | Toggle breakpoint | Cmd+F8 |
| `<leader>d` | All debug keys (conditional breakpoints, debug view, ...) | |
| `<leader>t` | Tests: run nearest, file, all; debug a test | |
| `<leader>r` | Run tasks (package.json scripts, go, gradle) | Run configurations |

## Terminal, buffers, windows

| Key | What it does | JetBrains |
|---|---|---|
| `<C-/>`, `<M-F12>` | Toggle a terminal at the project root | Terminal (Opt+F12) |
| <kbd>Esc</kbd> <kbd>Esc</kbd> | In the terminal: back to normal mode (one Esc goes to the program) | |
| `<leader>bd` / `<leader>bo` | Close the buffer / all other buffers (splits stay) | Close Tab |
| `<leader>bb` | Switch to the previous buffer | |
| `<leader>w` | Save | Cmd+S |
| `<leader>qq` | Quit Neovim (asks about unsaved files) | Cmd+Q |
| `<C-Up/Down/Left/Right>` | Resize the split | |

## UI toggles and plugins

| Key | What it does |
|---|---|
| `<leader>uc` | Pick a theme |
| `<leader>ut` | Transparent background |
| `<leader>uz` | Zen mode |
| `<leader>ur` / `<leader>uw` / `<leader>us` | Relative numbers / line wrap / spell checking |
| `<leader>uo` | Keep the cursor centered |
| `<leader>uh` / `<leader>ud` | Inlay hints / inline diagnostics |
| `<leader>uf` / `<leader>uF` | Format on save, everywhere / this buffer |
| `<leader>un` / `<leader>uN` | Notification history / dismiss notifications |
| `<leader>;` | Pick from the breadcrumbs |
| `<leader>ll` / `<leader>lm` | Lazy (plugins) / Mason (servers and tools) |

## When a feature does nothing

Language features turn on when their runtime is installed: Node.js for the web languages, Go for
Go, a JDK for Java and Kotlin. Without the runtime, the keys above stay silent in those files and
no error appears. Run `:checkhealth utils.toolchain` to see what is installed, what is turned off
and how to get it. The README lists what each runtime turns on.
