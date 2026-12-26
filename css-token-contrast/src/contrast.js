/** Contrast limits from WCAG 2.2, success criteria 1.4.3 and 1.4.6. */
export const LIMITS = {
  AA: { normal: 4.5, large: 3 },
  AAA: { normal: 7, large: 4.5 },
};

function linearChannel(byte) {
  const channel = byte / 255;
  return channel <= 0.04045 ? channel / 12.92 : ((channel + 0.055) / 1.055) ** 2.4;
}

function luminance({ r, g, b }) {
  return 0.2126 * linearChannel(r) + 0.7152 * linearChannel(g) + 0.0722 * linearChannel(b);
}

function drawOver(color, background) {
  const mix = (top, bottom) => Math.round(top * color.alpha + bottom * (1 - color.alpha));
  return {
    r: mix(color.r, background.r),
    g: mix(color.g, background.g),
    b: mix(color.b, background.b),
  };
}

/** Contrast ratio of a text color, which may be translucent, on an opaque background. */
export function contrastRatio(text, background) {
  const lights = [luminance(drawOver(text, background)), luminance(background)];
  return (Math.max(...lights) + 0.05) / (Math.min(...lights) + 0.05);
}

/** Rounds down, so that 4.499 is never shown as a passing 4.50. */
export function formatRatio(ratio) {
  return (Math.floor(ratio * 100 + 1e-9) / 100).toFixed(2);
}
