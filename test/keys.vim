" keys.vim - the vimrc's settings and keys, typed as from the keyboard
" (feedkeys) in a vim started the usual way in the throwaway home. Run by
" run.sh, which reads the failures this writes to $WORKMAC_TEST_OUT.
" pbcopy and pbpaste are the real ones, which run.sh puts on the ruler
" pasteboard, so what you have copied is never touched.

" Run once vim has finished starting: netrw, which lists a folder for
" Space e e, does nothing before that point.
if !v:vim_did_enter
  execute 'autocmd VimEnter * ++nested ++once source ' . fnameescape(expand('<sfile>:p'))
  finish
endif

let s:out = $WORKMAC_TEST_OUT

function! s:Lines(...) abort
  silent %delete _
  call setline(1, a:000)
  call cursor(1, 1)
endfunction

" What is on the ruler pasteboard, and a way to put text there: the real
" tools by their full path, not through the keys under test.
function! s:Clip() abort
  return system('/usr/bin/pbpaste -pboard ruler')
endfunction

function! s:SetClip(text) abort
  call system('/usr/bin/pbcopy -pboard ruler', a:text)
endfunction

" Type keys as from the keyboard, maps included. (:normal cannot start with
" a space, and every Space key does.)
function! s:Type(keys) abort
  call feedkeys(a:keys, 'tx')
endfunction

" ---- start-up and settings --------------------------------------------------
call assert_equal('', v:errmsg, 'start-up left an error')
call assert_match('/\.config/work-mac/vimrc$', get(filter(split(execute('scriptnames'), "\n"), 'v:val =~# "work-mac/vimrc"'), 0, ''), 'the vimrc was read')
call assert_equal(0, &compatible)
call assert_equal('', &mouse, 'mouse')
call assert_equal(1, &number)
call assert_equal(1, &cursorline)
call assert_equal(2, &laststatus)
call assert_equal(1, &ignorecase)
call assert_equal(1, &smartcase)
call assert_equal(1, &expandtab)
call assert_equal(4, &shiftwidth)
call assert_equal(4, &softtabstop)
call assert_equal(1, &autoindent)
call assert_equal(1, &wildmenu)
call assert_equal('all', &belloff)
call assert_equal(1, &incsearch, 'defaults.vim was read')
call assert_equal(1, exists('g:syntax_on'), 'syntax colors')
call assert_equal('habamax', get(g:, 'colors_name', ''))
call assert_equal('NORMAL', WorkMacMode())
call assert_match('WorkMacMode', &statusline)

" ---- Space w ------------------------------------------------------------------
let s:file = fnamemodify(tempname(), ':p')
execute 'edit ' . fnameescape(s:file)
call s:Lines('saved by Space w')
call s:Type("\<Space>w")
call assert_equal(['saved by Space w'], readfile(s:file), 'Space w')
call assert_equal(0, &modified)

