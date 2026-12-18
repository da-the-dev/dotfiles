vim.g.mapleader = " "
-- I'm not decided on this one.
-- I think wrap is better after I
-- fixed .md files
vim.opt.wrap = true

vim.opt.number = true
vim.opt.relativenumber = true
-- Always open: text doesn't shift when a sign appears. Also for wide Markdown tables: render-markdown
-- fits them to the window before its heading icons open the column, so they came out 2 too wide.
vim.opt.signcolumn = "yes"
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.termguicolors = true
vim.opt.undofile = true -- persist undo history (stored in stdpath("state")/undo)
vim.o.winborder = "rounded" -- border around floating windows (diagnostics, hover docs, ...)
-- Window title: the project directory, so terminal windows can be told apart
vim.opt.title = true
vim.opt.titlestring = "%{fnamemodify(getcwd(), ':t')}"
-- Russian keyboard layout: in normal/visual mode, Cyrillic letters act as the Latin letter on
-- the same key (вв = dd, Ж = :). Built-in commands only; see lua/plugins/keyboard.lua for the
-- full decision (auto-switching the layout covers the rest).
local ru = [[ЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮЁйцукенгшщзхъфывапролджэячсмитьбюё]]
local en = [[QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>~qwertyuiop[]asdfghjkl;'zxcvbnm,.`]]
local function escape(str) return (str:gsub("[;,\\]", "\\%0")) end -- ; , \ are special in langmap
vim.opt.langmap = escape(ru) .. ";" .. escape(en)

-- vim.diagnostic.config({ virtual_text = false }) -- toggle to show diagnostic messages at end of line

-- Python for nvim's own tools (nbedit's kernel bridge, debugpy), separate from project interpreters. Create with:
--   uv venv --python 3.13 ~/.local/share/nvim/python-host
--   uv pip install --python ~/.local/share/nvim/python-host/bin/python jupyter_client debugpy
-- (Windows: install.ps1 makes it, with the interpreter at Scripts\python.exe)
local python_host = vim.fn.stdpath("data") .. "/python-host/" .. (vim.fn.has("win32") == 1 and "Scripts/python.exe" or "bin/python")
if vim.uv.fs_stat(python_host) then
  vim.g.python3_host_prog = python_host
end

-- Windows: treesitter parsers are compiled by the tree-sitter CLI, which looks for Visual Studio's
-- compiler unless CC names another one; install.ps1 installs MinGW's gcc
if vim.fn.has("win32") == 1 and not vim.env.CC and vim.fn.executable("gcc") == 1 then
  vim.env.CC = "gcc"
end

-- Statusline: nvim's default, plus on the right a notebook's kernel and the Python interpreter
-- (in Python buffers). The kernel part only when nbedit is loaded (see lua/plugins/notebooks.lua).
function _G.nbedit_status()
  local nbedit = package.loaded["nbedit"]
  local ok, s = pcall(function() return nbedit and nbedit.statusline() or "" end)
  return ok and s ~= "" and ("kernel: " .. s .. "  ") or ""
end
local default_statusline = vim.api.nvim_get_option_info2("statusline", {}).default
vim.o.statusline = default_statusline:gsub("%%=", "%%=%%{v:lua.nbedit_status()}%%{v:lua.require'python_env'.status()}", 1)
