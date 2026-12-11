# Set up these dotfiles on Windows: nvim + tools with Scoop (no admin rights needed), configs
# linked with directory junctions (symlinks would need admin rights or Developer Mode).
# Run in PowerShell:  powershell -ExecutionPolicy Bypass -File install.ps1
# Safe to re-run: installed apps are skipped ($env:UPDATE=1 to update them), existing configs
# that aren't links are never overwritten. Written for Windows PowerShell 5.1, which every
# Windows has, so no PowerShell 7 syntax.
$ErrorActionPreference = 'Stop'

$Dotfiles = $PSScriptRoot
$NvimData = Join-Path $env:LOCALAPPDATA 'nvim-data'
$Bin = Join-Path $HOME '.local\bin' # uv's tools (ruff, basedpyright)

function Log($msg) { Write-Host "==> $msg" -ForegroundColor Blue }
function Warn($msg) { Write-Host "!!  $msg" -ForegroundColor Yellow }
function Have($cmd) { [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }
# Run a program and stop if it fails (PowerShell 5.1 doesn't check exit codes itself)
function Run {
  $global:LASTEXITCODE = 0 # stays unset when Scoop (a PowerShell script) succeeds
  & $args[0] @($args | Select-Object -Skip 1)
  if ($LASTEXITCODE -ne 0) { throw "failed ($LASTEXITCODE): $args" }
}
# Programs installed by this script land on the user PATH; pick them up in this session too
function Refresh-Path {
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine')
}

# ---------- tools ----------

if (-not (Have scoop)) { Warn 'Install Scoop first: https://scoop.sh'; exit 1 }

# git first: Scoop needs it for buckets
if (-not (Have git)) { Run scoop install git }
foreach ($bucket in 'extras', 'nerd-fonts') {
  if (-not (scoop bucket list | Where-Object { $_.Name -eq $bucket })) { Run scoop bucket add $bucket }
}

$apps = @(
  'neovim', 'ripgrep', 'fd', 'lazygit', 'difftastic', 'uv', 'pwsh',
  'tree-sitter', 'mingw', 'make',            # parsers and telescope's fuzzy matcher are compiled with gcc
  'lua-language-server', 'llvm', 'marksman', # llvm: clangd
  'nodejs-lts', 'shellcheck', 'shfmt',       # bash-language-server needs Node.js
  'JetBrainsMono-NF'                         # icons in nvim; pick it as the terminal's font
)
$installed = @(scoop list | ForEach-Object { $_.Name })
$missing = @($apps | Where-Object { $installed -notcontains $_ })
if ($missing.Count -gt 0) { Log "scoop: $missing"; Run scoop install @missing }
if ($env:UPDATE -eq '1') { Log 'scoop update'; Run scoop update @apps }
Refresh-Path

Log 'uv tools: ruff, basedpyright'
Run uv tool install -q ruff
Run uv tool install -q basedpyright # bundles its own Node.js
$env:Path = "$Bin;$env:Path"

if (-not (Have bash-language-server) -or $env:UPDATE -eq '1') {
  Log 'bash-language-server'
  npm install -g --silent bash-language-server
  if ($LASTEXITCODE -ne 0) { Warn 'bash-language-server is not installed: no bash LSP in nvim' }
}

Log "nvim python host (nbedit's kernel bridge, debugpy): $NvimData\python-host"
$HostPython = "$NvimData\python-host\Scripts\python.exe"
if (-not (Test-Path $HostPython)) { Run uv venv -q --python 3.13 "$NvimData\python-host" }
Run uv pip install -q --python $HostPython jupyter_client debugpy

# ---------- configs ----------

# Link a config folder to its place in this repo (a junction: no admin rights needed)
function Link($target, $link) {
  if (Test-Path $link) {
    $item = Get-Item $link -Force
    if (-not $item.LinkType) { Warn "$link already exists; move it away and re-run to link it"; return }
    if (@($item.Target)[0] -eq $target) { return }
    cmd /c rmdir "$link" # removes only the link, not what it points to
  }
  New-Item -ItemType Directory -Force (Split-Path $link) | Out-Null
  New-Item -ItemType Junction -Path $link -Target $target | Out-Null
  Log "linked $link"
}

Log 'linking configs: nvim lazygit git'
Link "$Dotfiles\nvim\.config\nvim" "$env:LOCALAPPDATA\nvim"
Link "$Dotfiles\lazygit\.config\lazygit" "$env:LOCALAPPDATA\lazygit"
Link "$Dotfiles\git\.config\git" "$HOME\.config\git" # Git for Windows reads ~/.config/git/config
# git identity lives in ~/.gitconfig (per machine, not in dotfiles). It must exist: otherwise
# `git config --global` would write into ~/.config/git/config, i.e. into this repo.
if (-not (Test-Path "$HOME\.gitconfig")) {
  Set-Content "$HOME\.gitconfig" '# Machine-specific git identity. Shared aliases/settings: ~/.config/git/config (dotfiles)'
}

# ---------- nvim plugins ----------

$env:CC = 'gcc' # what the tree-sitter CLI compiles parsers with (the config sets it too)
Log 'nvim plugins (versions from lazy-lock.json)'
Run nvim --headless '+Lazy! restore' +qa
cmd /c 'nvim --headless +UpdateRemotePlugins +qa >nul 2>&1' # not *> $null: PowerShell 5.1 turns stderr into errors
# Things nvim would otherwise download on first start:
Log 'treesitter parsers (compiled with gcc)'
Run nvim --headless -c "lua require('nvim-treesitter').install(vim.g.treesitter_parsers):wait(600000)" -c qa
Log 'blink.cmp fuzzy matcher library'
Run nvim --headless -c "lua vim.defer_fn(function() vim.cmd('cq') end, 120000)" `
  -c "lua require('blink.cmp.fuzzy.download').ensure_downloaded(function(err) if err then io.stderr:write(tostring(err)) vim.cmd('cq') else vim.cmd('qa') end end)"

# ---------- reminders ----------

$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (($userPath -split ';') -notcontains $Bin) {
  Warn "$Bin isn't on your PATH (ruff, basedpyright); run:  uv tool update-shell"
}
$email = git config --file "$HOME\.gitconfig" user.email
if (-not $email) {
  Warn 'set your git identity: git config --file ~/.gitconfig user.name "..."; git config --file ~/.gitconfig user.email "..."'
}
Warn 'Windows Terminal: Settings > Defaults > Appearance > Font face: JetBrainsMono Nerd Font'
Log 'done'
