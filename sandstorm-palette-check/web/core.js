// WCAG 2.2 contrast maths. Colors are { r, g, b } with channels from 0 to 255.

const MAX_COLORS = 16;

function clampChannel(value) {
  const number = Number(value);
  return Number.isFinite(number) ? Math.min(255, Math.max(0, Math.round(number))) : 0;
}

function toColor(color) {
  return { r: clampChannel(color.r), g: clampChannel(color.g), b: clampChannel(color.b) };
}

function toHex(color) {
  const { r, g, b } = toColor(color);
  return '#' + [r, g, b].map((channel) => channel.toString(16).padStart(2, '0')).join('').toUpperCase();
}

function parseHex(text) {
  const match = /^#?([0-9a-f]{3}|[0-9a-f]{6})$/i.exec(String(text).trim());
  if (!match) return null;
  const hex = match[1].length === 3 ? match[1].replace(/./g, '$&$&') : match[1];
  return { r: parseInt(hex.slice(0, 2), 16), g: parseInt(hex.slice(2, 4), 16), b: parseInt(hex.slice(4, 6), 16) };
}

function luminance(color) {
  const { r, g, b } = toColor(color);
  const [lr, lg, lb] = [r, g, b].map((channel) => {
    const share = channel / 255;
    return share <= 0.04045 ? share / 12.92 : ((share + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * lr + 0.7152 * lg + 0.0722 * lb;
}

function contrastRatio(first, second) {
  const a = luminance(first);
  const b = luminance(second);
  return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
}

// Rounds down, so a ratio of 4.499 is never shown as 4.5.
function formatRatio(ratio) {
  return (Math.floor(ratio * 100 + 1e-9) / 100).toFixed(2);
}

// The closest darker or lighter shade that reaches the limit, or null when neither does.
function nearestPassingShade(color, background, limit) {
  const start = toColor(color);
  if (contrastRatio(start, background) >= limit) return start;
  let best = null;
  for (const end of [0, 255]) {
    for (let step = 1; step <= 255; step += 1) {
      const share = step / 255;
      const shade = toColor({
        r: start.r + (end - start.r) * share,
        g: start.g + (end - start.g) * share,
        b: start.b + (end - start.b) * share,
      });
      if (contrastRatio(shade, background) < limit) continue;
      const distance = Math.hypot(shade.r - start.r, shade.g - start.g, shade.b - start.b);
      if (!best || distance < best.distance) best = { shade, distance };
      break;
    }
  }
  return best && best.shade;
}

// Collects the hex colors from pasted text, such as CSS variables, with their names when they have one.
function parsePastedColors(text) {
  const found = new Map();
  const pattern = /(?:^|[\s;{,"'])(?:(?:--|\$|@)?([a-z][\w-]*)["']?\s*:\s*["']?)?(#(?:[0-9a-f]{6}|[0-9a-f]{3}))(?![\w-])/gi;
  for (const match of String(text).matchAll(pattern)) {
    const hex = toHex(parseHex(match[2]));
    if (!found.has(hex)) found.set(hex, { name: (match[1] || '').slice(0, 40), hex });
  }
  return [...found.values()];
}

function ratingFor(ratio) {
  if (ratio >= 7) return 'AAA';
  if (ratio >= 4.5) return 'AA';
  if (ratio >= 3) return 'Large text';
  return 'Too low';
}

function cssName(name, index, used) {
  const base = name.trim().toLowerCase().normalize('NFKD').replace(/\p{M}/gu, '').replace(/ł/g, 'l').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '') || `color-${index + 1}`;
  let candidate = base;
  for (let number = 2; used.has(candidate); number += 1) candidate = `${base}-${number}`;
  used.add(candidate);
  return candidate;
}

function toCss(colors) {
  const used = new Set();
  return `:root {\n${colors.map((color, index) => `  --${cssName(color.name, index, used)}: ${color.hex};`).join('\n')}\n}`;
}

if (typeof module !== 'undefined') {
  module.exports = { MAX_COLORS, parseHex, toHex, contrastRatio, formatRatio, nearestPassingShade, parsePastedColors, ratingFor, toCss };
}
