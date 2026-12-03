-- Get solution file (only .sln, not .csproj)
-- Get the project to build/run (prefer default, then auto-detect)
--
--
-- Get solution file (only .sln, not .csproj)
local g = vim.g
g.selected_cs_project = nil
g.selected_cs_project_path = nil

local function get_solution_file()
  local cwd = vim.fn.getcwd()
  local current = cwd

  -- Search upward for .sln file ONLY
  while true do
    local sln_files = vim.fn.globpath(current, '*.sln*', false, true)
    if #sln_files > 0 then
      return sln_files[1]
    end

    local parent = vim.fn.fnamemodify(current, ':h')
    if parent == current then
      break
    end
    current = parent
  end

  -- If no .sln found, also check src/ subdirectory (common pattern)
  local src_dir = cwd .. '/src'
  if vim.fn.isdirectory(src_dir) == 1 then
    local sln_files = vim.fn.globpath(src_dir, '*.sln*', false, true)
    if #sln_files > 0 then
      return sln_files[1]
    end
  end

  return nil -- No solution found
end
local function get_target_project()
  -- First check if default project is set
  if g.selected_cs_project and vim.fn.filereadable(g.selected_cs_project) == 1 then
    return g.selected_cs_project
  end

  -- If default is set but file doesn't exist, clear it
  if g.selected_cs_project then
    g.selected_cs_project = nil
    g.selected_cs_project_path = nil
  end

  -- Fallback: auto-detect a single project
  local proj = get_project_file()
  if proj then
    return proj
  end

  -- Last resort: try to find any .csproj in current directory
  local csproj_files = vim.fn.globpath(vim.fn.getcwd(), '*.csproj', false, true)
  if #csproj_files > 0 then
    return csproj_files[1]
  end
  return nil
end
local function get_all_projects()
  local sln = get_solution_file()
  if not sln then
    return {}
  end

  local dir = vim.fn.fnamemodify(sln, ':h')
  local projects = {}

  -- Find all .csproj files recursively (max depth 4)
  local function find_csproj_files(search_dir, depth)
    if depth > 4 then
      return
    end

    local csproj_files = vim.fn.globpath(search_dir, '*.csproj', false, true)
    for _, file in ipairs(csproj_files) do
      table.insert(projects, file)
    end

    local subdirs = vim.fn.globpath(search_dir, '*/', false, true)
    for _, subdir in ipairs(subdirs) do
      local dirname = vim.fn.fnamemodify(subdir, ':t')
      if
        dirname ~= 'bin'
        and dirname ~= 'obj'
        and dirname ~= '.git'
        and dirname ~= 'node_modules'
        and dirname ~= 'packages'
        and dirname ~= 'Debug'
        and dirname ~= 'Release'
      then
        find_csproj_files(subdir, depth + 1)
      end
    end
  end

  find_csproj_files(dir, 1)
  return projects
end

-- Build ONLY the selected project (not the whole solution)
vim.keymap.set('n', '<leader>Fcb', function()
  local project = get_target_project()

  if project then
    local dir = vim.fn.fnamemodify(project, ':h')
    local file = vim.fn.fnamemodify(project, ':t')
    local project_name = vim.fn.fnamemodify(project, ':t:r')

    vim.notify('Building: ' .. project_name, vim.log.levels.INFO)
    vim.cmd('FloatermNew --autoclose=0 zsh -c "cd ' .. dir .. ' && dotnet build ' .. file .. '; no_flt_zsh"')
  else
    vim.notify('No .csproj found! Select one with <leader>Fsp', vim.log.levels.ERROR)
  end
end, { desc = 'Build selected C# project' })

-- Run ONLY the selected project
vim.keymap.set('n', '<leader>Frr', function()
  local project = get_target_project()

  if project then
    local dir = vim.fn.fnamemodify(project, ':h')
    local file = vim.fn.fnamemodify(project, ':t')
    local project_name = vim.fn.fnamemodify(project, ':t:r')

    vim.notify('Running: ' .. project_name, vim.log.levels.INFO)
    vim.cmd('FloatermNew --autoclose=0 zsh -c "cd ' .. dir .. ' && dotnet run --no-build --project ' .. file .. '; no_flt_zsh"')
  else
    vim.notify('No .csproj found! Select one with <leader>Fsp', vim.log.levels.ERROR)
  end
end, { desc = 'Run selected C# project' })

