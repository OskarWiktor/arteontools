" ArteonTools: px and rem conversion, contrast check and widget embed code.
" Homepage: https://arteontools.com
" License: MIT

if exists('g:loaded_arteontools') || (has('nvim') ? !has('nvim-0.9') : v:version < 802)
  finish
endif
let g:loaded_arteontools = 1

let s:cpo = &cpo
set cpo&vim

command! -range -bar ArteonRem call arteontools#convert('rem', <range>, <line1>, <line2>)
command! -range -bar ArteonPx call arteontools#convert('px', <range>, <line1>, <line2>)
command! -range -bar -nargs=* ArteonContrast call arteontools#contrast(<line1>, <line2>, [<f-args>])
command! -bar -nargs=+ -complete=customlist,arteontools#complete ArteonWidget call arteontools#widget([<f-args>])

let &cpo = s:cpo
unlet s:cpo
