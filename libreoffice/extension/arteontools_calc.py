"""ArteonTools for Calc: pixel, print size and colour contrast functions.

Everything is calculated locally. The extension never connects to the internet.
"""

import math
import re

import unohelper
from com.arteontools.calc import XArteonTools
from com.sun.star.lang import IllegalArgumentException, XServiceInfo

IMPLEMENTATION_NAME = "com.arteontools.calc.ArteonToolsImpl"
SERVICE_NAMES = ("com.sun.star.sheet.AddIn", "com.arteontools.calc.ArteonTools")

DEFAULT_BASE_SIZE = 16.0
DEFAULT_DPI = 96.0

UNITS_PER_INCH = {
    "mm": 25.4,
    "cm": 2.54,
    "m": 0.0254,
    "in": 1.0,
    "ft": 1.0 / 12.0,
    "pt": 72.0,
    "pc": 6.0,
}

SHORT_HEX = re.compile(r"^#?([0-9a-f]{3})$", re.IGNORECASE)
LONG_HEX = re.compile(r"^#?([0-9a-f]{6})$", re.IGNORECASE)


def optional_positive(value, default):
    """Return a positive number, or the default when the argument is left out."""
    if value is None or value == "":
        return default
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise ValueError("a number is expected")
    if not math.isfinite(value) or value <= 0:
        raise ValueError("the number has to be greater than zero")
    return float(value)


def units_per_inch(unit):
    key = unit.strip().lower()
    if key not in UNITS_PER_INCH:
        raise ValueError("unknown unit")
    return UNITS_PER_INCH[key]


def hex_digits(color):
    """Return six hexadecimal digits for a colour typed as text or as a number.

    Calc turns codes made only of digits into numbers and drops leading zeros,
    so 001122 reaches this function as 1122. One to three digits could mean
    either a short or a long code, and 0 is also what an empty cell gives,
    therefore such numbers are refused. A code with # in front always works.
    """
    if isinstance(color, (int, float)) and not isinstance(color, bool):
        if color != int(color) or not 1000 <= color <= 999999:
            raise ValueError("not a colour code")
        return "%06d" % int(color)
    if not isinstance(color, str):
        raise ValueError("a colour code is expected")
    text = color.strip()
    match = LONG_HEX.match(text)
    if match:
        return match.group(1)
    match = SHORT_HEX.match(text)
    if match:
        return "".join(digit * 2 for digit in match.group(1))
    raise ValueError("not a colour code")


def relative_luminance(color):
    digits = hex_digits(color)
    linear = []
    for start in (0, 2, 4):
        channel = int(digits[start:start + 2], 16) / 255.0
        if channel <= 0.04045:
            linear.append(channel / 12.92)
        else:
            linear.append(((channel + 0.055) / 1.055) ** 2.4)
    return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]


def contrast_ratio(text_color, background_color):
    first = relative_luminance(text_color)
    second = relative_luminance(background_color)
    return (max(first, second) + 0.05) / (min(first, second) + 0.05)


def contrast_level(ratio):
    """Name the WCAG level for normal text, or AA Large for text from 18 pt."""
    if ratio >= 7:
        return "AAA"
    if ratio >= 4.5:
        return "AA"
    if ratio >= 3:
        return "AA Large"
    return "Fail"


class ArteonTools(unohelper.Base, XArteonTools, XServiceInfo):
    def __init__(self, context):
        self.context = context

    def _run(self, calculate):
        try:
            return calculate()
        except (ValueError, OverflowError) as error:
            raise IllegalArgumentException(str(error), self, 0)

    def pxToRem(self, pixels, baseSize):
        return self._run(lambda: pixels / optional_positive(baseSize, DEFAULT_BASE_SIZE))

    def remToPx(self, rem, baseSize):
        return self._run(lambda: rem * optional_positive(baseSize, DEFAULT_BASE_SIZE))

    def pxToLength(self, pixels, unit, dpi):
        return self._run(
            lambda: pixels / optional_positive(dpi, DEFAULT_DPI) * units_per_inch(unit)
        )

    def lengthToPx(self, length, unit, dpi):
        return self._run(
            lambda: length / units_per_inch(unit) * optional_positive(dpi, DEFAULT_DPI)
        )

    def contrastRatio(self, textColor, backgroundColor):
        return self._run(lambda: contrast_ratio(textColor, backgroundColor))

    def contrastLevel(self, textColor, backgroundColor):
        return self._run(lambda: contrast_level(contrast_ratio(textColor, backgroundColor)))

    def getImplementationName(self):
        return IMPLEMENTATION_NAME

    def supportsService(self, name):
        return name in SERVICE_NAMES

    def getSupportedServiceNames(self):
        return SERVICE_NAMES


g_ImplementationHelper = unohelper.ImplementationHelper()
g_ImplementationHelper.addImplementation(ArteonTools, IMPLEMENTATION_NAME, SERVICE_NAMES)
