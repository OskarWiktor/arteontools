"""
    DesignCalc

Calculators for people who prepare graphics and websites: WCAG contrast of two
colors, print sizes in pixels and back, and pixels in rem. The formulas match
the calculators on https://arteontools.com.
"""
module DesignCalc

export contrast_ratio, contrast_level, format_ratio, print_pixels, print_size, px_to_rem

const MAXIMUM = 1_000_000
const UNITS = Dict("mm" => 1.0, "cm" => 10.0, "in" => 25.4, "pt" => 25.4 / 72)

function parse_color(text::AbstractString, name::AbstractString)
    hex = strip(text)
    startswith(hex, '#') && (hex = hex[nextind(hex, 1):end])
    if !(length(hex) in (3, 6)) || !all(c -> isascii(c) && isxdigit(c), hex)
        throw(ArgumentError("$name: \"$text\" is not a color. Write it like #1d4ed8 or fff."))
    end
    length(hex) == 3 && (hex = join(c^2 for c in hex))
    return [parse(Int, hex[i:i+1]; base = 16) for i in (1, 3, 5)]
end

function parse_color(rgb::Union{AbstractVector{<:Integer},NTuple{3,Integer}}, name::AbstractString)
    if length(rgb) != 3 || any(c -> !(0 <= c <= 255), rgb)
        throw(ArgumentError("$name must have three integers from 0 to 255."))
    end
    return collect(Int, rgb)
end

parse_color(value, name::AbstractString) =
    throw(ArgumentError("$name must be a hex color like \"#1d4ed8\" or three integers from 0 to 255."))

function luminance(rgb)
    linear(c) = (v = c / 255; v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055)^2.4)
    return 0.2126 * linear(rgb[1]) + 0.7152 * linear(rgb[2]) + 0.0722 * linear(rgb[3])
end

"""
    contrast_ratio(text, background) -> Float64

WCAG 2 contrast ratio of two colors, from 1 to 21. A color is a string such as
`"#1d4ed8"`, `"1d4ed8"` or `"fff"`, or three integers from 0 to 255.

```julia
julia> format_ratio(contrast_ratio("#767676", "#ffffff"))
"4.54:1"
```
"""
function contrast_ratio(text, background)
    a = luminance(parse_color(text, "text")) + 0.05
    b = luminance(parse_color(background, "background")) + 0.05
    return max(a, b) / min(a, b)
end

"""
    format_ratio(ratio) -> String

The ratio as `"4.54:1"`. It is cut to two decimals, not rounded, so a pair that
fails AA never shows 4.50:1.
"""
function format_ratio(ratio::Real)
    cut = floor(Int, ratio * 100 + 1e-4)
    return string(cut ÷ 100, '.', lpad(cut % 100, 2, '0'), ":1")
end

"""
    contrast_level(text, background) -> (normal = ..., large = ...)

WCAG level as `"AAA"`, `"AA"` or `"fail"`. Normal text needs 4.5:1 for AA and
7:1 for AAA, large text 3:1 for AA and 4.5:1 for AAA.
"""
function contrast_level(text, background)
    ratio = contrast_ratio(text, background)
    level(aa, aaa) = ratio >= aaa ? "AAA" : ratio >= aa ? "AA" : "fail"
    return (normal = level(4.5, 7), large = level(3, 4.5))
end

function number(value::Real, name)
    if value isa Bool || !isfinite(value) || value <= 0 || value > MAXIMUM
        throw(ArgumentError("$name must be a number above 0 and up to 1000000."))
    end
    return Float64(value)
end

function number(value::AbstractString, name)
    parsed = tryparse(Float64, replace(strip(value), ',' => '.'; count = 1))
    parsed === nothing && throw(ArgumentError("$name must be a number above 0 and up to 1000000."))
    return number(parsed, name)
end

number(value, name) = throw(ArgumentError("$name must be a number above 0 and up to 1000000."))

function unit_mm(unit)
    key = lowercase(strip(string(unit)))
    haskey(UNITS, key) || throw(ArgumentError("unit must be \"mm\", \"cm\", \"in\" or \"pt\"."))
    return UNITS[key]
end

"""
    print_pixels(width, height, unit, dpi) -> (width, height)

Whole pixels that a print needs at `dpi` dots per inch. `unit` is `"mm"`,
`"cm"`, `"in"` or `"pt"`. Numbers may be strings with a decimal comma.

```julia
julia> print_pixels(21, 29.7, "cm", 300)
(2480, 3508)
```
"""
function print_pixels(width, height, unit, dpi)
    mm = unit_mm(unit)
    d = number(dpi, "dpi")
    w = round(Int, number(width, "width") * mm / 25.4 * d)
    h = round(Int, number(height, "height") * mm / 25.4 * d)
    (w < 1 || h < 1) && throw(ArgumentError("This print is smaller than one pixel."))
    return (w, h)
end

"""
    print_size(width, height, dpi, unit = "cm") -> (width, height)

Print size of an image of `width` x `height` pixels at `dpi`, not rounded.
"""
function print_size(width, height, dpi, unit = "cm")
    factor = 25.4 / unit_mm(unit) / number(dpi, "dpi")
    return (number(width, "width") * factor, number(height, "height") * factor)
end

"""
    px_to_rem(px, base = 16) -> Float64

Pixels in rem. `base` is the root font size, 16 px in browsers by default.
"""
px_to_rem(px, base = 16) = number(px, "px") / number(base, "base")

end
