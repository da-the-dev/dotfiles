# Neovim cheatsheet

`<leader>` is Space. `<C-x>` = Ctrl+x, `<S-x>` = Shift+x. Keys marked * are stock nvim.

Forgot a key? Press `<leader>` and wait for the menu, or search by description with `<leader>fk`.
This file: `<leader>cc`, type `cheat`.

## Find
| Key | Action |
|---|---|
| `<leader>ff` / `<leader>fg` | Find file / text in project |
| `<leader>fs` / `<leader>fS` | Find symbol in file / project |
| `<leader>fb` / `<leader>fB` | Find open buffer (this tab page / all) |
| `<leader>fk` / `<leader>fh` | Find keymap / help page |
| `<leader>cc` | Find config file |

In the picker: `<C-n>` / `<C-p>` move, `Enter` open, `<C-v>` / `<C-x>` open in a vertical / horizontal split, `<Esc><Esc>` close.

## Buffers (the tabs on top)
Each tab page (`:tabnew`, `gt` / `gT`) has its own buffers. `:ScopeMoveBuf 2` moves the current one to tab page 2.

| Key | Action |
|---|---|
| `<S-h>` / `<S-l>` | Previous / next |
| `<leader>bp` | Jump by letter |
| `<leader>bd` / `<leader>bx` | Close current / by letter |
| `<leader>bo` | Close others |
| `<leader>bH` / `<leader>bL` | Close all to the left / right |
| `<leader>bh` / `<leader>bl` | Move tab left / right (`3<leader>bl`: by 3) |

## Windows
| Key | Action |
|---|---|
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | Go left / down / up / right |
| `<C-w>v` / `<C-w>s` * | Split vertically / horizontally |
| `<C-w>q` / `<C-w>o` * | Close this window / all others |
| `<C-w>=` * | Make sizes equal |

## Sidebars and panels
| Key | Action |
|---|---|
| `<leader>e` | File explorer (left) |
| `<leader>o` | Outline (right) |
| `<leader>a` or `<C-.>` | Claude (right) |
| `<leader>rr` | Python REPL (right) |
| `<leader>t` or `` <C-`> `` | Terminal (bottom) |
| `<leader>gg` | Lazygit |

- **Explorer:** `a` add, `r` rename, `d` delete, `c` copy, `m` move, `s` open in a vertical split, `H` show hidden files, `?` all keys.
- **Outline:** see below.
- **Claude:** `<C-h>` goes back to the code, `<C-q>` to leave or scroll, `i` to type again. Scroll with the mouse wheel or `Fn+↑` / `Fn+↓`; `<C-o>` opens the full conversation (`/` searches, `<C-o>` closes). If it looks garbled: `<C-l>` while typing in it.
- **REPL:** `<C-h>` goes back to the code, `<Esc><Esc>` or `<C-q>` to scroll, `i` to type again.
- **Terminal:** `<Esc><Esc>` or `<C-q>` to leave or scroll, `i` to type again.

`<C-.>` and `` <C-`> `` also work while typing in a panel; `<leader>` keys don't.

### Outline
`<leader>o` lists the file's classes, functions and variables (in Markdown: its headings) on the
right, and highlights the one the cursor is in. It comes from the language server, so it works in
Python (notebooks too), Lua, C/C++, shell and Markdown; elsewhere it says "No client found" (also
right after opening a file, before the server is up: `R` in the outline).
The cursor goes to it when it opens: `<C-h>` goes back to the code, `<C-l>` to the outline.

| Key (in the outline) | Action |
|---|---|
| `Enter` | Unfold or fold a symbol with others inside (e.g. a class), jump to any other |
| `o` | Jump to the symbol, also a class (the cursor goes back to the code) |
| `z` | Fold all |
| `r` | Rename the symbol everywhere (like `grn`) |
| `R` / `q` / `?` | Refresh / close / all keys |

Without the sidebar: `<leader>fs` finds a symbol by name, and `gO` * lists headings in Markdown
and help files.

