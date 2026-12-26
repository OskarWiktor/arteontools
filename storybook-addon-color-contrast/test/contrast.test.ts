import { expect, test } from 'vitest';
import { contrastRatio, formatRatio } from '../src/contrast';

const WHITE = { r: 255, g: 255, b: 255 };
const grey = (level: number) => ({ r: level, g: level, b: level });

test('measures known ratios in either order', () => {
  expect(contrastRatio(grey(0), WHITE)).toBeCloseTo(21, 5);
  expect(contrastRatio(WHITE, grey(0))).toBeCloseTo(21, 5);
  expect(contrastRatio(WHITE, WHITE)).toBe(1);
  expect(contrastRatio(grey(0x77), WHITE)).toBeCloseTo(4.48, 2);
  expect(contrastRatio(grey(0x76), WHITE)).toBeCloseTo(4.54, 2);
});

test('never rounds a failing ratio up to the limit', () => {
  expect(formatRatio(4.4999)).toBe('4.49');
  expect(formatRatio(4.5)).toBe('4.50');
  expect(formatRatio(21)).toBe('21.00');
});
