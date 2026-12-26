const { converter, formatHex, parse } = require('culori');

const toRgb = converter('rgb');

function isByte(value) {
  return typeof value === 'number' && value >= 0 && value <= 255;
}

/** Reads a CSS color, a hex value without "#", { r, g, b } or [r, g, b] with channels from 0 to 255. */
function readColor(input) {
  let color;
  if (typeof input === 'string') {
    color = toRgb(parse(input.trim().toLowerCase()));
  } else if (input && typeof input === 'object') {
    const [r, g, b] = Array.isArray(input) ? input : [input.r, input.g, input.b];
    if ([r, g, b].every(isByte)) color = { mode: 'rgb', r: r / 255, g: g / 255, b: b / 255 };
  }
  if (!color) throw new Error(`${JSON.stringify(input) ?? 'An empty value'} is not a color.`);
  if ((color.alpha ?? 1) < 1) {
    throw new Error(`${JSON.stringify(input)} is translucent, so its contrast depends on what is behind it.`);
  }
  // The contrast has to match the color that is sent on, so both use the rounded value.
  return formatHex(color);
}

function linearChannel(channel) {
  return channel <= 0.04045 ? channel / 12.92 : ((channel + 0.055) / 1.055) ** 2.4;
}

function luminance(hex) {
  const { r, g, b } = parse(hex);
  return 0.2126 * linearChannel(r) + 0.7152 * linearChannel(g) + 0.0722 * linearChannel(b);
}

/** WCAG contrast ratio of two hex colors. */
function contrastRatio(first, second) {
  const lights = [luminance(first), luminance(second)];
  return (Math.max(...lights) + 0.05) / (Math.min(...lights) + 0.05);
}

/** Returns the text color that stands out most from the background. */
function pickTextColor(background, textColors) {
  const [best] = textColors
    .map((color) => ({ color, ratio: contrastRatio(color, background) }))
    .sort((a, b) => b.ratio - a.ratio);
  return best;
}

module.exports = { pickTextColor, readColor };
