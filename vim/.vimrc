set tabstop=4
set smarttab
set hidden
set autoindent
set shiftwidth=4
set number
set backupcopy=yes
set noundofile
filetype plugin indent on
syntax on
set showcmd

let mapleader = " "

function! UpdateCodexContext()
    if &buftype !=# '' || empty(expand('%:p'))
        return
    endif

    let dir = expand('~/.vim/codex')
    call mkdir(dir, 'p', 0700)

    let context = {
        \ 'file': expand('%:p'),
        \ 'language': &filetype,
        \ 'cursor_line': line('.'),
        \ 'cursor_column': col('.'),
        \ 'modified': &modified,
        \ 'code': getline(1, '$')
        \ }

    call writefile([json_encode(context)], dir . '/context.json')
endfunction

augroup CodexContext
    autocmd!
    autocmd BufEnter,CursorHold,CursorHoldI,BufWritePost * call UpdateCodexContext()
augroup END

" Note: Make sure the function is defined before `vim-buffet` is loaded.
function! g:BuffetSetCustomColors()
  hi! BuffetCurrentBuffer cterm=NONE ctermbg=5 ctermfg=8 guibg=#00FFFF guifg=#000000
      hi! BuffetBuffer guibg=#01969E guifg=#ffffff
	  hi! BuffetActiveBuffer guibg=#01969E guifg=#ffffff
	  hi! BuffetTab guibg=#01969E guifg=#FFFFFF
endfunction


let g:buffet_tab_icon = '󰓩'

call plug#begin()
	Plug 'puremourning/vimspector'
    Plug 'Raimondi/delimitMate'
    Plug 'alvan/vim-closetag'
    Plug 'sonph/onehalf', { 'rtp': 'vim' }
    Plug 'lervag/vimtex'
    Plug 'SirVer/ultisnips'
	Plug 'dracula/vim', {'name': 'dracula'}
	Plug 'preservim/nerdtree'
	Plug 'ghifarit53/tokyonight-vim'
	Plug 'neoclide/coc.nvim', {'branch': 'release'}
	Plug 'ryanoasis/vim-devicons'
	Plug 'vim-airline/vim-airline'
	Plug 'bagrat/vim-buffet'
	Plug 'octol/vim-cpp-enhanced-highlight'
call plug#end()

" C++ syntax highlights
let g:cpp_class_scope_highlight = 1
let g:cpp_member_variable_highlight = 1
let g:cpp_class_decl_highlight = 1
let g:cpp_experimental_template_highlight = 1
let g:cpp_concepts_highlight = 1

"nerdtree customizations
function! NavigateWindow(direction)
    let previous = win_getid()

    execute 'wincmd ' . a:direction

    if &filetype ==# 'nerdtree'
        call win_gotoid(previous)
    endif
endfunction

nnoremap <C-w>h :call NavigateWindow('h')<CR>
nnoremap <C-w>j :call NavigateWindow('j')<CR>
nnoremap <C-w>k :call NavigateWindow('k')<CR>
nnoremap <C-w>l :call NavigateWindow('l')<CR>

nnoremap <leader>e :NERDTreeFocus<CR>

augroup NERDTreeAutoClose
    autocmd!
    autocmd BufEnter *
        \ if tabpagenr('$') == 1
        \ && winnr('$') == 1
        \ && exists('b:NERDTree')
        \ && b:NERDTree.isTabTree()
        \ | call feedkeys(":quit\<CR>:\<BS>")
        \ | endif
augroup END

function! CycleWindow(direction)
    let initial = win_getid()

    execute 'wincmd ' . a:direction

    while &filetype ==# 'nerdtree' && win_getid() != initial
        execute 'wincmd ' . a:direction
    endwhile
endfunction

nnoremap <C-w>w :call CycleWindow('w')<CR>
nnoremap <C-w>W :call CycleWindow('W')<CR>
nnoremap <C-w><C-w> :call CycleWindow('w')<CR>

" Custom mappings
let mapleader = " "

function! ToggleTerminal()
    if &buftype ==# 'terminal'
        hide
        return
    endif

    " Find an existing terminal buffer
    for buf in range(1, bufnr('$'))
        if bufexists(buf) && getbufvar(buf, '&buftype') ==# 'terminal'
            execute 'botright 10split'
            execute 'buffer ' . buf
            return
        endif
    endfor

    " Otherwise create a new terminal
    botright terminal ++rows=10
endfunction

nnoremap <leader>t :call ToggleTerminal()<CR>
tnoremap <leader>t <C-W>:call ToggleTerminal()<CR>

let g:closetag_filenames = '*.html,*.xhtml,*.phtml,*.js'
let g:closetag_xhtml_filenames = '*.xhtml,*.jsx,*.js'

" Vimtex plugins
let g:vimtex_view_method = 'zathura'
let g:vimtex_quickfix_mode=0
let g:tex_flavor='latex'
set conceallevel=1

" let g:airline_theme='onehalfdark'
set cursorline
set cursorlineopt=number

set termguicolors

let g:tokyonight_style = 'night' " available: night, storm
let g:tokyonight_enable_italic = 1
let g:tokyonight_transparent_background = 1
colorscheme tokyonight

