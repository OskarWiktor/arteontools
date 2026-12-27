export type Level = 'AA' | 'AAA';

export interface ContrastRequirement {
  /** WCAG level. The default is "AA". */
  level?: Level;
  /** Use the lower limit for large text: 24px and more, or bold from 18.66px. */
  largeText?: boolean;
}

export type Rgb = [red: number, green: number, blue: number];

const BLACK: Rgb = [0, 0, 0];
const WHITE: Rgb = [255, 255, 255];

/** Contrast limits from WCAG 2.2, success criteria 1.4.3 and 1.4.6. */
const LIMITS = {
  AA: { normal: 4.5, large: 3 },
  AAA: { normal: 7, large: 4.5 },
};

export function getLimit({ level = 'AA', largeText = false }: ContrastRequirement = {}): number {
  return LIMITS[level][largeText ? 'large' : 'normal'];
}

/** Reads "#rgb" and "#rrggbb", with or without the hash. Returns undefined for anything else. */
export function parseHex(value: string): Rgb | undefined {
  const digits = value.trim().replace(/^#/, '');
  if (!/^([\da-f]{3}|[\da-f]{6})$/i.test(digits)) return undefined;
  const full = digits.length === 3 ? [...digits].map((digit) => digit + digit).join('') : digits;
  return [0, 2, 4].map((start) => parseInt(full.slice(start, start + 2), 16)) as Rgb;
}

export function toHex(color: Rgb): string {
  return `#${color.map((channel) => channel.toString(16).padStart(2, '0')).join('')}`;
}

function linearChannel(byte: number): number {
  const channel = byte / 255;
  return channel <= 0.04045 ? channel / 12.92 : ((channel + 0.055) / 1.055) ** 2.4;
}

function luminance([red, green, blue]: Rgb): number {
  return 0.2126 * linearChannel(red) + 0.7152 * linearChannel(green) + 0.0722 * linearChannel(blue);
}

/** Contrast ratio from 1 (no difference) to 21 (black on white). */
export function contrastRatio(first: Rgb, second: Rgb): number {
  const lights = [luminance(first), luminance(second)];
  return (Math.max(...lights) + 0.05) / (Math.min(...lights) + 0.05);
}

/** Rounds down, so that 4.499 is never shown as a passing 4.5. */
export function formatRatio(ratio: number): string {
  return `${Math.floor(ratio * 100 + 1e-9) / 100}:1`;
}

function mix(color: Rgb, target: Rgb, step: number): Rgb {
  return color.map((channel, index) => Math.round((channel * (255 - step) + target[index] * step) / 255)) as Rgb;
}

/** Darkens and lightens the text color in small steps and returns the first shade that reaches the limit. */
export function findReadableShade(text: Rgb, background: Rgb, limit: number): Rgb | undefined {
  for (let step = 0; step <= 255; step++) {
    for (const target of [BLACK, WHITE]) {
      const shade = mix(text, target, step);
      if (contrastRatio(shade, background) >= limit) return shade;
    }
  }
  return undefined;
}
