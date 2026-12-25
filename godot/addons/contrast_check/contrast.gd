@tool
extends RefCounted
## WCAG 2 contrast of two colors.
##
## Usable in your own code: [code]Contrast.ratio(Color.WHITE, Color.BLACK)[/code].

const AA := 4.5
const AA_LARGE := 3.0
const AAA := 7.0
const AAA_LARGE := 4.5

## WCAG calls text large from 18 points, which is 24 CSS pixels.
const LARGE_TEXT_SIZE := 24


## Returns the ratio from 1 (same luminance) to 21 (black on white). A
## translucent text color is drawn over the background first.
static func ratio(text: Color, background: Color) -> float:
	var drawn := background.blend(text)
	var first := luminance(drawn)
	var second := luminance(background)
	return (maxf(first, second) + 0.05) / (minf(first, second) + 0.05)


## Relative luminance from 0 (black) to 1 (white). Alpha is ignored.
static func luminance(color: Color) -> float:
	return (
		0.2126 * _linear(color.r) + 0.7152 * _linear(color.g) + 0.0722 * _linear(color.b)
	)


## Returns the lowest ratio that meets the level.
static func required(strict: bool, large: bool) -> float:
	if strict:
		return AAA_LARGE if large else AAA
	return AA_LARGE if large else AA


## Cuts the ratio to two decimals. Rounding up could show 4.50 for a color
## that fails.
static func format_ratio(value: float) -> String:
	return "%.2f:1" % (floorf(value * 100.0 + 0.0001) / 100.0)


static func _linear(channel: float) -> float:
	var value := clampf(channel, 0.0, 1.0)
	if value <= 0.04045:
		return value / 12.92
	return pow((value + 0.055) / 1.055, 2.4)
