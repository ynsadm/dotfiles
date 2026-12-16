" Airline theme matching TokyoNight Moon (folke/tokyonight.nvim doesn't ship one)

"              guifg      guibg      ctermfg ctermbg
let s:info   = ['#82aaff', '#3b4261', 111, 238]
let s:status = ['#828bb8', 'NONE',    103, 'NONE']  " transparent, like the rest of Vim

function! s:mode(color, cterm) abort
  return airline#themes#generate_color_map(['#1b1d2b', a:color, 234, a:cterm], s:info, s:status)
endfunction

let g:airline#themes#tokyonight_moon#palette = {
      \ 'normal':   s:mode('#82aaff', 111),
      \ 'insert':   s:mode('#c3e88d', 150),
      \ 'replace':  s:mode('#ff757f', 210),
      \ 'visual':   s:mode('#c099ff', 141),
      \ 'terminal': s:mode('#4fd6be', 79),
      \ 'inactive': airline#themes#generate_color_map(s:status, s:status, s:status),
      \ }
