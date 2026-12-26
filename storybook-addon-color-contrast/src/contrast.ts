import type { Level } from './types';

export interface Rgb {
  r: number;
  g: number;
  b: number;
}

/** Contrast limits from WCAG 2.2, success criteria 1.4.3 and 1.4.6. */
export const LIMITS: Record<Level, { normal: number; large: number }> = {
  AA: { normal: 4.5, large: 3 },
  AAA: { normal: 7, large: 4.5 },
};

function linearChannel(byte: number) {
  const channel = byte / 255;
  return channel <= 0.04045 ? channel / 12.92 : ((channel + 0.055) / 1.055) ** 2.4;
}

function luminance({ r, g, b }: Rgb) {
  return 0.2126 * linearChannel(r) + 0.7152 * linearChannel(g) + 0.0722 * linearChannel(b);
}

/** Contrast ratio of two opaque colors. */
export function contrastRatio(text: Rgb, background: Rgb) {
  const lights = [luminance(text), luminance(background)];
  return (Math.max(...lights) + 0.05) / (Math.min(...lights) + 0.05);
}

/** Rounds down, so that 4.499 is never shown as a passing 4.50. */
export function formatRatio(ratio: number) {
  return (Math.floor(ratio * 100 + 1e-9) / 100).toFixed(2);
}