" ---- Space d and x keep what was copied ---------------------------------------
call s:Lines('one', 'two', 'three')
call s:Type("yy")
2
call s:Type("\<Space>dd")
call assert_equal(['one', 'three'], getline(1, '$'), 'Space d d')
call assert_equal("one\n", @", 'Space d left the copy alone')
call s:Type("ggVj\<Space>d")
call assert_equal([''], getline(1, '$'), 'Space d on a selection')
call assert_equal("one\n", @", 'Space d on a selection left the copy alone')

call s:Lines('one', 'two')
call s:Type("yy")
call s:Type("jx")
call assert_equal(['one', 'wo'], getline(1, '$'), 'x')
call assert_equal("one\n", @", 'x left the copy alone')

" ---- Space r ------------------------------------------------------------------
call s:Lines('cat sat', 'a cat, concat')
call s:Type("\<Space>rdog\<CR>")
call assert_equal(['dog sat', 'a dog, concat'], getline(1, '$'), 'Space r')

" ---- splits -------------------------------------------------------------------
only
call s:Type("\<Space>sv")
call assert_equal(2, winnr('$'), 'Space s v')
call assert_equal('row', winlayout()[0], 'Space s v is side by side')
call s:Type("\<Space>sx")
call assert_equal(1, winnr('$'), 'Space s x')
call s:Type("\<Space>sh")
call assert_equal('col', winlayout()[0], 'Space s h is stacked')
let s:here = winnr()
call s:Type("\<Space>\<Right>")
call assert_notequal(s:here, winnr(), 'Space Right')
call s:Type("\<Space>\<Left>")
call assert_equal(s:here, winnr(), 'Space Left')
call s:Type("\<Space>\<Down>")
call assert_notequal(s:here, winnr(), 'Space Down')
call s:Type("\<Space>\<Up>")
call assert_equal(s:here, winnr(), 'Space Up')
call s:Type("\<C-j>")
call assert_notequal(s:here, winnr(), 'Ctrl j')
call s:Type("\<C-k>")
call assert_equal(s:here, winnr(), 'Ctrl k')
only

" ---- the Mac clipboard ----------------------------------------------------------
call s:Lines('alpha', 'beta', 'gamma')
2
call s:Type("\<Space>cy")
call assert_equal("beta\n", s:Clip(), 'Space c y copies the line')
call s:Type("ggvjl\<Space>cy")
call assert_equal("alpha\nbe", s:Clip(), 'Space c y copies the selection')

call s:SetClip("from the clipboard\n")
call s:Lines('one', 'two')
call s:Type("\<Space>cp")
call assert_equal(['one', 'from the clipboard', 'two'], getline(1, '$'), 'Space c p, whole lines go below')
call s:Type("gg\<Space>cP")
call assert_equal(['from the clipboard', 'one', 'from the clipboard', 'two'], getline(1, '$'), 'Space c P')
call s:SetClip('X')
call s:Lines('ab')
call s:Type("\<Space>cp")
call assert_equal(['aXb'], getline(1, '$'), 'Space c p, a few letters go after the cursor')

" letters outside ASCII, both ways
call s:Lines('café, naïve, 日本語')
call s:Type("\<Space>cy")
call assert_equal("café, naïve, 日本語\n", s:Clip(), 'Space c y keeps accented and non-Latin letters')
call s:SetClip("é ü 語\n")
call s:Lines('one')
call s:Type("\<Space>cp")
call assert_equal(['one', 'é ü 語'], getline(1, '$'), 'Space c p keeps them too')

call s:Type("\<Space>fp")
call assert_equal(s:file, s:Clip(), 'Space f p copies the path')

" ---- J and K on a selection -----------------------------------------------------
call s:Lines('one', 'two', 'three')
call s:Type("ggVJ\<Esc>")
call assert_equal(['two', 'one', 'three'], getline(1, '$'), 'J moves the selected line down')
call s:Type("VK\<Esc>")
call assert_equal(['one', 'two', 'three'], getline(1, '$'), 'K moves it back up')
call s:Type("ggVjJ\<Esc>")
call assert_equal(['three', 'one', 'two'], getline(1, '$'), 'J moves two selected lines')
call s:Type("ggVK\<Esc>")
call assert_equal(['three', 'one', 'two'], getline(1, '$'), 'K on the first line changes nothing')
call s:Type("GVJ\<Esc>")
call assert_equal(['three', 'one', 'two'], getline(1, '$'), 'J on the last line changes nothing')

" ---- moving and searching -------------------------------------------------------
call s:Lines('foo', 'bar', 'foo', 'bar', 'foo')
let @/ = 'foo'
call s:Type("n")
call assert_equal(3, line('.'), 'n')
call s:Type("n")
call assert_equal(5, line('.'), 'n again')
call s:Type("N")
call assert_equal(3, line('.'), 'N')

silent %delete _
call setline(1, map(range(1, 300), 'v:val % 100 == 0 ? "foo" : "bar"'))
call cursor(1, 1)
call s:Type("n")
call assert_equal(100, line('.'), 'n in a long file')
call assert_equal((winheight(0) + 1) / 2, winline(), 'n lands mid screen')
call s:Type("n")
call s:Type("N")
call assert_equal(100, line('.'), 'N in a long file')
call assert_equal((winheight(0) + 1) / 2, winline(), 'N lands mid screen')

silent %delete _
call setline(1, range(1, 300))
call cursor(1, 1)
call s:Type("\<C-d>")
let s:down = line('.')
call assert_true(s:down > 1, 'Ctrl d')
call s:Type("\<C-d>")
call assert_equal((winheight(0) + 1) / 2, winline(), 'Ctrl d lands mid screen')
call s:Type("\<C-u>")
call s:Type("\<C-u>")
call assert_true(line('.') < s:down, 'Ctrl u')
call s:Type("\<S-Down>")
call assert_equal(s:down, line('.'), 'Shift Down goes as far as Ctrl d')
call s:Type("\<S-Up>")
call assert_true(line('.') < s:down, 'Shift Up')

" ---- pickers --------------------------------------------------------------------
silent write
call s:Type("\<Space>ee")
call assert_equal('netrw', &filetype, 'Space e e lists the folder')
execute 'edit ' . fnameescape(s:file)
call s:Type("\<Space>ef")
call assert_equal('netrw', &filetype, 'Space e f lists the folder of this file')
execute 'edit ' . fnameescape(s:file)
let s:first = bufnr('%')
enew
call s:Type("\<Space>fb" . s:first . "\<CR>")
call assert_equal(s:first, bufnr('%'), 'Space f b switches to the file by its number')
enew
let v:oldfiles = [s:file]
call s:Type("\<Space>fr1\<CR>")
call assert_equal(s:file, expand('%:p'), 'Space f r opens the recent file by its number')

" ---- Space ? names every Space key that is mapped, and no other -------------------
let s:list = execute('call s:Type("\<Space>?")')
call assert_match('Space w \+Save now', s:list, 'Space ? prints the list')
for s:key in ['w', 'd', 'r', 'sv', 'sh', 'sx', 'ee', 'ef', 'fb', 'fr', 'fp', 'cy', 'cp', '?']
  call assert_notequal('', maparg('<Space>' . s:key, 'n'), 'Space ' . s:key . ' is mapped')
  call assert_match('\nSpace \V' . join(split(s:key, '\zs'), ' ') . ' ', s:list, 'Space ' . s:key . ' is in the list')
endfor
call assert_notequal('', maparg('<Space>cP', 'n'), 'Space c P is mapped')
let s:mapped = filter(split(execute('nmap <Space>'), "\n"), 'v:val =~# "<Space>"')
call assert_equal(20, len(s:mapped), 'the count of Space keys in normal mode: ' . string(s:mapped))

call writefile(v:errors, s:out)
qall!