" =====================================
" Tokyo Night Transparent Background
" =====================================

" Main editor
highlight Normal guibg=NONE ctermbg=NONE
highlight NormalNC guibg=NONE ctermbg=NONE
highlight NonText guibg=NONE ctermbg=NONE
highlight EndOfBuffer guibg=NONE ctermbg=NONE

" Line numbers and gutter
highlight LineNr guibg=NONE ctermbg=NONE
highlight CursorLineNr guibg=NONE ctermbg=NONE
highlight SignColumn guibg=NONE ctermbg=NONE
highlight FoldColumn guibg=NONE ctermbg=NONE

" Cursor line - remove background highlighting
highlight CursorLine guibg=NONE ctermbg=NONE gui=NONE cterm=NONE
highlight CursorLineNr guibg=NONE ctermbg=NONE gui=NONE cterm=NONE

" Status bar - remove reverse highlighting
highlight StatusLine guibg=NONE ctermbg=NONE gui=NONE cterm=NONE
highlight StatusLineNC guibg=NONE ctermbg=NONE gui=NONE cterm=NONE

" Tab bar
highlight TabLine guibg=NONE ctermbg=NONE gui=NONE cterm=NONE
highlight TabLineFill guibg=NONE ctermbg=NONE gui=NONE cterm=NONE
highlight TabLineSel guibg=NONE ctermbg=NONE gui=NONE cterm=NONE

" Split separators
highlight VertSplit guibg=NONE ctermbg=NONE gui=NONE cterm=NONE
highlight WinSeparator guibg=NONE ctermbg=NONE gui=NONE cterm=NONE

" Popup autocomplete
highlight Pmenu guibg=NONE ctermbg=NONE
highlight PmenuSbar guibg=NONE ctermbg=NONE
highlight PmenuThumb guibg=NONE ctermbg=NONE

" Ultisnips directory
set rtp+=~/.vim
let g:UltiSnipsExpandTrigger="<tab>"
let g:UltiSnipsJumpForwardTrigger="<tab>"
let g:UltiSnipsJumpBackwardTrigger="<c-z>"
let g:UltiSnipsSnippetDirectories=['UltiSnips', "CurrentCourse"]

" Other options
set modeline

nnoremap <C-n> :NERDTreeToggle<CR>
nnoremap <Tab> :bnext<CR>
nnoremap <S-Tab> :bprev<CR>

" ==============================
" CoC Autocomplete
" ==============================

filetype plugin indent on 			" Enable filetype detection
set completeopt=menuone,noselect  	" Show autocomplete menu
set showcmd 		 				" Show partially typed Vim commands
set laststatus=2					" Always show status bar
syntax on 							" Enable syntax highlighting

let g:coc_node_path = '/home/hashim/.nvm/versions/node/v26.13.0/bin/node'

" Tab selects next suggestion
inoremap <silent><expr> <Tab>
      \ coc#pum#visible() ? coc#pum#next(1) : "\<Tab>"

" Shift+Tab selects previous suggestion
inoremap <silent><expr> <S-Tab>
      \ coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"

" Enter confirms autocomplete suggestion
inoremap <silent><expr> <CR>
      \ coc#pum#visible() ? coc#pum#confirm() : "\<CR>"

" Show documentation with K
nnoremap <silent> K :call CocActionAsync('doHover')<CR>

" Go to definition
nmap <silent> gd <Plug>(coc-definition)

" Find references
nmap <silent> gr <Plug>(coc-references)

" Rename symbol
nmap <silent> <leader>rn <Plug>(coc-rename)

" Default script run 
nnoremap <F1> :w<CR>:!pandoc "%" -s -o "%:r.html"
nnoremap <F5> :wa<CR>:!~/.local/bin/build %:p:S<CR>
nnoremap <F6> :wa<CR>:!~/.local/bin/run %:p:S<CR>
nnoremap <F7> :wa<CR>:!~/.local/bin/debug %:p:S<CR>

" Vimspector properties
let g:vimspector_enable_mappings = ''

" Debug session
nmap <leader>dc <Plug>VimspectorContinue
nmap <leader>dp <Plug>VimspectorPause
nmap <leader>ds <Plug>VimspectorStop
nmap <leader>dr :wa<CR>:!~/.local/bin/debug %:p:S<CR><Plug>VimspectorRestart
nmap <leader>dq :VimspectorReset<CR>

" Breakpoints and stepping
nmap <F9>  <Plug>VimspectorToggleBreakpoint
nmap <F10> <Plug>VimspectorStepOver
nmap <F11> <Plug>VimspectorStepInto
nmap <F12> <Plug>VimspectorStepOut

" Transparent filename/status bar
highlight StatusLine guibg=NONE ctermbg=NONE gui=NONE cterm=NONE
highlight StatusLineNC guibg=NONE ctermbg=NONE gui=NONE cterm=NONE
highlight StatusLineTerm guibg=NONE ctermbg=NONE gui=NONE cterm=NONE
highlight StatusLineTermNC guibg=NONE ctermbg=NONE gui=NONE cterm=NONE
 
" Prevent reverse highlighting
set statusline=%f\ %m%r%h%w\ [%{&filetype}]\ %=%l:%c
