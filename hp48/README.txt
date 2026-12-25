DESIGN 1.0
Web and print design tools for the HP 48SX, 48S, 48GX, 48G and 48G+
https://arteontools.com
MIT licence

WHAT IT DOES

DESIGN is a small set of User RPL programs in one directory. It checks whether text
is readable on its background (the WCAG contrast ratio), converts pixels to
rem units for CSS, and converts millimetres to pixels at any DPI for print.

INSTALLATION

1. Send the file DESIGN to the calculator with Kermit in ASCII mode.
2. Press VAR and then DESIGN. The commands are in the menu.

It takes about 1.1 KB and needs no library or memory card.

COMMANDS

CONTR   "text" "background" -> ratio
        Contrast ratio from 1 to 21. Colors are strings with six hex digits,
        with or without #.
        "1D4ED8" "FFFFFF" CONTR gives 6.70

LEVEL   ratio -> text
        The WCAG level for that ratio:
        "AAA"       7 or more
        "AA"        4.5 or more
        "AA large"  3 or more, enough only for large text
        "Fail"      less than 3
        The ratio is not rounded up, so 4.48 is "AA large".

BEST    "background" -> "000000" or "FFFFFF"
        Black or white, the one that is easier to read on that background.

PX->R   pixels -> rem
R->PX   rem -> pixels
        Both use the variable BASE, the root font size. It starts at 16.
        For another size store it: 10 'BASE' STO

MM->PX  millimetres DPI -> pixels, rounded to a whole pixel
        210 300 MM->PX gives 2480, the width of A4 at 300 DPI

PX->MM  pixels DPI -> millimetres, rounded to two places

ABOUT   version and address

LUM and HEXV do the work for CONTR. LUM alone gives the relative luminance of
a color, from 0 for black to 1 for white.

ERRORS

"Color needs 6 digits"  the string has another length
"Bad hex digit"         the string has a character other than 0-9 and A-F

TESTED

HP 48GX with ROM R and HP 48SX with ROM J, both in the x48ng emulator.
It has not been tested on the HP 49 or 50.

The source is the file DESIGN itself. It is plain text with comments.
Author: ArteonTools, contact@arteontools.com
