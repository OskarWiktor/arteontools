"""WCAG 2 contrast between colors, without any QGIS dependency."""


def _channel(value):
    c = value / 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def luminance(rgb):
    """Relative luminance of a color given as (red, green, blue) from 0 to 255."""
    r, g, b = (_channel(v) for v in rgb)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def ratio(first, second):
    """Contrast ratio from 1 to 21 between two (red, green, blue) colors."""
    a = luminance(first)
    b = luminance(second)
    return (max(a, b) + 0.05) / (min(a, b) + 0.05)


def level(value, large_text=False):
    """WCAG level reached by a contrast ratio: 'AAA', 'AA' or 'fail'."""
    aaa, aa = (4.5, 3.0) if large_text else (7.0, 4.5)
    if value >= aaa:
        return "AAA"
    if value >= aa:
        return "AA"
    return "fail"


def blend(color, alpha, background):
    """A color with opacity from 0 to 1 as it looks over an opaque background."""
    alpha = min(1.0, max(0.0, alpha))
    return tuple(round(c * alpha + b * (1 - alpha)) for c, b in zip(color, background))


def format_ratio(value):
    """Ratio written like 4.49:1, cut and not rounded, so 4.499 never shows as 4.50."""
    return "{:.2f}:1".format(int(value * 100 + 1e-9) / 100.0)
