return {
  'Zeioth/compiler.nvim',
  cmd = { 'CompilerOpen', 'CompilerToggleResults', 'CompilerRedo' },
  dependencies = { 'stevearc/overseer.nvim', 'nvim-telescope/telescope.nvim' },
  opts = {
    -- Add C# specific configuration
    compiler_defaults = {
      cs = {
        {
          name = 'Build with dotnet',
          cmd = 'dotnet',
          args = function()
            local cwd = vim.fn.getcwd()

            -- Search CURRENT directory for .sln or .csproj (not parent)
            local function find_project_in_current_dir(dir)
              -- Check for .sln files
              local sln_files = vim.fn.globpath(dir, '*.sln', false, true)
              if #sln_files > 0 then
                return sln_files[1]
              end

              -- Check for .csproj files
              local csproj_files = vim.fn.globpath(dir, '*.csproj', false, true)
              if #csproj_files > 0 then
                return csproj_files[1]
              end

              -- Also search in src/ subdirectory (common pattern)
              local src_dir = dir .. '/src'
              if vim.fn.isdirectory(src_dir) == 1 then
                sln_files = vim.fn.globpath(src_dir, '*.sln', false, true)
                if #sln_files > 0 then
                  return sln_files[1]
                end
                csproj_files = vim.fn.globpath(src_dir, '*.csproj', false, true)
                if #csproj_files > 0 then
                  return csproj_files[1]
                end
              end

              return nil
            end

            local project_file = find_project_in_current_dir(cwd)

            if project_file then
              return { 'build', project_file }
            else
              -- If no project found, just run dotnet build (maybe it will work)
              return { 'build' }
            end
          end,
          components = { { 'on_output_quickfix', open = true }, 'default' },
        },
        {
          name = 'Run with dotnet',
          cmd = 'dotnet',
          args = function()
            local cwd = vim.fn.getcwd()

            local function find_project_file(dir)
              local csproj_files = vim.fn.globpath(dir, '*.csproj', false, true)
              if #csproj_files > 0 then
                return csproj_files[1]
              end
              return nil
            end

            local project_file = find_project_file(cwd)
            if project_file then
              return { 'run', '--project', project_file }
            else
              return { 'run' }
            end
          end,
          components = { { 'on_output_quickfix', open = true }, 'default' },
        },
      },
    },
  },
  init = function()
    vim.api.nvim_set_keymap('n', '<leader>cc', '<cmd>CompilerOpen<cr>', { noremap = true, silent = true })
    vim.api.nvim_set_keymap('n', '<leader>cs', '<cmd>CompilerStop<cr><cmd>CompilerRedo<cr>', { noremap = true, silent = true })
    vim.api.nvim_set_keymap('n', '<leader>ct', '<cmd>CompilerToggleResults<cr>', { noremap = true, silent = true })
  end,
}
