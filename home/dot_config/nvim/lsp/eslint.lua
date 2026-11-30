-- vscode-eslint-language-server (from vscode-langservers-extracted, installed by mise). The server reads its options
-- through workspace/configuration, so `settings` must be complete; these are the vscode-eslint defaults.
return {
    cmd = { 'vscode-eslint-language-server', '--stdio' },
    filetypes = {
      'javascript',
      'javascriptreact',
      'javascript.jsx',
      'typescript',
      'typescriptreact',
      'typescript.tsx',
      'vue',
      'svelte',
      'astro',
    },
    -- Only start in a project with an ESLint config (none of the root markers → no client, no warnings).
    workspace_required = true,
    root_markers = {
	'.eslintrc',
	'.eslintrc.js',
	'.eslintrc.cjs',
	'.eslintrc.yaml',
	'.eslintrc.yml',
	'.eslintrc.json',
	'eslint.config.js',
	'eslint.config.mjs',
	'eslint.config.cjs',
	'eslint.config.ts',
	'eslint.config.mts',
	'eslint.config.cts',
    },
    settings = {
      validate = 'on',
      useESLintClass = false,
      experimental = {},
      codeActionOnSave = { enable = false, mode = 'all' },
      format = true,
      quiet = false,
      onIgnoredFiles = 'off',
      rulesCustomizations = {},
      run = 'onType',
      problems = { shortenToSingleLine = false },
      nodePath = '',
      workingDirectory = { mode = 'auto' },
      codeAction = {
        disableRuleComment = { enable = true, location = 'separateLine' },
        showDocumentation = { enable = true },
      },
    },
    -- The server needs to know the workspace folder to find the project's eslint and config.
    before_init = function(_, config)
      local root = config.root_dir
      if root then
        config.settings.workspaceFolder = { uri = root, name = vim.fn.fnamemodify(root, ':t') }
      end
    end,
    handlers = {
      -- Answer the server's prompts instead of leaving them unhandled.
      ['eslint/confirmESLintExecution'] = function() return 4 end, -- approved
      ['eslint/probeFailed'] = function() vim.notify('[eslint] probe failed', vim.log.levels.WARN) return {} end,
      ['eslint/noLibrary'] = function() vim.notify('[eslint] no ESLint library found', vim.log.levels.WARN) return {} end,
    },
}
