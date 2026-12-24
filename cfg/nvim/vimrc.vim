"lua require('config')

" Vim Regex cheatsheet:
" \< - word start
" \> - word end

set wrap
au VimEnter * if &diff | execute 'windo set wrap' | endif

set cursorlineopt=line,number
au VimEnter * execute 'windo set cursorlineopt=number'
au VimEnter * setlocal cursorlineopt=line,number
au BufEnter * setlocal cursorlineopt=line,number
au BufLeave * setlocal cursorlineopt=number

au VimEnter * if &diff | set foldlevel=1 | endif 

autocmd TextYankPost * silent! let &statusline = 'Yanked text: ' . getreg('+') 
"autocmd CursorMoved * silent! set statusline=%!v:lua.require('nvchad.stl.default')()
fun! s:reset_statusline(timer_id)
    "let &background = (strftime('%H') < 12 ? 'light' : 'dark')
    set statusline=%!v:lua.require('nvchad.stl.default')()
endfun
call timer_start(1000 * 7, function('s:reset_statusline'), {'repeat': -1})

" Copy current file relative path to clipboard
" https://stackoverflow.com/a/17096082/1760643
"nmap <A-c> :let @+ = expand("%:p")<CR>
nmap <M-c> :let @+ = expand("%")<CR>
nmap <M-C> :let @+ = expand("%:p")<CR>

" Don't overwrite clipboard for "c ..." and "x" commands
noremap c "_c
noremap ci "_ci
noremap ct "_ct
noremap cf "_cf
noremap cT "_cT
noremap cF "_cF
noremap x "_x

"unmap <m-l>
"unmap <m-h>
nmap <silent> <m-l> :wincmd l<CR>
nmap <silent> <m-h> :wincmd h<CR>

" Yank line
nnoremap yl "+^y$

" [g]o last [c]ursor position
noremap <leader>gc g`"zz

" [s]peed [s]ave
noremap <leader>ss :w<CR>

" [v]im config [r]eload
noremap <leader>vr :so ~/.config/nvim/init.vim<CR>

" or :set syntax?
" [s]yntax
map <leader>sh :set filetype=html<CR>
map <leader>sm :set filetype=markdown<CR>
map <leader>sj :set filetype=json<CR>
map <leader>sJ :set filetype=js<CR>

" [F]ormat
map <leader>Fh :set filetype=html <bar> :%!prettier --parser html<CR>

" (G[x] becomes accord beginning to [G]o somewhere) which is singular in file
noremap GG G

" GD - [Go] to export [D]efault
map GD /export default<CR>

" Gc - [G]o Vue [c]ss style
map Gt /^<template<CR>

" Gc - [G]o Vue [c]ss style
map Gc /^<style<CR>

" Gc - [G]o Vue [c]ss style
map Gc /^<style<CR>

" Next/previous sql create [t]able
map ]t /\<CREATE TABLE<CR><Esc>ww
map [t ?\<CREATE TABLE<CR>n<Esc>ww

" Next/previous json [n]ame key
map ]n /["']name["']<CR><Esc>W
map [n ?["']name["']<CR>n<Esc>W

" [r]un [s]ql2json
vnoremap <leader>rs :'<,'>!$HOME/scripts/sql2json.ts<CR>

" } / {  - select block of text instead of space between blocks
noremap <A-m> }
noremap <A-n> {

noremap } }}{j
noremap { {{j

" vertical inverse: k <-> j
noremap j k
noremap k j

noremap K J
noremap J kJ

" Next/previous heading
map <M-f> /^#<CR>
map <M-r> ?^#<CR>

" Next/previous tab
noremap <M-k> :bnext<CR>
noremap <M-j> :bprevious<CR> 
