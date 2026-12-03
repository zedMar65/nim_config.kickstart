return {
  'voldikss/vim-floaterm',
  event = 'VimEnter',
  config = function()
    vim.g.floaterm_shell = 'SKIP_FETCH=1 zsh'

    vim.keymap.set('n', '<leader>Ff', function()
      vim.cmd 'FloatermNew'
    end, { desc = 'Open new floaterm window' })

    vim.keymap.set('n', '<leader>Fp', function()
      vim.cmd 'FloatermNew python'
    end, { desc = 'Open new floaterm window with python' })

    vim.keymap.set('n', '<leader>Fg', function()
      vim.cmd 'FloatermNew lazygit'
    end, { desc = 'Open new floaterm window with lazygit' })

    vim.keymap.set('n', '<leader>Fcc', function()
      vim.cmd 'FloatermNew --autoclose=0 zsh -c "cmake -B build -DBUILD_TESTING=ON; cd build; make; export SKIP_FETCH=1; cd ..; no_flt_zsh"'
    end, { desc = 'Open new floaterm, run cmake+make pipeline' })

    -- C#
    -- Build (prefer .sln, fallback to .csproj)
    -- Get the project to build/run (prefer default, then auto-detect)
  end,
}
