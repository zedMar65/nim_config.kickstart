return --{}
{
  'mfussenegger/nvim-lint',
  event = { 'BufReadPre', 'BufNewFile', 'VimEnter' },
  init = function()
    local lint = require 'lint'

    -- this is bcuh it cant find ast-grep for some reason
    lint.linters.ast_grep = {
      name = 'ast-grep',
      cmd = 'ast-grep',
      args = { 'run' },
      stdin = false,
      ignore_exitcode = true,
      parser = function(output, bufnr)
        -- Simple parser that just shows the output
        -- You'll need to customize this based on ast-grep's output
        local diagnostics = {}
        local lines = vim.split(output, '\n')
        for _, line in ipairs(lines) do
          if line ~= '' then
            table.insert(diagnostics, {
              bufnr = bufnr,
              lnum = 0,
              col = 0,
              message = line,
              severity = vim.diagnostic.severity.WARN,
              source = 'ast-grep',
            })
          end
        end
        return diagnostics
      end,
    }

    lint.linters_by_ft = {
      python = { 'flake8' },
      make = { 'mbake' },
      cmake = { 'cmake_lint' },
      c = { 'cpplint' },
      cpp = { 'cpplint' },
      lua = { 'luacheck' },
      sh = { 'shellcheck' },
      gdscript = { 'gdlint' },
      cs = { 'ast_grep' },
    }

    -- Check if any attached LSP can publish diagnostics
    local function lsp_can_diagnose(bufnr)
      for _, client in ipairs(vim.lsp.get_active_clients { bufnr = bufnr }) do
        if client.supports_method 'textDocument/publishDiagnostics' then
          return true
        end
      end
      return false
    end

    vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost', 'InsertLeave' }, {
      callback = function(args)
        local bufnr = args.buf

        -- Prefer LSP diagnostics if available
        if lsp_can_diagnose(bufnr) then
          return
        end

        -- Otherwise run external linters
        lint.try_lint()
      end,
    })
  end,
}
