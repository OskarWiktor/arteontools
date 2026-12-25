#lang racket/base
(module+ test
  (require json racket/runtime-path rackunit xml "main.rkt"
           (for-syntax racket/base))

  ;; Expected output written by the Go package from the same repository.
  (define-runtime-path vectors-path "../../haxe/test/vectors.json")
  (when (file-exists? vectors-path)
    (define vectors (call-with-input-file vectors-path read-json))
    (check-true (> (length vectors) 100))
    (for ([v (in-list vectors)])
      (define (get key) (hash-ref v key))
      (define height (if (zero? (get 'Height)) 640 (get 'Height)))
      (define (html)
        (widget-html (get 'Slug) #:lang (get 'Lang) #:theme (get 'Theme) #:color (get 'Color)
                     #:corners (get 'Corners) #:text (get 'Text) #:border? (get 'Border)
                     #:height height #:credit? (get 'Credit)))
      (cond
        [(get 'Fails) (check-exn exn:fail:arteontools? html)]
        [else
         (check-equal? (html) (get 'HTML))
         (check-equal? (widget-url (get 'Slug) #:lang (get 'Lang) #:theme (get 'Theme)
                                   #:color (get 'Color) #:corners (get 'Corners)
                                   #:text (get 'Text))
                       (get 'URL))])))

  (check-equal? (length (languages)) 18)
  (check-true (> (length (tools "en")) 300))
  (check-equal? (tools "xx") '())
  (check-equal? (tool-slug (find-tool "PL" " PX-to-rem ")) "px-to-rem")
  (check-false (find-tool "pl" "nope"))
  (check-equal? (widget-url "px-to-rem") "https://arteontools.com/embed/en/px-to-rem")

  ;; Every tool in every language gives a valid X-expression.
  (for* ([lang (in-list (languages))] [row (in-list (tools lang))])
    (check-true (xexpr? (widget-xexpr (tool-slug row) #:lang lang #:credit? #t))))

  ;; Odd input fails with a clear message.
  (check-exn #rx"Unknown tool" (lambda () (widget-url "<script>")))
  (check-exn #rx"Unknown language" (lambda () (widget-url "px-to-rem" #:lang "123")))
  (check-exn #rx"Unknown color" (lambda () (widget-url "px-to-rem" #:color "#12345")))
  (check-exn #rx"outside" (lambda () (widget-html "px-to-rem" #:height -5)))
  (check-exn exn:fail:contract? (lambda () (widget-url 42)))
  (check-exn exn:fail:contract? (lambda () (widget-html "px-to-rem" #:height "tall"))))
