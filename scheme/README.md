# (arteontools color-contrast)

An R7RS Scheme library that measures the contrast between two colors according to WCAG 2, the accessibility standard. It is portable Scheme without dependencies.

```scheme
(import (arteontools color-contrast))

(contrast-ratio (hex->rgb "#0000ff") (hex->rgb "#ffffff"))  ; about 8.59
(readable-text-color (hex->rgb "#ffff00"))                   ; (0 0 0)
```

All functions are described in [color-contrast.html](color-contrast.html).

Run the tests with Chibi Scheme:

```sh
chibi-scheme -I . -e '(import (arteontools color-contrast-test))' -e '(run-tests)'
```

## Links

- [Color contrast checker in the browser](https://arteontools.com/colours/palettes-contrast/color-contrast-checker)
- [All ArteonTools libraries and plugins](https://github.com/OskarWiktor/arteontools)
