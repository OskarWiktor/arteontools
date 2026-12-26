import { computeColor, isOpaque, readPaintedColors } from './browserColor';
import { contrastRatio, LIMITS } from './contrast';
import type { ColorContrastParameters, PairResult } from './types';

function measure(text: string, background: string, limit: number, place: Element): PairResult {
  const textColor = computeColor(text, place);
  const backgroundColor = computeColor(background, place);
  const result = {
    text,
    background,
    limit,
    textColor: textColor ?? '',
    backgroundColor: backgroundColor ?? '',
  };

  if (!textColor) return { ...result, problem: `${text} is not a color here.` };
  if (!backgroundColor) return { ...result, problem: `${background} is not a color here.` };

  if (!isOpaque(backgroundColor)) {
    return { ...result, problem: `${background} is translucent. List an opaque background.` };
  }
  const painted = readPaintedColors(textColor, backgroundColor);
  return { ...result, ratio: contrastRatio(painted.text, painted.background) };
}

export function measurePairs({ pairs, level = 'AA' }: ColorContrastParameters, place: Element): PairResult[] {
  return pairs.flatMap((pair) => {
    const limits = LIMITS[pair.level ?? level] ?? LIMITS.AA;
    const limit = pair.largeText ? limits.large : limits.normal;
    return [pair.on].flat().map((background) => measure(pair.text, background, limit, place));
  });
}
