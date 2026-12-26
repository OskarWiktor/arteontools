"""Add the WCAG contrast ratio of a text color and a background color to every row of a table."""

import argparse
import math
import re
import sys

HEX_COLOR = re.compile(r"#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6})")


def parse_color(text):
    """Return the red, green and blue channels of a color such as #1d4ed8 or fff."""
    match = HEX_COLOR.fullmatch(text.strip())
    if not match:
        raise ValueError(f'"{text}" is not a color. Write it like #1d4ed8 or fff.')
    digits = match.group(1)
    if len(digits) == 3:
        digits = "".join(digit * 2 for digit in digits)
    return [int(digits[start:start + 2], 16) for start in (0, 2, 4)]


def luminance(color):
    linear = []
    for channel in color:
        value = channel / 255
        linear.append(value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4)
    return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]


def contrast_ratio(first, second):
    darker, lighter = sorted((luminance(first), luminance(second)))
    return (lighter + 0.05) / (darker + 0.05)


def level(ratio, aa, aaa):
    if ratio >= aaa:
        return "AAA"
    return "AA" if ratio >= aa else "fail"


def result_columns(text_color, background):
    ratio = contrast_ratio(text_color, background)
    # The ratio is cut, not rounded, so a pair that fails never looks like 4.50.
    shown = math.floor(ratio * 100 + 0.0001) / 100
    return [f"{shown:.2f}", level(ratio, 4.5, 7), level(ratio, 3, 4.5)]


def column_value(fields, column):
    if column > len(fields):
        raise ValueError(f"there is no column {column}.")
    return fields[column - 1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", required=True)
    parser.add_argument("--output", required=True)
    parser.add_argument("--text-column", type=int, required=True)
    background = parser.add_mutually_exclusive_group(required=True)
    background.add_argument("--background-column", type=int)
    background.add_argument("--background-color")
    parser.add_argument("--header", action="store_true")
    args = parser.parse_args()

    with open(args.input, encoding="utf-8") as source, open(args.output, "w", encoding="utf-8") as target:
        for number, line in enumerate(source, 1):
            line = line.rstrip("\r\n")
            if not line:
                continue
            fields = line.split("\t")
            if args.header and number == 1:
                added = ["contrast_ratio", "normal_text", "large_text"]
            else:
                try:
                    back = args.background_color or column_value(fields, args.background_column)
                    added = result_columns(parse_color(column_value(fields, args.text_column)), parse_color(back))
                except ValueError as error:
                    sys.exit(f"Line {number}: {error}")
            print(*fields, *added, sep="\t", file=target)


if __name__ == "__main__":
    main()
