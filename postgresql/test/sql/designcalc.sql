\set VERBOSITY terse
CREATE SCHEMA design;
CREATE EXTENSION designcalc SCHEMA design;
SET search_path = design;

-- luminance
SELECT relative_luminance('#000'), relative_luminance('FFFFFF'), round(relative_luminance('#1d4ed8')::numeric, 4);

-- contrast, with short and long colors, any case, and swapped order
SELECT round(contrast_ratio(t, b)::numeric, 3) AS ratio, contrast_level(t, b) AS normal, contrast_level(t, b, true) AS large
FROM (VALUES ('#000', '#fff'), ('#fff', '#000000'), ('1D4ED8', 'FFFFFF'), ('#777777', '#ffffff'), ('#767676', '#FFF'), ('#949494', '#fff'), ('#fff', '#fff')) AS c(t, b);

-- print sizes
SELECT print_to_px(210, 'mm'), print_to_px(29.7, 'cm', 300), print_to_px(8.5, 'IN', 300), print_to_px(72, 'pt', 96), print_to_px(0, 'mm');
SELECT px_to_print(2480, 'mm'), px_to_print(1920, 'cm', 96), px_to_print(300, 'in'), px_to_print(96, 'pt', 96);

-- rem
SELECT px_to_rem(24), px_to_rem(18, 10), rem_to_px(1.5), rem_to_px(1.8, 10);

-- NULL in, NULL out
SELECT contrast_ratio(NULL, '#fff') IS NULL AS a, print_to_px(NULL, 'mm') IS NULL AS b, px_to_rem(NULL) IS NULL AS c;

-- wrong input
SELECT contrast_ratio('blue', '#fff');
SELECT contrast_ratio('#12345', '#fff');
SELECT contrast_ratio('##fff', '#fff');
SELECT contrast_ratio('', '#fff');
SELECT print_to_px(10, 'km');
SELECT print_to_px(-1, 'mm');
SELECT print_to_px(1, 'mm', 0);
SELECT px_to_print(-5, 'mm');
SELECT px_to_rem(16, 0);

-- a CHECK constraint that keeps unreadable pairs out of a table, and an index
CREATE TEMP TABLE theme (name text, text_color text, background text, CHECK (contrast_ratio(text_color, background) >= 4.5));
INSERT INTO theme VALUES ('blue', '#1d4ed8', '#ffffff');
INSERT INTO theme VALUES ('gray', '#999999', '#ffffff');
CREATE INDEX ON theme (relative_luminance(background));
SELECT name FROM theme;

-- the functions work when the schema is not in the search path
RESET search_path;
SELECT design.contrast_level('#1d4ed8', '#ffffff');
DROP TABLE theme;
DROP EXTENSION designcalc;
