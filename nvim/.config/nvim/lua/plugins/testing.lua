-- Running tests (neotest): results next to each test, a summary panel, the output of a failure.
-- Python only for now (pytest). Debugging a test goes through nvim-dap (lua/plugins/debug.lua).

local function neotest(fn)
  return function() fn(require("neotest")) end
end

return {
  {
    "nvim-neotest/neotest",
    version = "5.*",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "nvim-neotest/neotest-python",
    },
    keys = {
      { "<leader>Tn", neotest(function(n) n.run.run() end), desc = "Run nearest test" },
      { "<leader>Tf", neotest(function(n) n.run.run(vim.fn.expand("%")) end), desc = "Run tests in file" },
      { "<leader>Tl", neotest(function(n) n.run.run_last() end), desc = "Re-run last" },
      { "<leader>Td", neotest(function(n) n.run.run({ strategy = "dap" }) end), desc = "Debug nearest test" },
      { "<leader>Tq", neotest(function(n) n.run.stop() end), desc = "Stop" },
      { "<leader>Ts", neotest(function(n) n.summary.toggle() end), desc = "Summary panel" },
      { "<leader>To", neotest(function(n) n.output.open({ enter = true, auto_close = true }) end), desc = "Test output" },
      { "<leader>TO", neotest(function(n) n.output_panel.toggle() end), desc = "Output panel (all runs)" },
      { "]T", neotest(function(n) n.jump.next({ status = "failed" }) end), desc = "Next failed test" },
      { "[T", neotest(function(n) n.jump.prev({ status = "failed" }) end), desc = "Previous failed test" },
    },
    init = function()
      -- q closes the output popup (<leader>To) and panel, like the summary
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "neotest-output", "neotest-output-panel" },
        callback = function(args)
          vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = args.buf, nowait = true, desc = "Close" })
        end,
      })
    end,
    config = function()
      require("neotest").setup({
        adapters = {
          require("neotest-python")({
            runner = "pytest",
            -- the <leader>cv interpreter (lua/python_env.lua); pytest itself reads pyproject.toml
            -- (pythonpath, markers, ...) from the project root
            python = function() return require("python_env").current() end,
            -- tests marked `integration` (real AWS etc.) only when asked for, e.g. from a terminal.
            -- Harmless in projects without that marker.
            args = { "-m", "not integration" },
            dap = { justMyCode = false },
          }),
        },
        -- failures as diagnostics at the failing line, status in the sign column
        status = { virtual_text = false, signs = true },
        output = { open_on_run = false },
        quickfix = { open = false },
      })
    end,
  },
}
