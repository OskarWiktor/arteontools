# ArteonTools for Racket

Puts free calculators and converters from [ArteonTools](https://arteontools.com) on your Racket website as X-expressions or HTML. The list of tools ships with the package, so a typo raises an exception and never leaves an empty frame on your page.

```racket
(require arteontools)

(widget-xexpr "px-to-rem")
(widget-html "contrast-checker" #:lang "de" #:theme "dark")
```

Install it from this repository:

```
raco pkg install --name arteontools "https://github.com/OskarWiktor/arteontools.git?path=racket#main"
```

The manual comes with the package: `raco docs arteontools`. You can preview every widget at [arteontools.com/widgets](https://arteontools.com/widgets).

Run the tests with `raco test arteontools`. Tested on Racket 8.10 and 9.3. Licence: MIT.
