-- Type checking with mypy, like a project's CI / pre-commit (basedpyright, the language server,
-- doesn't type-check: see coding.lua). Problems show with source "mypy".
--
-- Runs only where the project uses mypy: the <leader>cv interpreter is a venv with mypy in it.
-- In a src/ layout only files under src/ are checked (tests usually aren't typed). Runs when a
-- file is opened, after autosave writes it (once typing pauses), and on <leader>cl.

local win = vim.fn.has("win32") == 1

-- mypy from the project's venv, or nil
local function mypy_for(python)
  local bin = vim.fs.dirname(python)
  if not vim.uv.fs_stat(vim.fs.dirname(bin) .. "/pyvenv.cfg") then return nil end
  local exe = bin .. (win and "/mypy.exe" or "/mypy")
  return vim.fn.executable(exe) == 1 and exe or nil
end

-- manual: say why a file isn't checked
local function lint(buf, manual)
  local function skip(why)
    if manual then vim.notify("mypy: " .. why, vim.log.levels.WARN) end
  end
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].filetype ~= "python" or vim.bo[buf].buftype ~= "" then return end
  local file = vim.api.nvim_buf_get_name(buf)
  if file == "" or file:match("%.ipynb$") then return end
  vim.api.nvim_buf_call(buf, function()
    local env = require("python_env")
    local root, mypy = env.root(), mypy_for(env.current())
    if not mypy then return skip("not installed in the project's venv (<leader>cv)") end
    if vim.uv.fs_stat(root .. "/src") and not vim.fs.relpath(root .. "/src", file) then
      return skip("only files under src/ are checked")
    end
    local linter = require("lint").linters.mypy
    linter.cmd = mypy
    require("lint").try_lint("mypy", { cwd = root }) -- cancels a run still going for this file
  end)
end

local timers = {}
local function lint_soon(buf)
  timers[buf] = timers[buf] or vim.uv.new_timer()
  timers[buf]:stop()
  timers[buf]:start(1000, 0, vim.schedule_wrap(function() lint(buf) end))
end

return {
  {
    "mfussenegger/nvim-lint",
    lazy = true,
    init = function()
      local group = vim.api.nvim_create_augroup("mypy_lint", { clear = true })
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
        group = group,
        pattern = "*.py",
        callback = function(args) lint_soon(args.buf) end,
      })
      vim.api.nvim_create_autocmd("BufWipeout", {
        group = group,
        callback = function(args)
          if timers[args.buf] then
            timers[args.buf]:close()
            timers[args.buf] = nil
          end
        end,
      })
    end,
    keys = {
      { "<leader>cl", function() lint(vim.api.nvim_get_current_buf(), true) end, desc = "Type-check file (mypy)" },
    },
  },
}