## Code
| Key | Action |
|---|---|
| `gd` or `<C-]>` * | Go to definition |
| `gri` * / `grt` * | Go to implementation / type definition |
| `grr` * | References (every use of the variable / function) |
| `<leader>ci` / `<leader>co` | Call hierarchy: who calls this function / what it calls |
| `<C-t>` / `<C-o>` * | Back (after a definition / any jump) |
| `K` * | Documentation |
| `grn` * / `gra` * | Rename / code action (add import, fixes) |
| `]d` / `[d` * | Next / previous problem |
| `<C-w>d` * | Show the problem under the cursor |
| `gcc` *, `gc` * | Comment line, selection |
| `[i` / `]i` | Top (`def`, `if`, ...) / last line of the indented block (the marked one) |
| `ii` / `ai` | That block without / with its top line (`dii`, `vai`) |
| `van`, then `an` * | Select the code around the cursor, bigger each press; `o` * jumps between its ends |
| `<leader>cf` | Format file / selection (Python: also ruff's fixes, e.g. sorts imports and removes unused ones) |
| `<leader>cd` / `<leader>cD` | List problems in all open files / this file |
| `<leader>cl` | Type-check with mypy now (it also runs on open and after saves) |
| `<leader>cv` | Choose Python interpreter |

- **Completion:** `Tab` or `Enter` accept, `<C-n>` / `<C-p>` select, `<C-Space>` open, `<C-e>` close (then `Enter` makes a new line).
- **Surround:** `ysiw"` add quotes around a word, `cs"'` change `"` to `'`, `ds"` remove.
- **Type checking:** mypy, in projects whose venv has it installed (with a `src/` folder: only
  files there). Its problems say "mypy"; the language server's say "basedpyright".
- **Other languages:** Terraform, YAML, JSON, Dockerfile and TOML get a language server too (from
  the Brewfile). YAML and JSON files known to schemastore.org (GitHub workflows, `package.json`,
  compose files, ...) also get their keys checked and completed.

## Git
Lines changed since the last commit are marked in the sign column, as in VSCode: green `┃` added,
blue `┃` changed, red `▁` / `▔` lines deleted below / above, `~` changed with lines deleted next to
it. Staged changes get darker marks. The line number takes the same color, so a change still shows
where an error or warning takes the sign column. Files git doesn't track yet get no marks.
For commits, branches and the rest: `<leader>gg` (lazygit).

| Key | Action |
|---|---|
| `]c` / `[c` | Next / previous change (in a diff: the stock ones *) |
| `<leader>ghp` / `<leader>ghs` / `<leader>ghr` | Preview / stage (again: unstage) / reset the change under the cursor; on a selection, its lines |
| `ih` | The change as a text object (`vih`, `dih`) |
| `<leader>gb` | Who changed this line, and the commit |
| `<leader>gd` | Diff of uncommitted changes, all files |
| `<leader>gD` | Diff of this branch against the default branch (what a PR shows) |
| `<leader>gf` / `<leader>gF` | History of this file / of the branch |

In a diff: `<Tab>` / `<S-Tab>` next / previous file, `-` in the file list stages a file, `g?` all keys, `q` close.

## Debug
| Key | Action |
|---|---|
| `F5` or `<leader>dc` | Start / continue |
| `<S-F5>` or `<leader>dq` | Stop |
| `F9` or `<leader>db` | Toggle breakpoint |
| `<leader>dB` / `<leader>dx` | Conditional breakpoint / clear all |
| `F10` or `<leader>dn` | Step over |
| `F11` or `<leader>di` | Step into |
| `<S-F11>` or `<leader>do` | Step out |
| `<leader>dC` | Run to cursor |
| `<leader>dl` / `<leader>dt` | Re-run last / debug Python test under cursor |
| `<leader>du` / `<leader>dw` / `<leader>dr` | Panel / watch expression / REPL |

## Tests
pytest with the `<leader>cv` interpreter. Tests marked `integration` are skipped here; run those
from a terminal. Results show in the sign column, and failures as problems at the failing line.

| Key | Action |
|---|---|
| `<leader>Tn` / `<leader>Tf` / `<leader>Tl` | Run nearest test / file / last run again |
| `<leader>Td` / `<leader>Tq` | Debug nearest test (stops at breakpoints) / stop the run |
| `]T` / `[T` | Next / previous failed test |
| `<leader>To` / `<leader>TO` | Output of the test under the cursor / of all runs (`q` closes) |
| `<leader>Ts` | Summary panel (`r` run, `o` output, `i` jump to test, `?` all keys) |

## Python REPL
Uses the interpreter from `<leader>cv` (IPython if installed there). After switching interpreter: `<leader>rn`.

| Key | Action |
|---|---|
| `<leader>rr` | Show / hide |
| `<leader>rl` | Run the statement under the cursor, go to the next |
| `<leader>r` in visual mode | Run selection |
| `<leader>rn` | Fresh REPL |

## Notebooks
A `.ipynb` opens as Python with `# %%` cells; saved outputs show under them, markdown is rendered.
Saving writes a normal notebook (outputs included). A kernel starts on the first run, with the
`<leader>cv` interpreter (needs ipykernel).

| Key | Action |
|---|---|
| `<leader>jj` / `<leader>jc` | Run cell and go to next (adds a cell at the end) / run cell |
| `<leader>ja` | Run all |
| `<leader>ju` / `<leader>jb` | Run above / this cell and below |
| `<leader>jl`, `<leader>j` in visual mode | Run line, selection (output goes to its cell) |
| `]j` / `[j` | Next / previous cell |
| `ij` / `aj` | Text objects: inside the cell / the whole cell (`daj`, `yaj`, `vij`) |
| `<leader>jn` / `<leader>jN` | New cell below / above |
| `<leader>jm` / `<leader>js` | Code ↔ markdown cell / split the cell at the cursor line |
| `<leader>jo` | All of the cell's output in a split |
| `<leader>jp` | Open the cell's image (or HTML output) outside nvim |
| `<leader>jd` / `<leader>jD` | Clear cell output / all outputs |
| `<leader>jK` / `<leader>jv` | Kernel docs for the name under the cursor / variables panel |
| `<leader>ji` / `<leader>jI` | Start kernel / pick its interpreter |
| `<leader>jx` / `<leader>jR` / `<leader>jk` | Interrupt / restart / stop kernel |

- A `# %%` line typed by hand starts a cell too (`# %% [markdown]` for markdown); `daj` deletes one.
- `input()` asks in the command line. `:Nbedit` has the same actions as commands.
- The statusline shows the kernel (`kernel: david idle`). With a kernel running, completion also
  offers what it knows (shown as "Kernel").

## Markdown
| Key | Action |
|---|---|
| `<leader>x` | Toggle checkbox (line or selection) |


Math (`$...$`, `$$...$$`) is shown as Unicode; the cursor line shows the source. Write `\$5` for a
dollar sign when a line has two of them.

Math snippets (the full list is in `lua/latex_snippets.lua`); they expand while you type:

| Type | Get |
|---|---|
| `mk` / `dm` | `$…$` / `$$…$$` block |
| `<Tab>` / `<S-Tab>` | Next / previous field, and out of the formula |
| `x/`, `(a+b)/`, `//` | `\dfrac{…}{}` |
| `@a`, `alpha` | `\alpha` (same for the other Greek letters) |
| `x1`, `sr`, `rd`, `_`, `^` | `x_{1}`, `^{2}`, `^{…}`, `_{…}`, `^{…}` |
| `xhat`, `xbar`, `xvec`, `xbold` | `\hat{x}`, ... |
| `sum`, `int`, `lim`, `sq`, `<=`, `!=`, `->`, `ooo` | `\sum`, `\int … dx`, ... |
| `bmat`, `case`, `align`, `lr(` | Environments, `\left( … \right)` |
| `par`, `pafx`, `defx`, `red`, `te` then `<Tab>` | Derivatives, colors, `\text{}` |
| select, `<Tab>`, then `U` `O` `B` `C` `K` `S` | Underbrace, overbrace, underset, cancel, cancelto, sqrt |

## Sessions
Saved per directory (and git branch) on quit; plain `nvim` restores the current directory's session.
`nvim file` neither restores nor saves it; loading a session by key turns saving on.
Not saved: breakpoints, the terminal, the REPL, Claude.

| Key | Action |
|---|---|
| `ZR` | Restart nvim, keeping the session |
| `<leader>qs` | Restore this directory's |
| `<leader>ql` / `<leader>qS` | Switch to the last one / pick: saves and closes this one, stops its terminals and Claude |
| `<leader>qd` / `<leader>qD` | Don't save on quit / delete this directory's session |
| `:detach` * | Leave nvim running in the background (note `:echo v:servername` first; back with `nvim --server <address> --remote-ui`) |

## Good to know
- Files save 500ms after a change and reload when something else changes them (not notebooks).
- Undoing past a reload also undoes that outside change on disk. `<C-r>` * redoes.
- Quitting nvim also stops Claude, the REPL and the terminal. `/resume` in Claude brings the conversation back.
- Russian layout: built-in commands work; multi-key mappings need English (see `lua/plugins/keyboard.lua`).
