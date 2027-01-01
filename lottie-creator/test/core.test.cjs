const test = require('node:test');
const assert = require('node:assert');
const { readFileSync } = require('node:fs');
const { join } = require('node:path');

const source = readFileSync(join(__dirname, '../src/core.js'), 'utf8');
const { contrastRatio, formatRatio, nearestPassingShade, parseHex, toHex } = new Function(
  `${source}; return { contrastRatio, formatRatio, nearestPassingShade, parseHex, toHex };`,
)();
const white = parseHex('#FFF');
const black = parseHex('000000');

test('known ratios', () => {
  assert.equal(formatRatio(contrastRatio(black, white)), '21.00');
  assert.equal(formatRatio(contrastRatio(parseHex('#767676'), white)), '4.54');
  assert.equal(formatRatio(contrastRatio(parseHex('#777777'), white)), '4.47');
  assert.equal(formatRatio(contrastRatio(white, white)), '1.00');
});

test('a ratio just below the limit is not rounded up', () => {
  assert.equal(formatRatio(4.4999), '4.49');
});

test('every shade that is offered passes, and it is null only when black and white fail', () => {
  for (let i = 0; i < 4000; i += 1) {
    const color = { r: (i * 37) % 256, g: (i * 91) % 256, b: (i * 151) % 256 };
    const back = { r: (i * 13) % 256, g: (i * 59) % 256, b: (i * 211) % 256 };
    for (const limit of [3, 4.5, 7]) {
      const shade = nearestPassingShade(color, back, limit);
      if (shade) assert.ok(contrastRatio(shade, back) >= limit);
      else assert.ok(Math.max(contrastRatio(black, back), contrastRatio(white, back)) < limit);
    }
  }
});

test('wrong input', () => {
  for (const text of ['', 'red', '#12', '#12345', '<b>', '#GGGGGG', null, undefined]) assert.equal(parseHex(text), null);
  assert.equal(toHex({ r: -4, g: 300, b: NaN }), '#00FF00');
});
