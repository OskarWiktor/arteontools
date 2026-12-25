" ArteonTools for Vim. See :help arteontools
scriptencoding utf-8

let s:origin = 'https://arteontools.com'
let s:catalog_file = expand('<sfile>:p:r') . '.tsv'
let s:choices = {
      \ 'color': ['default', 'blue', 'violet', 'red', 'orange', 'pink', 'graphite'],
      \ 'corners': ['rounded', 'square'],
      \ 'text': ['normal', 'large'],
      \ 'theme': ['light', 'dark', 'auto'],
      \ }
let s:switches = ['border', 'credit', 'script']
let s:default_height = 640
let s:min_height = 200
let s:max_height = 3000

" --- px and rem -------------------------------------------------------------

" Converts every value in a range of lines, or the one under the cursor when
" the command was called without a range.
function! arteontools#convert(unit, has_range, first, last) abort
  let root = s:root_size()
  if root <= 0
    return s:error('g:arteontools_root_size must be a number from 1 to 1000')
  endif
  let [first, last] = a:has_range ? [a:first, a:last] : [line('.'), line('.')]
  let changed = 0
  for number in range(first, last)
    let text = getline(number)
    let result = a:has_range
          \ ? arteontools#convert_text(text, a:unit, root)
          \ : s:convert_under_cursor(text, a:unit, root)
    if result !=# text
      call setline(number, result)
      let changed += 1
    endif
  endfor
  if changed == 0
    let from = a:unit ==# 'rem' ? 'px' : 'rem'
    return s:error('No ' . from . ' value ' . (a:has_range ? 'in these lines' : 'under the cursor'))
  endif
endfunction

function! arteontools#convert_text(text, unit, root) abort
  return substitute(a:text, s:length_pattern(a:unit), {m -> s:convert_number(m[1], a:unit, a:root)}, 'g')
endfunction

function! s:convert_under_cursor(text, unit, root) abort
  let cursor = col('.') - 1
  let start = 0
  while 1
    let [match, from, to] = matchstrpos(a:text, s:length_pattern(a:unit), start)
    if from < 0
      return a:text
    endif
    if from <= cursor && cursor < to
      return strpart(a:text, 0, from) . arteontools#convert_text(match, a:unit, a:root) . strpart(a:text, to)
    endif
    let start = to
  endwhile
endfunction

" A number with the unit that is not a part of a longer name or number.
function! s:length_pattern(unit) abort
  let from = a:unit ==# 'rem' ? 'px' : 'rem'
  return '\c\%([[:alnum:]_.#$-]\)\@1<!\([+-]\?\%(\d\+\.\?\d*\|\.\d\+\)\)' . from . '\%([[:alnum:]_.-]\)\@!'
endfunction

