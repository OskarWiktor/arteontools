#lang racket/base
;; Builds embed addresses and markup for the free tools on arteontools.com.
;; The library makes no network requests: the list of tools ships with it, so
;; a typo in a tool name raises an exception in your program and never leaves
;; an empty frame on your page.
(require json
         racket/contract/base
         racket/list
         racket/runtime-path
         racket/string
         (for-syntax racket/base))

(provide
 (contract-out
  [struct tool ([slug string?] [title string?] [page-url string?])]
  [struct (exn:fail:arteontools exn:fail)
    ([message string?] [continuation-marks continuation-mark-set?])]
  [languages (-> (listof string?))]
  [tools (-> string? (listof tool?))]
  [find-tool (-> string? string? (or/c tool? #f))]
  [widget-url
   (->* (string?)
        (#:lang string? #:theme string? #:color string? #:corners string? #:text string?)
        string?)]
  [widget-xexpr widget-contract]
  [widget-html widget-contract/html]
  [widget-script-url string?]
  [widget-script-xexpr list?]))

(define widget-contract
  (->* (string?)
       (#:lang string? #:theme string? #:color string? #:corners string? #:text string?
        #:height exact-integer? #:border? boolean? #:credit? boolean?)
       list?))
(define widget-contract/html
  (->* (string?)
       (#:lang string? #:theme string? #:color string? #:corners string? #:text string?
        #:height exact-integer? #:border? boolean? #:credit? boolean?)
       string?))

(struct tool (slug title page-url) #:transparent)
(struct exn:fail:arteontools exn:fail ())

(define origin "https://arteontools.com")
(define widget-script-url (string-append origin "/embed.js"))
(define widget-script-xexpr `(script ([src ,widget-script-url] [defer "defer"])))

(define min-height 200)
(define max-height 3000)
(define colors '("default" "blue" "violet" "red" "orange" "pink" "graphite"))

(define (fail template . values)
  (raise (exn:fail:arteontools (apply format template values) (current-continuation-marks))))

(define (clean word)
  (string-downcase (string-trim word)))

;; ---------------------------------------------------------------------------
;; Catalog

(define-runtime-path catalog-path "catalog.json")

;; credit: the localised sentence under a widget, with {brand} for the link.
;; by-slug: slug -> tool. tools keeps the order of the website.
(struct locale (credit tools by-slug))

(define (read-locale source)
  (define rows
    (for/list ([row (in-list (hash-ref source 'tools))])
      (tool (first row) (second row) (string-append origin (third row)))))
  (locale (hash-ref source 'credit)
          rows
          (for/hash ([row (in-list rows)]) (values (tool-slug row) row))))

(define catalog
  (for/hash ([(code source)
              (in-hash (hash-ref (call-with-input-file catalog-path read-json) 'locales))])
    (values (symbol->string code) (read-locale source))))

(define (languages)
  (sort (hash-keys catalog) string<?))

(define (tools lang)
  (define found (hash-ref catalog (clean lang) #f))
  (if found (locale-tools found) '()))

(define (find-tool lang slug)
  (define found (hash-ref catalog (clean lang) #f))
  (and found (hash-ref (locale-by-slug found) (clean slug) #f)))

;; ---------------------------------------------------------------------------
;; Options

;; Returns the chosen value, or #f for the default, which needs no parameter in
;; the address. The first allowed value is the default.
(define (pick name value allowed)
  (define word (clean value))
  (cond
    [(or (string=? word "") (string=? word (first allowed))) #f]
    [(member word allowed) word]
    [else (fail "Unknown ~a ~s. Use one of: ~a" name value (string-join allowed ", "))]))

(define (pick-color value)
  (define digits (cadr (regexp-match #rx"^#?(.*)$" (clean value))))
  (if (regexp-match? #px"^[0-9a-f]{6}$" digits)
      digits
      (pick "color" value colors)))

;; Finds the locale and the tool, or raises.
(define (resolve slug lang)
  (define code (if (string=? (clean lang) "") "en" (clean lang)))
  (define found (hash-ref catalog code #f))
  (unless found (fail "Unknown language ~s" lang))
  (define row (hash-ref (locale-by-slug found) (clean slug) #f))
  (unless row (fail "Unknown tool ~s in language ~s" slug code))
  (values code found row))

;; ---------------------------------------------------------------------------
;; Output

(define (widget-url slug
                    #:lang [lang "en"]
                    #:theme [theme "light"]
                    #:color [color "default"]
                    #:corners [corners "rounded"]
                    #:text [text "normal"])
  (define-values (code _locale row) (resolve slug lang))
  (define query
    (for/list ([entry (in-list `(("color" ,(pick-color color))
                                 ("corners" ,(pick "corners" corners '("rounded" "square")))
                                 ("text" ,(pick "text" text '("normal" "large")))
                                 ("theme" ,(pick "theme" theme '("light" "dark" "auto")))))]
               #:when (second entry))
      (string-join entry "=")))
  (string-append origin "/embed/" code "/" (tool-slug row)
                 (if (null? query) "" "?")
                 (string-join query "&")))

(define (widget-xexpr slug
                      #:lang [lang "en"]
                      #:theme [theme "light"]
                      #:color [color "default"]
                      #:corners [corners "rounded"]
                      #:text [text "normal"]
                      #:height [height 640]
                      #:border? [border? #f]
                      #:credit? [credit? #f])
  (define-values (code found row) (resolve slug lang))
  (unless (<= min-height height max-height)
    (fail "Height ~a is outside ~a to ~a" height min-height max-height))
  (define src
    (widget-url slug #:lang lang #:theme theme #:color color #:corners corners #:text text))
  (define radius (if (pick "corners" corners '("rounded" "square")) 0 12))
  (define style
    (format "display:block;width:~a;height:~apx;~a"
            (if border? "calc(100% - 2px)" "100%")
            height
            (if border?
                (format "border:1px solid #c9ccc2;border-radius:~apx" radius)
                "border:0")))
  `(div ([class "arteon-tools-widget"] [lang ,code] [dir ,(if (string=? code "ar") "rtl" "ltr")])
        (iframe ([src ,src]
                 [title ,(tool-title row)]
                 [data-arteon-embed ""]
                 [loading "lazy"]
                 [allow "clipboard-write"]
                 [style ,style]))
        ,@(if credit? (list (credit-line (locale-credit found) row)) '())))

(define (credit-line sentence row)
  (define parts (string-split sentence "{brand}" #:trim? #f))
  `(p ([class "arteon-tools-widget-credit"] [style "margin:8px 0 0;font-size:14px"])
      ,(first parts)
      (a ([href ,(tool-page-url row)]) "ArteonTools")
      ,@(rest parts)))

(define widget-html
  (make-keyword-procedure
   (lambda (keywords values . arguments)
     (render (keyword-apply widget-xexpr keywords values arguments)))))

;; Writes the elements above. The small printer keeps the package free of the
;; web-server dependency and always closes the iframe tag.
(define (render node)
  (cond
    [(string? node) (escape node)]
    [else
     (define tag (first node))
     (define attributes
       (for/list ([attribute (in-list (second node))])
         (if (string=? (second attribute) "")
             (format " ~a" (first attribute))
             (format " ~a=\"~a\"" (first attribute) (escape (second attribute))))))
     (format "<~a~a>~a</~a>"
             tag
             (string-append* attributes)
             (string-append* (map render (cddr node)))
             tag)]))

(define (escape text)
  (for/fold ([result text])
            ([pair (in-list '(("&" "&amp;") ("<" "&lt;") (">" "&gt;") ("\"" "&#34;") ("'" "&#39;")))])
    (string-replace result (first pair) (second pair))))
