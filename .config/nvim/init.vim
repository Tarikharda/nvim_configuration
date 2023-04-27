:set number
:set relativenumber
:set autoindent
:set tabstop=4
:set shiftwidth=4
:set smarttab
:set softtabstop=4
:set guifont=Ubuntu\ Mono\ 14
:set mouse=a
:set termguicolors
set expandtab
"au ColorScheme * hi Normal ctermbg=none guibg=none
"au ColorScheme myspecialcolors hi Normal ctermbg=red guibg=red

call plug#begin()

Plug 'http://github.com/tpope/vim-surround' " Surrounding ysw)
Plug 'https://github.com/preservim/nerdtree' " NerdTree
Plug 'https://github.com/tpope/vim-commentary' " For Commenting gcc & gc
Plug 'https://github.com/vim-airline/vim-airline' " Status bar
Plug 'https://github.com/lifepillar/pgsql.vim' " PSQL Pluging needs :SQLSetType pgsql.vim
Plug 'https://github.com/ap/vim-css-color' " CSS Color Preview
Plug 'https://github.com/rafi/awesome-vim-colorschemes' " Retro Scheme
Plug 'https://github.com/ryanoasis/vim-devicons' " Developer Icons
Plug 'https://github.com/tc50cal/vim-terminal' " Vim Terminal
Plug 'https://github.com/preservim/tagbar' " Tagbar for code navigation
Plug 'https://github.com/terryma/vim-multiple-cursors' " CTRL + N for multiple cursors
Plug 'https://github.com/udalov/kotlin-vim'
Plug 'https://github.com/ellisonleao/gruvbox.nvim'
Plug 'https://github.com/jiangmiao/auto-pairs'
Plug 'Chiel92/vim-autoformat'
Plug 'tpope/vim-commentary'
Plug 'arzg/vim-colors-xcode' "Theme xcode for nvim 
Plug 'dangerousScript/gruber-darker-nvim'
Plug 'nathanaelkane/vim-indent-guides' "auto indent 
Plug 'neoclide/coc.nvim', {'branch': 'release'}
Plug 'luochen1990/rainbow'
Plug 'lukas-reineke/indent-blankline.nvim'

set encoding=UTF-8
call plug#end()
nnoremap <C-f> :NERDTreeFocus<CR>
nnoremap <C-n> :NERDTree<CR>
nnoremap <C-t> :NERDTreeToggle<CR>
nnoremap <C-l> :call CocActionAsync('jumpDefinition')<CR>
nnoremap <Leader>\f :Autoformat<CR>
nmap <F8> :TagbarToggle<CR>
nnoremap <C-y> "+y
vnoremap <C-y> "+y
nnoremap <C-p> "+p
vnoremap <C-p> "+p
" Use Tab and Shift-Tab to navigate the completion list
inoremap <expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
:set completeopt-=preview " For No Previews
"fv colors schemes
":colorscheme jellybeans
":colorscheme onehalflight
:colorscheme gruvbox
":colorscheme gruberdarker
":colorscheme tir_black 
"colorscheme xcodedarkhc

"for indent setting 
"let g:indent_guides_enable_on_vim_startup = 1
"hi IndentGuidesOdd  guibg=darkgrey   ctermbg=3
"hi IndentGuidesEven guibg=dark ctermbg=4

let g:NERDTreeDirArrowExpandable="+"
let g:NERDTreeDirArrowCollapsible="~"
let g:airline_powerline_fonts = 1

if !exists('g:airline_symbols')
let g:airline_symbols = {}
endif

" airline symbols
let g:airline_left_sep = ''
let g:airline_left_alt_sep = ''
let g:airline_right_sep = ''
let g:airline_right_alt_sep = ''
let g:airline_symbols.branch = ''
let g:airline_symbols.readonly = ''
let g:airline_symbols.linenr = ''
"inoremap <expr> <Tab> pumvisible() ? coc#_select_confirm() : "<Tab>"
