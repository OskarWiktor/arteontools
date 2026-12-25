:- module(arteontools,
          [ arteontools_url/3,          % +Tool, +Options, -URL
            arteontools_html/3,         % +Tool, +Options, -HTML
            arteontools_script/1,       % -HTML
            arteontools_widget//2,      % +Tool, +Options
            arteontools_script//0,
            arteontools_tool/4,         % ?Lang, ?Tool, -Title, -PageURL
            arteontools_lang/1          % ?Lang
          ]).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(lists)).
:- use_module(library(option)).
:- use_module(library(yall)).
:- use_module(library(http/html_write)).
:- if(exists_source(library(json))).
:- use_module(library(json)).
:- else.
:- use_module(library(http/json)).
:- endif.

/** <module> Embed free tools from ArteonTools in web pages

Builds embed addresses and HTML for the tools on https://arteontools.com:
unit converters, a px to rem calculator, a colour contrast checker, a word and
character counter and more than 300 others, in up to 18 languages.

The library makes no network requests. The list of tools comes with the pack,
so a typo in a tool name raises an error in your program and never leaves an
empty frame on your page.

==
?- arteontools_html('px-to-rem', [lang(de), theme(dark)], HTML).
==

Options:

  - lang(+Lang)
    Two-letter language code. Default is `en`.
  - theme(+Theme)
    One of `light` (default), `dark` or `auto`.
  - color(+Color)
    One of `default`, `blue`, `violet`, `red`, `orange`, `pink`, `graphite`
    or a hex colour such as `'#1d4ed8'`.
  - corners(+Corners)
    One of `rounded` (default) or `square`.
  - text(+Size)
    One of `normal` (default) or `large`.
  - border(+Boolean)
    Add a thin line around the widget.
  - height(+Pixels)
    Starting height from 200 to 3000. Default is 640.
  - credit(+Boolean)
    Add a line under the widget with a link to the tool page.

@author ArteonTools
@license MIT
*/

:- dynamic
    catalog_file/1,
    tool_row/4,                         % Lang, Tool, Title, Path
    credit_row/2,                       % Lang, Text
    catalog_loaded/0.

:- prolog_load_context(directory, Dir),
   asserta((catalog_file(File) :-
                directory_file_path(Dir, 'arteontools_catalog.json', File))).

origin('https://arteontools.com').

%!  arteontools_lang(?Lang) is nondet.
%
%   True when Lang is the code of a language that has tools.

arteontools_lang(Lang) :-
    load_catalog,
    credit_row(Lang, _).

%!  arteontools_tool(?Lang, ?Tool, -Title, -PageURL) is nondet.
%
%   True when Tool is available in Lang. PageURL is the full page of the tool,
%   with instructions.

arteontools_tool(Lang, Tool, Title, PageURL) :-
    load_catalog,
    tool_row(Lang, Tool, Title, Path),
    origin(Origin),
    atom_concat(Origin, Path, PageURL).

%!  arteontools_url(+Tool, +Options, -URL) is det.
%
%   URL is the address of a widget for the src of your own iframe.
%
%   @error existence_error(arteontools_tool, Tool) if the tool does not exist
%   in the chosen language.
%   @error domain_error(Domain, Value) for a wrong option.

arteontools_url(Tool, Options, URL) :-
    resolve(Tool, Options, Widget),
    URL = Widget.src.

%!  arteontools_html(+Tool, +Options, -HTML:atom) is det.
%
%   HTML is the widget: an iframe and, with credit(true), a line with a link
%   to the tool page. Everything in it is escaped.

arteontools_html(Tool, Options, HTML) :-
    resolve(Tool, Options, Widget),
    frame_html(Widget, Frame),
    credit_html(Widget, Credit),
    (   Widget.lang == ar
    ->  Dir = rtl
    ;   Dir = ltr
    ),
    format(atom(HTML),
           '<div class="arteon-tools-widget" lang="~w" dir="~w">~w~w</div>',
           [Widget.lang, Dir, Frame, Credit]).

%!  arteontools_script(-HTML:atom) is det.
%
%   HTML is a script tag that fits the height of every widget on the page.
%   Add it once per page.

arteontools_script(HTML) :-
    origin(Origin),
    format(atom(HTML), '<script src="~w/embed.js" defer></script>', [Origin]).

%!  arteontools_widget(+Tool, +Options)// is det.
%
%   Write a widget from library(http/html_write).

arteontools_widget(Tool, Options) -->
    { arteontools_html(Tool, Options, HTML) },
    html(\[HTML]).

%!  arteontools_script// is det.
%
%   Write the script tag from library(http/html_write).

arteontools_script -->
    { arteontools_script(HTML) },
    html(\[HTML]).

frame_html(Widget, HTML) :-
    (   Widget.border == true
    ->  Width = 'calc(100% - 2px)',
        (   Widget.corners == square
        ->  Radius = 0
        ;   Radius = 12
        ),
        format(atom(Border), 'border:1px solid #c9ccc2;border-radius:~dpx', [Radius])
    ;   Width = '100%',
        Border = 'border:0'
    ),
    escape(Widget.src, Src),
    escape(Widget.title, Title),
    format(atom(HTML),
           '<iframe src="~w" title="~w" data-arteon-embed loading="lazy" \c
            allow="clipboard-write" style="display:block;width:~w;height:~dpx;~w"></iframe>',
           [Src, Title, Width, Widget.height, Border]).

