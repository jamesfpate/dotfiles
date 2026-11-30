-- TypeScript 7 (the native rewrite) has its language server built in: `tsc --lsp --stdio`. typescript-language-server
-- only wraps the old tsserver.js, which TypeScript 7 no longer ships, so it fails in TS 7 projects. tsc comes from
-- mise (npm:typescript) by full path, so a project's own older tsc on PATH (node_modules/.bin) is never picked up.
return {
    cmd = { vim.fn.expand('~/.local/share/mise/shims/tsc'), '--lsp', '--stdio' },
    filetypes = {
      'javascript',
      'javascriptreact',
      'javascript.jsx',
      'typescript',
      'typescriptreact',
      'typescript.tsx',
    },
    root_markers = {'tsconfig.json', 'jsconfig.json', 'package.json', '.git'},
}
