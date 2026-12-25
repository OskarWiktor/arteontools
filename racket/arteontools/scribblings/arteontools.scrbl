#lang scribble/manual
@(require scribble/example
          (for-label racket/base racket/contract/base arteontools web-server/servlet-env
                     web-server/http/xexpr))
@(define ev (make-base-eval '(require arteontools)))

@title{ArteonTools: calculators and converters for your pages}
@author{@author+email["ArteonTools" "contact@arteontools.com"]}

@defmodule[arteontools]

This library puts free tools from @hyperlink["https://arteontools.com"]{ArteonTools} on your
Racket website: unit converters, a px to rem calculator, a colour contrast checker, a word and
character counter and more than 300 others, in up to 18 languages. You can see how the tools look
on the @hyperlink["https://arteontools.com/widgets"]{widgets page}.

The library makes no network requests. The list of tools ships with the package, so a typo in a
tool name raises an exception in your program and never leaves an empty frame on your page.
Visitors load the tool itself from arteontools.com, and the tool works in their browser.

@section{Quick start}

@examples[#:eval ev #:label #f
(widget-xexpr "px-to-rem")
(widget-url "contrast-checker" #:lang "de" #:theme "dark" #:color "blue")
]

With the Racket web server, put the result into your page:

@racketblock[
(require arteontools web-server/servlet-env web-server/http/xexpr)

(serve/servlet
 (lambda (request)
   (response/xexpr
    `(html (head (title "Converter"))
           (body ,(widget-xexpr "cm-to-px-dpi" #:border? #t)
                 ,widget-script-xexpr)))))
]

@section{Widgets}

@defproc[(widget-xexpr [slug string?]
                       [#:lang lang string? "en"]
                       [#:theme theme string? "light"]
                       [#:color color string? "default"]
                       [#:corners corners string? "rounded"]
                       [#:text text string? "normal"]
                       [#:height height exact-integer? 640]
                       [#:border? border? boolean? #f]
                       [#:credit? credit? boolean? #f])
         list?]{
Returns the widget as an X-expression.

@itemlist[
@item{@racket[lang] is a two-letter code from @racket[(languages)].}
@item{@racket[theme] is @racket["light"], @racket["dark"] or @racket["auto"], which follows the
visitor's system.}
@item{@racket[color] sets the buttons: @racket["default"], @racket["blue"], @racket["violet"],
@racket["red"], @racket["orange"], @racket["pink"], @racket["graphite"] or a hex colour such as
@racket["#1d4ed8"].}
@item{@racket[corners] is @racket["rounded"] or @racket["square"].}
@item{@racket[text] is @racket["normal"] or @racket["large"].}
@item{@racket[height] is the starting height in pixels, from 200 to 3000.}
@item{@racket[border?] adds a thin line around the widget.}
@item{@racket[credit?] adds a line under the widget with a link to the tool page.}]

An unknown tool, language or option raises @racket[exn:fail:arteontools].}

@defproc[(widget-html [slug string?]
                      [#:lang lang string? "en"]
                      [#:theme theme string? "light"]
                      [#:color color string? "default"]
                      [#:corners corners string? "rounded"]
                      [#:text text string? "normal"]
                      [#:height height exact-integer? 640]
                      [#:border? border? boolean? #f]
                      [#:credit? credit? boolean? #f])
         string?]{
Returns the same widget as a string of HTML, for templates and static site generators such as
Frog or Pollen.}

@defproc[(widget-url [slug string?]
                     [#:lang lang string? "en"]
                     [#:theme theme string? "light"]
                     [#:color color string? "default"]
                     [#:corners corners string? "rounded"]
                     [#:text text string? "normal"])
         string?]{
Returns only the address, for the @tt{src} of your own @tt{iframe}.}

@deftogether[(@defthing[widget-script-xexpr list?]
              @defthing[widget-script-url string?])]{
A small optional script that fits the height of every widget on the page to its content. Add it
once per page.}

@section{Finding a tool}

@defproc[(languages) (listof string?)]{Returns the language codes in alphabetical order.}

@defproc[(tools [lang string?]) (listof tool?)]{
Returns the tools available in a language. An unknown language gives an empty list.

@examples[#:eval ev #:label #f
(length (tools "en"))
(tool-title (car (tools "fr")))]}

@defproc[(find-tool [lang string?] [slug string?]) (or/c tool? #f)]{
Finds one tool, or returns @racket[#f].

@examples[#:eval ev #:label #f
(find-tool "es" "px-to-rem")]}

@defstruct*[tool ([slug string?] [title string?] [page-url string?])]{
A tool in one language. The page at @racket[page-url] has the full tool with instructions.}

@defstruct*[(exn:fail:arteontools exn:fail) ()]{
Raised for an unknown tool, language or option.}

@section{Links}

@itemlist[
@item{@hyperlink["https://arteontools.com"]{ArteonTools}, the website with all the tools}
@item{@hyperlink["https://arteontools.com/widgets"]{Widgets}, with a preview and a code generator}
@item{@hyperlink["https://github.com/OskarWiktor/arteontools/issues"]{Bug reports and ideas}}]

@(close-eval ev)
