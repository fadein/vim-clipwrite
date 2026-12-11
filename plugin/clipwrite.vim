" vim:ft=vim foldmethod=marker tw=78:

" ==========================================================================
" File:         clipwrite.vim (global plugin)
" Last Changed: 2026-12-10
" Maintainer:   Erik Falor <ewfalor@gmail.com>
"               *Written with the assistance of Claude Opus 5.5*
" Version:      1.0
" License:      Vim License
" Source:		http://www.vim.org/scripts/script.php?script_id=6237
" GitHub:       https://github.com/fadein/vim-clipwrite.git
" ==========================================================================

" clipwrite.vim - :write an unnamed buffer to the system clipboard
"
" In a buffer with no name, a bare :w (or :write, :w!) copies the whole
" buffer into the "+ register instead of failing with E32.  The buffer stays
" modified, just as it would after E32.  Everything else is untouched: :w
" with a filename, ranges, :wq, :x and ZZ behave exactly as stock Vim.

if exists('g:loaded_clipwrite') || &compatible
  finish
endif
let g:loaded_clipwrite = 1

function! s:IsBareWrite() abort
  return getcmdtype() ==# ':'
        \ && getcmdline() =~# '^[ \t:]*w\%[rite]!\=\s*$'
        \ && bufname('%') ==# ''
        \ && &buftype ==# ''
endfunction

function! s:ClipWrite() abort
  if !has('clipboard_working')
    echohl WarningMsg
    echomsg 'clipwrite: system clipboard ("+) is unavailable; buffer not copied'
    echohl None
    return
  endif
  call setreg('+', getline(1, '$'), 'l')
  echohl ModeMsg
  echomsg printf('clipwrite: %d line%s copied to the system clipboard',
        \ line('$'), line('$') == 1 ? '' : 's')
  echohl None
endfunction

command! -bar ClipWrite call s:ClipWrite()

cnoremap <expr> <CR> <SID>IsBareWrite() ? "\<C-U>ClipWrite\<CR>" : "\<CR>"
