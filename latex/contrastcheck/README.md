# contrastcheck

Check the WCAG contrast of text and background colours in LaTeX.

The package calculates the contrast ratio of two colours known to xcolor,
prints the ratio or the level (AAA, AA, AA Large or Fail) and writes a warning
to the log when a pair is too weak. It can also pick black or white text for a
given background. It works with pdfLaTeX, LuaLaTeX and XeLaTeX.

    \usepackage[level=AA]{contrastcheck}
    \contrastcheck{red}{white}

The documentation is in contrastcheck-doc.pdf.

- Author: ArteonTools
- Home page: https://arteontools.com
- Source and issues: https://github.com/OskarWiktor/arteontools
- Licence: LaTeX Project Public License 1.3c or later
