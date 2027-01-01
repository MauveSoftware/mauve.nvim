require('nvim-treesitter').setup {
  install_dir = os.getenv('HOME') .. '/.nvim/tree-sitter',
}

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('TreeSitterStart', {}),
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(args.match)
    if not lang or not vim.treesitter.language.add(lang) then
      return
    end

    -- starting without a query would turn off the regex highlighting and leave the buffer plain
    if vim.treesitter.query.get(lang, 'highlights') then
      vim.treesitter.start(args.buf, lang)
    end

    if vim.treesitter.query.get(lang, 'indents') then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end

    -- buffers without a fold query keep the global indent folding, diffs their own one
    if vim.treesitter.query.get(lang, 'folds') and not vim.wo.diff then
      vim.wo[0][0].foldmethod = 'expr'
      vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    end
  end,
})

local function has_parser()
  return vim.treesitter.get_parser(0, nil, { error = false }) ~= nil
end

vim.keymap.set('n', '<c-space>', function()
  if has_parser() then
    vim.treesitter.select('parent', vim.v.count1)
  end
end, { desc = 'Start selection (Treesitter)' })

local function map_select(key, target, lsp_direction, desc)
  vim.keymap.set({ 'x', 'o' }, key, function()
    if has_parser() then
      vim.treesitter.select(target, vim.v.count1)
    else
      vim.lsp.buf.selection_range(lsp_direction * vim.v.count1)
    end
  end, { desc = desc })
end
map_select('<c-space>', 'parent', 1, 'Expand selection (Treesitter/LSP)')
map_select('<bs>', 'child', -1, 'Shrink selection (Treesitter/LSP)')
