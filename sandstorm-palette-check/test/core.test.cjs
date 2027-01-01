const test = require('node:test');
const assert = require('node:assert');
const core = require('../web/core.js');

test('ratios and ratings', () => {
  const ratio = (a, b) => core.contrastRatio(core.parseHex(a), core.parseHex(b));
  assert.equal(core.formatRatio(ratio('#000', '#fff')), '21.00');
  assert.equal(core.ratingFor(ratio('#767676', '#fff')), 'AA');
  assert.equal(core.ratingFor(ratio('#777777', '#fff')), 'Large text');
  assert.equal(core.formatRatio(ratio('#777777', '#fff')), '4.47');
  assert.equal(core.ratingFor(ratio('#ccc', '#fff')), 'Too low');
});

test('nearest shade reaches the limit', () => {
  const shade = core.nearestPassingShade(core.parseHex('#F59E0B'), core.parseHex('#fff'), 4.5);
  assert.ok(core.contrastRatio(shade, core.parseHex('#fff')) >= 4.5);
});

test('pasted text', () => {
  const css = ':root{--brand-blue: #1d4ed8; --ink:#111;} $sun: #F59E0B; {"paper": "#fff"} #1D4ED8 a#abcdef #12345 #1234567 url(x#abc)';
  assert.deepEqual(core.parsePastedColors(css), [
    { name: 'brand-blue', hex: '#1D4ED8' },
    { name: 'ink', hex: '#111111' },
    { name: 'sun', hex: '#F59E0B' },
    { name: 'paper', hex: '#FFFFFF' },
  ]);
  assert.deepEqual(core.parsePastedColors('#abc\n#123456').map((color) => color.hex), ['#AABBCC', '#123456']);
  assert.deepEqual(core.parsePastedColors('no colors'), []);
});

test('CSS names are valid and unique', () => {
  const css = core.toCss([{ name: 'Żółty 1', hex: '#FFD700' }, { name: '', hex: '#000000' }, { name: 'color 2', hex: '#FFFFFF' }, { name: '青', hex: '#0000FF' }]);
  assert.deepEqual(css.match(/--[a-z0-9-]+/g), ['--zolty-1', '--color-2', '--color-2-2', '--color-4']);
});
