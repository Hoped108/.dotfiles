" Updated by: GPT-6 (Codex); 保留原设置，将撤销数据移出仓库。
" --- General Settings ---
set background=dark
set autoread       " Reload files cahnged outside Vim 

set mouse=a        " set mouse on in all mode

syntax on

" --- UX & Visuals ---
set number         " Show line numbers
set relativenumber " Relative line numbers for quick motions
set cursorline

" 缩进：Tab 显示为两列；按 Tab 时实际插入空格。
set tabstop=2
set shiftwidth=2  " 执行 >> / << 缩进或者退回时增减 2 个空格
set softtabstop=2 " 插入模式按Tab/Backspace时，一次处理 2 个空格
set expandtab     " 按下Tab自动插入空格，而不是 \t
set autoindent    " 换行时保持个上一行相同的缩进级别
set smartindent

" 搜索：输入时即时匹配；默认忽略大小写，模式中出现大写字母时区分大小写。
set hlsearch
set incsearch
set ignorecase
set smartcase

" 需要 +clipboard 的构建才能生效（Ubuntu: vim-gtk3 / vim-athena；vim.basic 是 -clipboard，
" 此时这一行会被静默忽略）。WSLg 下 X11 剪贴板会桥到 Windows。
set clipboard=unnamedplus

" Vim 内置插入补全的候选来源：当前 buffer、其他窗口、已加载 buffer 和
" include 文件。Ctrl-n打开补全菜单，Cn向下，Cp向上选择，Cy
" 确认选择，Ce取消补全，恢复原来输入
set complete=.,w,b,i
set completeopt=menuone,noselect,noinsert,preview

" 始终显示底部状态栏。Airline 加载后可能接管它；这里的定义是内置后备方案。
set laststatus=2
set showmode

function! CurrentMode() abort
    let l:mode = mode()
    if l:mode ==# 'n'
        return 'NORMAL'
    elseif l:mode ==# 'i'
        return 'INSERT'
    elseif l:mode ==# 'v'
        return 'VISUAL'
    elseif l:mode ==# 'V'
        return 'V-LINE'
    elseif l:mode ==# "\<C-v>"
        return 'V-BLOCK'
    elseif l:mode ==# 'R'
        return 'REPLACE'
    elseif l:mode ==# 'c'
        return 'COMMAND'
    endif
    return 'OTHER'
endfunction

set statusline=%#StatusLine#
set statusline+=\ %{CurrentMode()}
set statusline+=\ \|\ %f
set statusline+=%m
set statusline+=%=
set statusline+=line\ %l/%L
set statusline+=\ \|\ col\ %c
set statusline+=\ \|\ %p%%

" 可选实验：用 Tab 在 Vim 内置补全菜单中移动。
" 在理解默认补全行为之前保持禁用。
"function! CheckBackspace() abort
"    let l:col = col('.') - 1
"    return !l:col || getline('.')[l:col - 1] =~# '\s'
"endfunction
"inoremap <expr> <Tab> pumvisible() ? "\<C-n>" : CheckBackspace() ? "\<Tab>" : "\<C-n>"
"inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"

set colorcolumn=100
set splitbelow
set splitright
set pumheight=10 " 设置C-n显示的菜单的高度
set scrolloff=10

" 修改过的buffer不保存也可以先切换
set hidden

" --- Persistent Undo & History ---
set history=1000  " Command history depth
if has('persistent_undo')
  let s:undo_dir = expand('~/.local/state/vim/undo')  " s: local variable
  if !isdirectory(s:undo_dir)
    call mkdir(s:undo_dir, 'p', 0700)
  endif
  let &undodir = s:undo_dir . '//' " ensure each file gets a unique, collisions-free name
  set undofile " 永久撤销，关闭vim后仍可撤销
endif

" 判断目录是否存在，不存在则使用 'p' 参数递归创建父目录
"if !isdirectory(s:undo_dir)
"    call mkdir(s:undo_dir, 'p')
"endif

" 确保开启持久撤销并将路径赋值给 undodir
"let &undodir = s:undo_dir . '//'

" --- Backup & Swap Files ---
set nobackup                " 不生成带有 ~ 结尾的冗余备份文件
set nowritebackup
set noswapfile              " 禁用 .swp 临时文件（现代环境下多数依靠 Git 和自动存盘）

" --- Filetype Specific Overrides ---
augroup filetype_overrides
  autocmd!
  " C/C++：与 NEMU/abstract-machine 里现有代码一致用 2 空格（Vim 的 C 风格默认是 8）。
  " ftplugin/c.vim 不设置缩进宽度，这里显式写定，以免以后改全局 tabstop 时被带跑；
  " expandtab 沿用全局设置。'smartindent' 在 'cindent' 打开时不起作用，不用单独关。
  autocmd FileType c,cpp setlocal cindent shiftwidth=2 tabstop=2 softtabstop=2
  autocmd FileType make setlocal noexpandtab shiftwidth=4 tabstop=4
  autocmd BufRead, BufNewFile *.ld,*.lds setlocal filetype=ld
augroup END
