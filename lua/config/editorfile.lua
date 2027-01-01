require('editorconfig').properties.file_type = function(bufnr, val, _)
  vim.bo[bufnr].ft = val
end

vim.filetype.add { extension = { j2 = 'jinja' } }
