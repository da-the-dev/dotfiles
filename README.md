# dotfiles

Personal configs, linked into `~/.config` with GNU Stow. `./install.sh` sets up a machine.
Keys: [nvim cheatsheet](nvim/.config/nvim/CHEATSHEET.md).

## Windows

nvim, lazygit and git only, installed with [Scoop](https://scoop.sh) (no admin rights needed):

```powershell
git clone <this repo> $HOME\dotfiles   # or: scoop install git first
powershell -ExecutionPolicy Bypass -File $HOME\dotfiles\install.ps1
```

- Configs are linked with directory junctions (symlinks would need admin rights or Developer
  Mode): `%LOCALAPPDATA%\nvim`, `%LOCALAPPDATA%\lazygit`, `~\.config\git`. Changes to the repo
  apply right away; new or removed files need no relinking.
- Parsers and telescope's fuzzy matcher are compiled with MinGW's gcc (`CC=gcc`, set by the nvim
  config), not Visual Studio.
- The terminal panel runs PowerShell 7 (`pwsh`); nvim's own `'shell'` stays `cmd.exe`.
- Not on Windows: images in notebooks and markdown (Windows Terminal has no kitty graphics;
  `<leader>jp` opens them), math in markdown (utftex), tmux, and the macOS-only packages.
- Windows Terminal: set the font to *JetBrainsMono Nerd Font* (installed by the script), or the
  icons show as boxes.
- If `python` opens the Microsoft Store: Settings > Apps > Advanced app settings > App execution
  aliases, turn off `python.exe` and `python3.exe`.
- Update the tools: `$env:UPDATE=1; .\install.ps1`.

# Maintenance

## ZoomIt (macOS)

`zoomit/install.sh` builds the `main` branch of [my fork](https://github.com/da-the-dev/Zoomit-Mac)
in `~/.local/src/zoomit` and installs it as `/Applications/ZoomIt.app`. `install.sh` runs it.
It needs the Xcode command-line tools and, on first use, the Screen Recording permission.

- **Rebuild:** `UPDATE=1 zoomit/install.sh`
- **Get Microsoft's changes:** the fork's `main` has its own commits, so merge, push, then rebuild.
  If the merge conflicts, resolve it and commit before pushing.

  ```sh
  git -C ~/.local/src/zoomit pull --no-rebase https://github.com/microsoft/Zoomit-Mac.git main
  git -C ~/.local/src/zoomit push git@github.com:da-the-dev/Zoomit-Mac.git main
  UPDATE=1 zoomit/install.sh
  ```

## Add a language to nvim

Two independent parts, both in `nvim/.config/nvim/lua/plugins/coding.lua`:

| Part | Gives |
|---|---|
| treesitter parser | highlighting |
| language server | `<C-]>`/`gd`, `grr`, `K`, completion, diagnostics, `<leader>fs`/`<leader>fS`, `<leader>cf` |

Example: bash.

1. **Parser:** add it to `parsers`. It compiles on the next start (`:TSInstall bash` does it now).

   ```lua
   "python", "c", "cpp", "lua", "bash",
   ```

   Names: [supported languages](https://github.com/nvim-treesitter/nvim-treesitter/blob/main/SUPPORTED_LANGUAGES.md).

2. **Server:** add it to `vim.lsp.enable`.

   ```lua
   vim.lsp.enable({ "basedpyright", "ruff", "clangd", "lua_ls", "bashls" })
   ```

   Names: `:help lspconfig-all`. Each entry says which program to install. Change its settings with
   `vim.lsp.config("<name>", { ... })`, like basedpyright's above that line.

3. **Programs:** install them, and add them to `install.sh` (`install_macos` and `install_linux`).
   A server that isn't installed is skipped without an error.

   ```sh
   brew install bash-language-server shellcheck shfmt                 # macOS
   npm install -g --prefix ~/.local bash-language-server              # Linux, needs Node.js
   uv tool install shellcheck-py && uv tool install shfmt-py          # Linux
   ```

   For bash, the server alone does navigation; shellcheck adds warnings and shfmt formatting.

4. **Check:** open a file, then `:checkhealth vim.lsp` (is the server attached?) and `:InspectTree`
   (is there a parser?).

Notes:
- The server covers `sh` and `bash` files, not zsh.
- bashls only finds scripts with an extension (`.sh`, `.bash`, ...) in the rest of the project, and
  looks at their top folder only. For all folders, start nvim with `GLOB_PATTERN='**/*@(.sh|.bash)'`.
