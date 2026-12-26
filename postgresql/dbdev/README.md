# designcalc

SQL functions for tables that hold colors, print sizes and font sizes: the WCAG 2.2 contrast ratio of two hex colors, pixels for a print size at a given DPI and back, and pixels to rem.

```sql
SELECT design.contrast_ratio('#1d4ed8', '#ffffff');   -- 6.70...
SELECT design.contrast_level('#1d4ed8', '#ffffff');   -- AA
SELECT design.print_to_px(210, 'mm', 300);            -- 2480
SELECT design.px_to_rem(24);                          -- 1.5000
```

## Installation

The package is a Trusted Language Extension written in PL/pgSQL. The database needs the `pg_tle` extension. Create a migration with the dbdev command line tool and run it on your database:

```sh
dbdev add -o ./migrations -v 1.0.1 -s design package -n arteontools@designcalc
```

The option `-s` names the schema for the functions. Create the schema first, for example with `CREATE SCHEMA design;`.

## Keep unreadable color pairs out of a table

All functions are immutable, so they work in CHECK constraints, generated columns and indexes.

```sql
CREATE TABLE theme (
    name       text PRIMARY KEY,
    text_color text NOT NULL,
    background text NOT NULL,
    CHECK (design.contrast_ratio(text_color, background) >= 4.5)
);
```

## Functions

| Function | Result |
| --- | --- |
| `relative_luminance(color)` | From 0 for black to 1 for white |
| `contrast_ratio(text_color, background)` | From 1 to 21, not rounded |
| `contrast_level(text_color, background, large_text)` | `AAA`, `AA` or `fail` |
| `print_to_px(length, unit, dpi)` | Pixels for a length in `mm`, `cm`, `in` or `pt`, 300 DPI by default |
| `px_to_print(pixels, unit, dpi)` | Printed length, rounded to two decimal places |
| `px_to_rem(pixels, base)` | rem units, base 16 by default |
| `rem_to_px(rem, base)` | Pixels |

Colors are text with three or six hex digits, with or without `#`. The functions return `NULL` when an argument is `NULL`, and wrong input raises an error with a hint.

## Links

The same calculations are available in the browser in the [color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) and in the other free tools at [ArteonTools](https://arteontools.com). The source code is on [GitHub](https://github.com/OskarWiktor/arteontools/tree/main/postgresql).

The extension was written with AI assistance and is released under the MIT license.
