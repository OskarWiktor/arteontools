;; Contrast between two colors according to WCAG 2.
;; https://arteontools.com/colours/palettes-contrast/color-contrast-checker
;; MIT License

(define-library (arteontools color-contrast)
  (export hex->rgb relative-luminance contrast-ratio
          readable-text-color passes-aa?)
  (import (scheme base) (scheme char) (scheme inexact))
  (begin

    ;; Returns (red green blue) with numbers from 0 to 255 for "#rgb" and
    ;; "#rrggbb", with or without the leading #. Returns #f for anything else.
    (define (hex->rgb text)
      (let* ((digits (if (and (positive? (string-length text))
                              (char=? #\# (string-ref text 0)))
                         (string-copy text 1)
                         text))
             (values-of-digits
              (map hex-digit-value (string->list digits))))
        (cond
         ((memv #f values-of-digits) #f)
         ((= 3 (length values-of-digits))
          (map (lambda (digit) (* 17 digit)) values-of-digits))
         ((= 6 (length values-of-digits)) (join-pairs values-of-digits))
         (else #f))))

    (define (hex-digit-value char)
      (let ((code (char->integer (char-downcase char))))
        (cond
         ((<= 48 code 57) (- code 48))
         ((<= 97 code 102) (- code 87))
         (else #f))))

    (define (join-pairs digits)
      (if (null? digits)
          '()
          (cons (+ (* 16 (car digits)) (cadr digits))
                (join-pairs (cddr digits)))))

    (define (linear-channel channel)
      (let ((value (/ channel 255.0)))
        (if (<= value 0.04045)
            (/ value 12.92)
            (expt (/ (+ value 0.055) 1.055) 2.4))))

    ;; From 0 for black to 1 for white.
    (define (relative-luminance rgb)
      (+ (* 0.2126 (linear-channel (car rgb)))
         (* 0.7152 (linear-channel (cadr rgb)))
         (* 0.0722 (linear-channel (cadr (cdr rgb))))))

    ;; From 1 to 21. The order of the colors does not matter.
    (define (contrast-ratio first second)
      (let ((a (relative-luminance first))
            (b (relative-luminance second)))
        (/ (+ (max a b) 0.05) (+ (min a b) 0.05))))

    ;; Black or white, whichever is easier to read on the background.
    (define (readable-text-color background)
      (if (> (contrast-ratio '(255 255 255) background)
             (contrast-ratio '(0 0 0) background))
          '(255 255 255)
          '(0 0 0)))

    ;; Level AA: 4.5 for normal text, 3 when the third argument is true.
    (define (passes-aa? text background . large-text)
      (>= (contrast-ratio text background)
          (if (and (pair? large-text) (car large-text)) 3 4.5)))))
