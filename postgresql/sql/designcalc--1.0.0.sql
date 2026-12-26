-- complain if the script is sourced in psql, rather than via CREATE EXTENSION
\echo Use "CREATE EXTENSION designcalc" to load this file. \quit

-- Relative luminance of a hex color from 0 (black) to 1 (white), as defined in WCAG 2.2.
-- Accepts 3 or 6 hex digits, with or without a leading #. Anything else raises an error.
CREATE FUNCTION relative_luminance(color text) RETURNS double precision
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE AS $$
DECLARE
    digits text := ltrim(btrim(color), '#');
    weights constant double precision[] := ARRAY[0.2126, 0.7152, 0.0722];
    channel double precision;
    total double precision := 0;
BEGIN
    IF btrim(color) !~ '^#?([0-9A-Fa-f]{3}|[0-9A-Fa-f]{6})$' THEN
        RAISE EXCEPTION 'invalid hex color: "%"', color
            USING ERRCODE = 'invalid_text_representation',
                  HINT = 'Use 3 or 6 hex digits, for example #1d4ed8.';
    END IF;
    IF length(digits) = 3 THEN
        digits := regexp_replace(digits, '(.)', '\1\1', 'g');
    END IF;
    FOR i IN 1..3 LOOP
        channel := get_byte(decode(substr(digits, 2 * i - 1, 2), 'hex'), 0) / 255.0::double precision;
        IF channel <= 0.04045 THEN
            channel := channel / 12.92;
        ELSE
            channel := power((channel + 0.055) / 1.055, 2.4);
        END IF;
        total := total + weights[i] * channel;
    END LOOP;
    RETURN total;
END;
$$;

COMMENT ON FUNCTION relative_luminance(text) IS 'WCAG relative luminance of a hex color, 0 to 1';

-- Contrast ratio of two hex colors from 1 to 21. The order of the colors does not matter.
CREATE FUNCTION contrast_ratio(text_color text, background text) RETURNS double precision
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE AS $$
DECLARE
    a double precision := @extschema@.relative_luminance(text_color);
    b double precision := @extschema@.relative_luminance(background);
BEGIN
    RETURN (greatest(a, b) + 0.05) / (least(a, b) + 0.05);
END;
$$;

COMMENT ON FUNCTION contrast_ratio(text, text) IS 'WCAG contrast ratio of two hex colors, 1 to 21';

-- AAA, AA or fail. The ratio is compared without rounding, so 4.48 is not AA.
CREATE FUNCTION contrast_level(text_color text, background text, large_text boolean DEFAULT false) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE AS $$
DECLARE
    ratio double precision := @extschema@.contrast_ratio(text_color, background);
BEGIN
    RETURN CASE
        WHEN ratio >= CASE WHEN large_text THEN 4.5 ELSE 7 END THEN 'AAA'
        WHEN ratio >= CASE WHEN large_text THEN 3 ELSE 4.5 END THEN 'AA'
        ELSE 'fail'
    END;
END;
$$;

COMMENT ON FUNCTION contrast_level(text, text, boolean) IS 'WCAG level of two hex colors: AAA, AA or fail';

-- Pixels for a printed length. Units: mm, cm, in, pt.
CREATE FUNCTION print_to_px(length numeric, unit text, dpi numeric DEFAULT 300) RETURNS integer
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE AS $$
DECLARE
    per_inch numeric := CASE lower(unit) WHEN 'mm' THEN 25.4 WHEN 'cm' THEN 2.54 WHEN 'in' THEN 1 WHEN 'pt' THEN 72 END;
BEGIN
    IF per_inch IS NULL THEN
        RAISE EXCEPTION 'unknown unit: "%"', unit
            USING ERRCODE = 'invalid_parameter_value', HINT = 'Use mm, cm, in or pt.';
    END IF;
    IF length < 0 OR dpi <= 0 THEN
        RAISE EXCEPTION 'length cannot be negative and dpi must be greater than 0'
            USING ERRCODE = 'invalid_parameter_value';
    END IF;
    RETURN round(length * dpi / per_inch)::integer;
END;
$$;

COMMENT ON FUNCTION print_to_px(numeric, text, numeric) IS 'Pixels needed to print a length in mm, cm, in or pt at a given DPI';

-- Printed length of a number of pixels, rounded to two decimal places.
CREATE FUNCTION px_to_print(pixels numeric, unit text, dpi numeric DEFAULT 300) RETURNS numeric
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE AS $$
DECLARE
    per_inch numeric := CASE lower(unit) WHEN 'mm' THEN 25.4 WHEN 'cm' THEN 2.54 WHEN 'in' THEN 1 WHEN 'pt' THEN 72 END;
BEGIN
    IF per_inch IS NULL THEN
        RAISE EXCEPTION 'unknown unit: "%"', unit
            USING ERRCODE = 'invalid_parameter_value', HINT = 'Use mm, cm, in or pt.';
    END IF;
    IF pixels < 0 OR dpi <= 0 THEN
        RAISE EXCEPTION 'pixels cannot be negative and dpi must be greater than 0'
            USING ERRCODE = 'invalid_parameter_value';
    END IF;
    RETURN round(pixels * per_inch / dpi, 2);
END;
$$;

COMMENT ON FUNCTION px_to_print(numeric, text, numeric) IS 'Print size of a number of pixels in mm, cm, in or pt at a given DPI';

-- Pixels to rem and back. base is the root font size in pixels.
CREATE FUNCTION px_to_rem(pixels numeric, base numeric DEFAULT 16) RETURNS numeric
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE AS $$
BEGIN
    IF base <= 0 THEN
        RAISE EXCEPTION 'base must be greater than 0' USING ERRCODE = 'invalid_parameter_value';
    END IF;
    RETURN round(pixels / base, 4);
END;
$$;

COMMENT ON FUNCTION px_to_rem(numeric, numeric) IS 'Pixels to rem units, base is the root font size';

CREATE FUNCTION rem_to_px(rem numeric, base numeric DEFAULT 16) RETURNS numeric
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE AS $$
BEGIN
    IF base <= 0 THEN
        RAISE EXCEPTION 'base must be greater than 0' USING ERRCODE = 'invalid_parameter_value';
    END IF;
    RETURN round(rem * base, 2);
END;
$$;

COMMENT ON FUNCTION rem_to_px(numeric, numeric) IS 'Rem units to pixels, base is the root font size';