-- Build and run ONLY the selected project
vim.keymap.set('n', '<leader>Frb', function()
  local project = get_target_project()

  if project then
    local dir = vim.fn.fnamemodify(project, ':h')
    local file = vim.fn.fnamemodify(project, ':t')
    local project_name = vim.fn.fnamemodify(project, ':t:r')

    vim.notify('Building and running: ' .. project_name, vim.log.levels.INFO)
    vim.cmd('FloatermNew --autoclose=0 zsh -c "cd ' .. dir .. ' && dotnet build ' .. file .. ' && dotnet run --no-build --project ' .. file .. '; no_flt_zsh"')
  else
    vim.notify('No .csproj found! Select one with <leader>Fsp', vim.log.levels.ERROR)
  end
end, { desc = 'Build and run selected C# project' })

-- Clean ONLY the selected project
vim.keymap.set('n', '<leader>Fcs', function()
  local project = get_target_project()

  if project then
    local dir = vim.fn.fnamemodify(project, ':h')
    local file = vim.fn.fnamemodify(project, ':t')
    local project_name = vim.fn.fnamemodify(project, ':t:r')

    vim.notify('Cleaning: ' .. project_name, vim.log.levels.INFO)
    vim.cmd('FloatermNew --autoclose=0 zsh -c "cd ' .. dir .. ' && dotnet clean ' .. file .. '; no_flt_zsh"')
  else
    vim.notify('No .csproj found! Select one with <leader>Fsp', vim.log.levels.ERROR)
  end
end, { desc = 'Clean selected C# project' })

-- Restore NuGet packages for selected project
vim.keymap.set('n', '<leader>Frp', function()
  local project = get_target_project()

  if project then
    local dir = vim.fn.fnamemodify(project, ':h')
    local file = vim.fn.fnamemodify(project, ':t')
    local project_name = vim.fn.fnamemodify(project, ':t:r')

    vim.notify('Restoring: ' .. project_name, vim.log.levels.INFO)
    vim.cmd('FloatermNew --autoclose=0 zsh -c "cd ' .. dir .. ' && dotnet restore ' .. file .. '; no_flt_zsh"')
  else
    vim.notify('No .csproj found! Select one with <leader>Fsp', vim.log.levels.ERROR)
  end
end, { desc = 'Restore selected C# project' })

-- Store the currently selected project
-- Get all projects in the solution

-- Set the current project as the default
vim.keymap.set('n', '<leader>Fsp', function()
  local sln = get_solution_file()
  if not sln then
    vim.notify('No solution file found!', vim.log.levels.ERROR)
    return
  end

  local sln_dir = vim.fn.fnamemodify(sln, ':h')
  local projects = get_all_projects()

  if #projects == 0 then
    vim.notify('No .csproj files found in solution!', vim.log.levels.ERROR)
    return
  end

  if #projects == 1 then
    -- Only one project, select it automatically
    local selected = projects[1]
    g.selected_cs_project = selected
    g.selected_cs_project_path = vim.fn.fnamemodify(selected, ':.')

    -- Add to solution if not already added
    local project_name = vim.fn.fnamemodify(selected, ':t')
    vim.cmd(
      'FloatermNew --autoclose=1 zsh -c "cd '
        .. sln_dir
        .. ' && dotnet sln '
        .. vim.fn.fnamemodify(sln, ':t')
        .. ' add '
        .. vim.fn.fnamemodify(selected, ':.')
        .. '; no_flt_zsh"'
    )

    vim.notify('Set default project: ' .. project_name, vim.log.levels.INFO)
    return
  end

  -- Multiple projects, let user choose
  local items = {}
  for _, proj in ipairs(projects) do
    local name = vim.fn.fnamemodify(proj, ':t:r')
    local rel_path = vim.fn.fnamemodify(proj, ':.')
    table.insert(items, name .. ' (' .. rel_path .. ')')
  end

  vim.ui.select(items, {
    prompt = 'Select default project:',
    format_item = function(item)
      return item
    end,
  }, function(choice, idx)
    if choice and idx then
      local selected = projects[idx]
      g.selected_cs_project = selected
      g.selected_cs_project_path = vim.fn.fnamemodify(selected, ':.')

      -- Add to solution if not already added
      local sln_file = vim.fn.fnamemodify(sln, ':t')
      local proj_path = vim.fn.fnamemodify(selected, ':.')

      vim.cmd('FloatermNew --autoclose=1 zsh -c "cd ' .. sln_dir .. ' && dotnet sln ' .. sln_file .. ' add ' .. proj_path .. '; no_flt_zsh"')

      local project_name = vim.fn.fnamemodify(selected, ':t:r')
      vim.notify('Set default project: ' .. project_name, vim.log.levels.INFO)
    end
  end)
end, { desc = 'Select default C# project' })

