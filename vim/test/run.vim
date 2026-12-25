" Run from the vim folder: vim -Nu NONE -es -S test/run.vim
set encoding=utf-8 nomore
let &runtimepath = getcwd() . ',' . &runtimepath
runtime plugin/arteontools.vim

function! s:edit(command, before, after, ...) abort
  enew!
  call setline(1, split(a:before, "\n", 1))
  call cursor(1, get(a:, 1, 1))
  silent! execute a:command
  call assert_equal(split(a:after, "\n", 1), getline(1, '$'), a:command . ' on ' . a:before)
endfunction

let vectors = json_decode(join(readfile('../haxe/test/vectors.json'), "\n"))
call assert_equal(123, len(vectors))
for v in vectors
  let options = {'lang': v.Lang, 'theme': v.Theme, 'color': v.Color, 'corners': v.Corners, 'text': v.Text,
        \ 'border': v.Border, 'height': v.Height, 'credit': v.Credit}
  let html = ''
  let url = ''
  try
    let html = arteontools#html(v.Slug, options)
    let url = arteontools#url(v.Slug, options)
  catch /^arteontools:/
  endtry
  call assert_equal(v.Fails ? '' : v.HTML, html)
  call assert_equal(v.Fails ? '' : v.URL, url)
endfor
call assert_equal(18, len(arteontools#languages()))
call assert_true(len(arteontools#tools('en')) > 300)
call assert_equal([], arteontools#tools('xx'))

call s:edit('%ArteonRem', 'margin: 16px -8px 0px .5px 24PX', 'margin: 1rem -0.5rem 0rem 0.0313rem 1.5rem')
call s:edit('%ArteonRem', "a: 20px\nb: 15.0px\nc: red", "a: 1.25rem\nb: 0.9375rem\nc: red")
call s:edit('ArteonRem', 'margin: 16px 24px;', 'margin: 1rem 24px;', 9)
call s:edit('ArteonRem', 'margin: 16px 24px;', 'margin: 16px 1.5rem;', 17)
call s:edit('ArteonRem', 'margin: 16px 24px;', 'margin: 16px 24px;', 3)
call s:edit('ArteonRem', 'Größe:16px', 'Größe:1rem', 10)
call s:edit('ArteonRem', '', '')
for text in ['px', '16 px', '16pxx', '.col-16px', '--gap-16px', '#12px', 'a16px', 'img-20px.png', '20px.png', '1e3px', '$16px', '1.2.3px', '16rem']
  call s:edit('%ArteonRem', text, text)
endfor
call s:edit('%ArteonPx', '1rem 1.5rem -.5rem 0rem 1em 3px', '16px 24px -8px 0px 1em 3px')
let g:arteontools_root_size = 10
call s:edit('%ArteonRem', '16px', '1.6rem')
let g:arteontools_root_size = 12.5
call s:edit('%ArteonRem', '25px', '2rem')
for wrong in [0, -16, 1001, 'abc', [], 0.5]
  unlet g:arteontools_root_size
  let g:arteontools_root_size = wrong
  call s:edit('%ArteonRem', '16px', '16px')
endfor
unlet g:arteontools_root_size

call assert_equal(['#1d4ed8', '#ffffff'], arteontools#colors_in('color:#1D4ED8;background:#fff;'))
call assert_equal([], arteontools#colors_in('#12345 #1234 #ggg #fffx #11223344 #abc-header'))
call assert_equal('21.00', printf('%.2f', arteontools#contrast_ratio('#000000', '#ffffff')))
for [colors, expected] in [
      \ ['#767676 #fff', '4.54:1. Passes WCAG AA for any'], ['#777 #fff', '4.47:1. Passes WCAG AA only'],
      \ ['#ccc #fff', '1.60:1. Fails'], ['#000 #fff', '21.00:1. Passes WCAG AA and AAA'],
      \ ['#fff', 'Give two'], ['red blue', 'Give two'], ['#fff #000 #111', 'Give two']]
  call assert_match(expected, execute('ArteonContrast ' . colors))
endfor
enew!
call setline(1, 'color: #ffffff; background: #1d4ed8')
call assert_match('6.70:1', execute('ArteonContrast'))

call s:edit('ArteonWidget px-to-rem lang=de theme=dark script', '  <p>', "  <p>\n  "
      \ . arteontools#html('px-to-rem', {'lang': 'de', 'theme': 'dark'})
      \ . "\n  <script src=\"https://arteontools.com/embed.js\" defer></script>")
for wrong in ['nothing', 'px-to-rem lang=xx', 'px-to-rem lang', 'px-to-rem theme=pink', 'px-to-rem height=5', 'px-to-rem height=abc', 'px-to-rem border=1', 'px-to-rem =', 'px-to-rem color=<b>']
  call s:edit('ArteonWidget ' . wrong, '<p>', '<p>')
endfor
call assert_true(index(arteontools#complete('px-to', 'ArteonWidget px-to', 18), 'px-to-rem') >= 0)
call assert_equal(['theme=light', 'theme=dark', 'theme=auto'], arteontools#complete('theme', 'ArteonWidget px-to-rem theme', 28))

call assert_equal('', v:errmsg)
call writefile(empty(v:errors) ? ['All tests passed'] : v:errors, '/dev/stdout')
execute empty(v:errors) ? 'qall!' : 'cquit!'