credit_html(Widget, '') :-
    Widget.credit \== true,
    !.
credit_html(Widget, HTML) :-
    credit_row(Widget.lang, Text),
    (   sub_atom(Text, Start, Length, End, '{brand}')
    ->  sub_atom(Text, 0, Start, _, Before0),
        AfterStart is Start + Length,
        sub_atom(Text, AfterStart, End, 0, After0)
    ;   Before0 = Text,
        After0 = ''
    ),
    maplist(escape, [Before0, Widget.page, After0], [Before, Page, After]),
    format(atom(HTML),
           '<p class="arteon-tools-widget-credit" style="margin:8px 0 0;font-size:14px">\c
            ~w<a href="~w">ArteonTools</a>~w</p>',
           [Before, Page, After]).

resolve(Tool0, Options, Widget) :-
    load_catalog,
    must_be(list, Options),
    option(lang(Lang0), Options, en),
    clean_word(Lang0, Lang1),
    (   Lang1 == ''
    ->  Lang = en
    ;   Lang = Lang1
    ),
    (   credit_row(Lang, _)
    ->  true
    ;   domain_error(arteontools_lang, Lang0)
    ),
    clean_word(Tool0, Tool),
    (   arteontools_tool(Lang, Tool, Title, Page)
    ->  true
    ;   existence_error(arteontools_tool, Tool0)
    ),
    option(height(Height), Options, 640),
    must_be(integer, Height),
    must_be(between(200, 3000), Height),
    option(border(Border), Options, false),
    must_be(boolean, Border),
    option(credit(Credit), Options, false),
    must_be(boolean, Credit),
    color_value(Options, Color),
    choice(corners, Options, [rounded, square], Corners),
    choice(text, Options, [normal, large], Text),
    choice(theme, Options, [light, dark, auto], Theme),
    exclude(is_default,
            [color=Color, corners=Corners, text=Text, theme=Theme],
            Query),
    origin(Origin),
    atomic_list_concat([Origin, '/embed/', Lang, '/', Tool], Address),
    query_address(Query, Address, Src),
    Widget = _{ lang:Lang, title:Title, page:Page, src:Src, height:Height,
                border:Border, credit:Credit, corners:Corners }.

is_default(_=default).
is_default(corners=rounded).
is_default(text=normal).
is_default(theme=light).

query_address([], Address, Address) :- !.
query_address(Query, Address, Src) :-
    maplist([Name=Value, Pair]>>atomic_list_concat([Name, =, Value], Pair), Query, Pairs),
    atomic_list_concat(Pairs, &, Parameters),
    atomic_list_concat([Address, ?, Parameters], Src).

color_value(Options, Digits) :-
    option(color(Value), Options),
    clean_word(Value, Word),
    (   atom_concat(#, Digits, Word)
    ->  true
    ;   Digits = Word
    ),
    atom_length(Digits, 6),
    atom_codes(Digits, Codes),
    forall(member(Code, Codes), hex_code(Code)),
    !.
color_value(Options, Color) :-
    choice(color, Options,
           [default, blue, violet, red, orange, pink, graphite], Color).

hex_code(Code) :- between(0'0, 0'9, Code), !.
hex_code(Code) :- between(0'a, 0'f, Code).

% The first allowed value is the default.
choice(Name, Options, [Default|Rest], Value) :-
    Option =.. [Name, Value0],
    (   option(Option, Options)
    ->  clean_word(Value0, Word),
        (   Word == ''
        ->  Value = Default
        ;   memberchk(Word, [Default|Rest])
        ->  Value = Word
        ;   domain_error(oneof([Default|Rest]), Value0)
        )
    ;   Value = Default
    ).

clean_word(Value, Word) :-
    must_be(atomic, Value),
    atomic_list_concat([Value], Text),
    normalize_space(atom(Trimmed), Text),
    downcase_atom(Trimmed, Word).

escape(Text, Escaped) :-
    atom_codes(Text, Codes),
    phrase(escaped(Codes), Out),
    atom_codes(Escaped, Out).

escaped([]) --> [].
escaped([Code|Codes]) --> escaped_code(Code), escaped(Codes).

escaped_code(0'&) --> !, `&amp;`.
escaped_code(0'<) --> !, `&lt;`.
escaped_code(0'>) --> !, `&gt;`.
escaped_code(0'") --> !, `&#34;`.
escaped_code(0'') --> !, `&#39;`.
escaped_code(Code) --> [Code].

load_catalog :-
    catalog_loaded,
    !.
load_catalog :-
    with_mutex(arteontools_catalog, load_catalog_once).

load_catalog_once :-
    catalog_loaded,
    !.
load_catalog_once :-
    catalog_file(File),
    setup_call_cleanup(
        open(File, read, In, [encoding(utf8)]),
        json_read_dict(In, Catalog, [value_string_as_atom(true)]),
        close(In)),
    dict_pairs(Catalog.locales, _, Locales),
    forall(member(Lang-Locale, Locales),
           ( atom_string(Credit, Locale.credit),
             assertz(credit_row(Lang, Credit)),
             forall(member(Row, Locale.tools),
                    ( maplist([S, A]>>atom_string(A, S), Row, [Tool, Title, Path]),
                      assertz(tool_row(Lang, Tool, Title, Path))
                    ))
           )),
    assertz(catalog_loaded).
