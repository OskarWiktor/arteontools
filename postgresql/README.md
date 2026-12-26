# designcalc for PostgreSQL

SQL functions for the WCAG contrast ratio of two hex colors, print sizes in pixels and rem units. They are immutable, so
they work in CHECK constraints, generated columns and indexes. The full list is in
[doc/designcalc.md](doc/designcalc.md).

## Installation

```sh
make
make install
make installcheck
```

If `pg_config` is not in your `PATH`, name it: `make PG_CONFIG=/path/to/pg_config`.

Then, in the database:

```sql
CREATE EXTENSION designcalc;
```

The extension needs no compiler and no shared library. It was tested on PostgreSQL 14, 15, 16, 17 and 18.

More tools: [ArteonTools](https://arteontools.com)