function! s:convert_number(number, unit, root) abort
  let number = substitute(a:number, '^\([+-]\?\)\.', '\10.', '')
  let value = str2float(number)
  let value = a:unit ==# 'rem' ? value / a:root : value * a:root
  " Printing the rounded value removes the sign of a negative zero.
  let text = printf('%.4f', round(value * 10000) / 10000 + 0.0)
  let text = substitute(substitute(text, '0\+$', '', ''), '\.$', '', '')
  return (text ==# '-0' ? '0' : text) . a:unit
endfunction

function! s:root_size() abort
  let size = get(g:, 'arteontools_root_size', 16)
  let is_number = type(size) == v:t_number || type(size) == v:t_float
  return is_number && size >= 1 && size <= 1000 ? size * 1.0 : 0.0
endfunction

" --- Contrast ---------------------------------------------------------------

" Shows the contrast of two colors given as arguments or found in the lines.
function! arteontools#contrast(first, last, colors) abort
  let source = empty(a:colors) ? join(getline(a:first, a:last), "\n") : join(a:colors, ' ')
  let colors = arteontools#colors_in(source)
  if len(colors) != 2
    return s:error('Give two hex colors, for example :ArteonContrast #1d4ed8 #fff')
  endif
  let ratio = arteontools#contrast_ratio(colors[0], colors[1])
  echo printf('%s and %s: %.2f:1. %s', colors[0], colors[1], floor(ratio * 100) / 100, s:contrast_level(ratio))
endfunction

function! arteontools#colors_in(text) abort
  let colors = []
  call substitute(a:text, '#\(\x\{6}\|\x\{3}\)\%([[:alnum:]_-]\)\@!', {m -> add(colors, s:full_hex(m[1]))[-1]}, 'g')
  return colors
endfunction

function! arteontools#contrast_ratio(first, second) abort
  let light = s:luminance(a:first)
  let dark = s:luminance(a:second)
  if light < dark
    let [light, dark] = [dark, light]
  endif
  return (light + 0.05) / (dark + 0.05)
endfunction

function! s:contrast_level(ratio) abort
  if a:ratio >= 7.0
    return 'Passes WCAG AA and AAA for any text.'
  elseif a:ratio >= 4.5
    return 'Passes WCAG AA for any text and AAA for large text.'
  elseif a:ratio >= 3.0
    return 'Passes WCAG AA only for large text and interface elements.'
  endif
  return 'Fails WCAG AA.'
endfunction

function! s:full_hex(digits) abort
  let digits = tolower(a:digits)
  return '#' . (len(digits) == 3 ? substitute(digits, '.', '&&', 'g') : digits)
endfunction

function! s:luminance(color) abort
  let [red, green, blue] = map([1, 3, 5], {_, start -> s:linear(str2nr(a:color[start : start + 1], 16) / 255.0)})
  return 0.2126 * red + 0.7152 * green + 0.0722 * blue
endfunction

function! s:linear(channel) abort
  return a:channel <= 0.04045 ? a:channel / 12.92 : pow((a:channel + 0.055) / 1.055, 2.4)
endfunction

" --- Widgets ----------------------------------------------------------------

" Puts the embed code below the cursor. Arguments: the tool name, then
" lang=de, theme=dark, color=blue, corners=square, text=large, height=800,
" border, credit and script in any order.
function! arteontools#widget(arguments) abort
  let options = {}
  for argument in a:arguments[1:]
    let [name; value] = split(argument, '=', 1)
    if index(s:switches, name) >= 0 && empty(value)
      let options[name] = 1
    elseif (has_key(s:choices, name) || name ==# 'lang') && len(value) == 1
      let options[name] = value[0]
    elseif name ==# 'height' && len(value) == 1 && value[0] =~# '^\d\{1,5}$'
      let options.height = str2nr(value[0])
    else
      return s:error('Unknown option ' . argument . '. See :help :ArteonWidget')
    endif
  endfor
  try
    let html = arteontools#html(a:arguments[0], options)
  catch /^arteontools:/
    return s:error(substitute(v:exception, '^arteontools: ', '', ''))
  endtry
  if !&modifiable
    return s:error('This buffer cannot be changed')
  endif
  let lines = [html]
  if get(options, 'script', 0)
    call add(lines, '<script src="' . s:origin . '/embed.js" defer></script>')
  endif
  let indent = matchstr(getline('.'), '^\s*')
  call append(line('.'), map(lines, {_, line -> indent . line}))
endfunction

" Returns the address of a widget. Throws "arteontools: ..." for wrong values.
function! arteontools#url(slug, options) abort
  return s:resolve(a:slug, a:options).src
endfunction

" Returns the HTML of a widget. Everything in it is escaped.
function! arteontools#html(slug, options) abort
  let widget = s:resolve(a:slug, a:options)
  let border = get(a:options, 'border', 0)
  let html = '<div class="arteon-tools-widget" lang="' . widget.lang
        \ . '" dir="' . (widget.lang ==# 'ar' ? 'rtl' : 'ltr') . '">'
        \ . '<iframe src="' . s:escape(widget.src) . '" title="' . s:escape(widget.title)
        \ . '" data-arteon-embed loading="lazy" allow="clipboard-write" style="display:block;width:'
        \ . (border ? 'calc(100% - 2px)' : '100%') . ';height:' . widget.height . 'px;'
        \ . (border ? 'border:1px solid #c9ccc2;border-radius:' . (widget.square ? 0 : 12) . 'px' : 'border:0')
        \ . '"></iframe>'
  if get(a:options, 'credit', 0)
    let [before; after] = split(widget.credit, '{brand}', 1)
    let html .= '<p class="arteon-tools-widget-credit" style="margin:8px 0 0;font-size:14px">' . s:escape(before)
          \ . '<a href="' . s:escape(widget.page) . '">ArteonTools</a>' . s:escape(get(after, 0, '')) . '</p>'
  endif
  return html . '</div>'
endfunction

function! arteontools#languages() abort
  return sort(keys(s:catalog()))
endfunction

" Returns the tool names available in a language.
function! arteontools#tools(lang) abort
  return sort(keys(get(get(s:catalog(), a:lang, {}), 'tools', {})))
endfunction

" Completes tool names first, then options.
function! arteontools#complete(lead, line, position) abort
  let words = split(strpart(a:line, 0, a:position), '\s\+', 1)
  if len(words) <= 2
    let candidates = arteontools#tools('en')
  else
    let candidates = map(arteontools#languages(), {_, code -> 'lang=' . code}) + ['height='] + s:switches
    for [name, values] in items(s:choices)
      let candidates += map(copy(values), {_, value -> name . '=' . value})
    endfor
  endif
  return filter(candidates, {_, word -> stridx(word, a:lead) == 0})
endfunction

function! s:resolve(slug, options) abort
  let lang = s:clean(get(a:options, 'lang', ''))
  let lang = empty(lang) ? 'en' : lang
  if !has_key(s:catalog(), lang)
    throw 'arteontools: Unknown language "' . lang . '"'
  endif
  let language = s:catalog()[lang]
  let slug = s:clean(a:slug)
  if !has_key(language.tools, slug)
    throw 'arteontools: Unknown tool "' . a:slug . '" in language "' . lang . '"'
  endif
  let height = get(a:options, 'height', 0)
  let height = height == 0 ? s:default_height : height
  if height < s:min_height || height > s:max_height
    throw printf('arteontools: Height %d is outside %d to %d', height, s:min_height, s:max_height)
  endif

  let query = []
  for name in sort(keys(s:choices))
    let value = s:pick(name, s:clean(get(a:options, name, '')))
    if !empty(value)
      call add(query, name . '=' . value)
    endif
  endfor
  let [title, page] = language.tools[slug]
  return {
        \ 'lang': lang,
        \ 'src': s:origin . '/embed/' . lang . '/' . slug . (empty(query) ? '' : '?' . join(query, '&')),
        \ 'title': title,
        \ 'page': s:origin . page,
        \ 'credit': language.credit,
        \ 'height': height,
        \ 'square': index(query, 'corners=square') >= 0,
        \ }
endfunction

" Returns the chosen value, or '' for the default, which needs no parameter.
function! s:pick(name, value) abort
  let allowed = s:choices[a:name]
  if empty(a:value) || a:value ==# allowed[0]
    return ''
  endif
  if a:name ==# 'color' && a:value =~# '^#\?\x\{6}$'
    return substitute(a:value, '^#', '', '')
  endif
  if index(allowed, a:value) < 0
    throw 'arteontools: Unknown ' . a:name . ' "' . a:value . '". Use one of: ' . join(allowed, ', ')
  endif
  return a:value
endfunction

function! s:catalog() abort
  if !exists('s:languages')
    let languages = {}
    for line in readfile(s:catalog_file)
      let cells = split(line, "\t", 1)
      if cells[0] ==# 'L'
        let current = {'credit': s:from_utf8(cells[2]), 'tools': {}}
        let languages[cells[1]] = current
      else
        let current.tools[cells[1]] = [s:from_utf8(cells[2]), cells[3]]
      endif
    endfor
    let s:languages = languages
  endif
  return s:languages
endfunction

function! s:from_utf8(text) abort
  return &encoding ==# 'utf-8' ? a:text : iconv(a:text, 'utf-8', &encoding)
endfunction

function! s:clean(text) abort
  return tolower(trim(a:text))
endfunction

function! s:escape(text) abort
  let text = a:text
  for [character, entity] in [['&', '\&amp;'], ['<', '\&lt;'], ['>', '\&gt;'], ['"', '\&quot;'], ["'", '\&#39;']]
    let text = substitute(text, character, entity, 'g')
  endfor
  return text
endfunction

function! s:error(message) abort
  echohl ErrorMsg
  echomsg 'ArteonTools: ' . a:message
  echohl None
endfunction
