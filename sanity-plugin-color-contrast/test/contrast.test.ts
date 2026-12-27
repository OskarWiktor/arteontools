import { describe, expect, it } from 'vitest';
import { contrastRatio, findReadableShade, formatRatio, getLimit, parseHex, toHex } from '../src/contrast';
import { readableOn } from '../src/readableOn';

const color = (hex: string) => parseHex(hex)!;

describe('parseHex', () => {
  it('reads short and long codes, with or without the hash', () => {
    expect(['#fff', '1D4ED8', ' #1d4ed8 '].map((value) => toHex(color(value)))).toEqual(['#ffffff', '#1d4ed8', '#1d4ed8']);
  });

  it.each(['', '#', '#12', '#1234', '#12345678', 'red', '#gggggg', '🙂🙂🙂'])('rejects "%s"', (value) => {
    expect(parseHex(value)).toBeUndefined();
  });
});

describe('contrast', () => {
  it('matches the known values from WCAG', () => {
    expect(contrastRatio(color('#000'), color('#fff'))).toBeCloseTo(21, 5);
    expect(contrastRatio(color('#767676'), color('#fff'))).toBeCloseTo(4.54, 2);
    expect(contrastRatio(color('#777'), color('#fff'))).toBeLessThan(4.5);
  });

  it('rounds down', () => {
    expect([4.499, 21, 1, 3.5].map(formatRatio)).toEqual(['4.49:1', '21:1', '1:1', '3.5:1']);
  });

  it('knows the four limits', () => {
    expect([getLimit(), getLimit({ largeText: true }), getLimit({ level: 'AAA' }), getLimit({ level: 'AAA', largeText: true })]).toEqual([4.5, 3, 7, 4.5]);
  });
});

describe('findReadableShade', () => {
  it('keeps a color that passes', () => {
    expect(findReadableShade(color('#1d4ed8'), color('#fff'), 4.5)).toEqual(color('#1d4ed8'));
  });

  it('finds a shade for every pair where black or white would pass', () => {
    const channels = [0, 51, 119, 187, 255];
    const colors = channels.flatMap((r) => channels.flatMap((g) => channels.map((b) => [r, g, b] as [number, number, number])));
    for (const text of colors) {
      for (const background of colors) {
        const shade = findReadableShade(text, background, 4.5);
        expect(contrastRatio(shade!, background)).toBeGreaterThanOrEqual(4.5);
      }
    }
  });

  it('gives up when the background is too close to the middle', () => {
    expect(findReadableShade(color('#f00'), color('#808080'), 7)).toBeUndefined();
  });
});

describe('readableOn', () => {
  const validate = (value: unknown, background: unknown, options = {}) =>
    readableOn('background', options)(value, { parent: { background } } as never);

  it('accepts a readable pair as strings and as color objects', () => {
    expect(validate('#111', '#fff')).toBe(true);
    expect(validate({ _type: 'color', hex: '#111111' }, { hex: '#ffffff' })).toBe(true);
  });

  it('explains a pair that is hard to read', () => {
    expect(validate('#999', '#fff')).toBe('This text is hard to read: its contrast is 2.84:1, and level AA asks for 4.5:1.');
    expect(validate('#767676', '#fff', { level: 'AAA' })).toContain('level AAA asks for 7:1');
  });

  it.each([[undefined, '#fff'], ['#999', undefined], ['#999', null], ['blue', '#fff'], [42, '#fff'], [{ hex: 7 }, '#fff']])(
    'stays silent while a color is missing or unknown: %s on %s',
    (value, background) => expect(validate(value, background)).toBe(true),
  );
});