-- Unset the default project
vim.keymap.set('n', '<leader>Fup', function()
  g.selected_cs_project = nil
  g.selected_cs_project_path = nil
  vim.notify('Unset default project', vim.log.levels.INFO)
end, { desc = 'Unset default C# project' })

-- Show current default project
vim.keymap.set('n', '<leader>Fgp', function()
  if g.selected_cs_project then
    local name = vim.fn.fnamemodify(g.selected_cs_project, ':t:r')
    vim.notify('Current default project: ' .. name, vim.log.levels.INFO)
  else
    vim.notify('No default project set', vim.log.levels.INFO)
  end
end, { desc = 'Show default C# project' })

-- Function to find project root by looking for .sln or .csproj
-- Function to find project root by looking for .sln or .csproj
local function find_project_root()
  local cwd = vim.fn.getcwd()
  local current = cwd

  -- Search upward for .sln or .csproj
  while true do
    local sln_files = vim.fn.globpath(current, '*.sln*', false, true)
    if #sln_files > 0 then
      return current
    end

    local csproj_files = vim.fn.globpath(current, '*.csproj', false, true)
    if #csproj_files > 0 then
      return current
    end

    local parent = vim.fn.fnamemodify(current, ':h')
    if parent == current then
      break
    end
    current = parent
  end

  return nil
end

-- Function to get project file path
local function find_projects_recursive(dir, max_depth)
  max_depth = max_depth or 3
  local found = {}

  -- Check current directory
  local csproj_files = vim.fn.globpath(dir, '*.csproj', false, true)
  for _, file in ipairs(csproj_files) do
    table.insert(found, file)
  end

  -- If we haven't reached max depth, search subdirectories
  if max_depth > 0 then
    local subdirs = vim.fn.globpath(dir, '*/', false, true)
    for _, subdir in ipairs(subdirs) do
      -- Skip bin/, obj/, .git/, node_modules/, etc.
      local dirname = vim.fn.fnamemodify(subdir, ':t')
      if
        dirname ~= 'bin'
        and dirname ~= 'obj'
        and dirname ~= '.git'
        and dirname ~= 'node_modules'
        and dirname ~= 'packages'
        and dirname ~= 'Debug'
        and dirname ~= 'Release'
      then
        local sub_found = find_projects_recursive(subdir, max_depth - 1)
        for _, file in ipairs(sub_found) do
          table.insert(found, file)
        end
      end
    end
  end

  return found
end

-- Get project file (search both upward and downward)
local function get_project_file()
  local cwd = vim.fn.getcwd()

  -- First, search upward for .csproj (for when you're in the project root)
  local current = cwd
  while true do
    local csproj_files = vim.fn.globpath(current, '*.csproj', false, true)
    if #csproj_files > 0 then
      return csproj_files[1]
    end

    local parent = vim.fn.fnamemodify(current, ':h')
    if parent == current then
      break
    end
    current = parent
  end

  -- If nothing found upward, search downward in current directory and subdirectories
  local projects = find_projects_recursive(cwd, 3)
  if #projects > 0 then
    -- Return the first found project
    return projects[1]
  end

  return nil
end

-- Get project file (only .csproj)
local function get_build_target()
  local sln = get_solution_file()
  if sln then
    return sln, 'solution'
  end

  local proj = get_project_file()
  if proj then
    return proj, 'project'
  end

  return nil, nil
end
