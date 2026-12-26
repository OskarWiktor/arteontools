import assert from 'node:assert/strict';
import { test } from 'node:test';
import { checkPairs, formatFailures } from '../src/checkPairs.js';

const check = (css, options) => checkPairs([{ css, file: 'test.css' }], options);
const ratios = (results) => results.map(({ theme, ratio }) => `${theme} ${ratio.toFixed(2)}`);
const TEXT_ON_BG = { pairs: [{ text: '--text', on: '--bg' }] };

test('measures known ratios', () => {
  const css = ':root { --text: #000; --bg: #fff; --grey: #777; --readable: #767676 }';
  const results = check(css, {
    pairs: [
      { text: '--text', on: '--bg' },
      { text: '--grey', on: ['--bg'] },
      { text: '--readable', on: ['--bg'] },
    ],
  });
  assert.deepEqual(ratios(results), ['light 21.00', 'light 4.48', 'light 4.54']);
  assert.deepEqual(results.map((result) => result.passes), [true, false, true]);
});

test('uses the limit of the level and of large text', () => {
  const css = ':root { --text: #767676; --bg: #fff }';
  const limitOf = (pair, level) => check(css, { pairs: [{ text: '--text', on: '--bg', ...pair }], level })[0].limit;
  assert.equal(limitOf({}), 4.5);
  assert.equal(limitOf({ largeText: true }), 3);
  assert.equal(limitOf({}, 'AAA'), 7);
  assert.equal(limitOf({ largeText: true }, 'AAA'), 4.5);
  assert.equal(limitOf({ level: 'AA' }, 'AAA'), 4.5);
});

test('reads every color notation', () => {
  const notations = ['white', '#FFF', 'rgb(255 255 255)', 'rgba(255, 255, 255, 1)', 'hsl(0 0% 100%)', '0 0% 100%', 'oklch(1 0 0)', 'oklab(1 0 0)', 'lab(100 0 0)', 'hwb(0 100% 0%)', 'color(display-p3 1 1 1)'];
  for (const notation of notations) {
    const [{ ratio }] = check(`:root { --text: #000; --bg: ${notation} }`, TEXT_ON_BG);
    assert.equal(ratio.toFixed(1), '21.0', notation);
  }
});

test('adds the system dark theme and keeps the variables it does not change', () => {
  const css = `:root { --text: #000; --bg: var(--surface); --surface: #fff }
    @media (prefers-color-scheme: dark) { :root { --surface: #777 } }`;
  assert.deepEqual(ratios(check(css, TEXT_ON_BG)), ['light 21.00', 'dark 4.69']);
});

test('reads a dark theme nested in the root and one that can be switched off', () => {
  const nested = ':root { --text: #000; --bg: #fff; @media (prefers-color-scheme: dark) { --bg: #777 } }';
  const switchable = `:root { --text: #000; --bg: #fff }
    @media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) { --bg: #777 } }`;
  assert.deepEqual(ratios(check(nested, TEXT_ON_BG)), ['light 21.00', 'dark 4.69']);
  assert.deepEqual(ratios(check(switchable, TEXT_ON_BG)), ['light 21.00', 'dark 4.69']);
});

test('reads themes switched on by a selector', () => {
  const css = `:root, [data-theme="light"] { --text: #000; --bg: #fff }
    .dark { --bg: #777 } html[data-theme='sepia'] { --bg: #f4ecd8 }`;
  const themes = { dark: '.dark', sepia: '[data-theme="sepia"]' };
  assert.deepEqual(ratios(check(css, { ...TEXT_ON_BG, themes })), ['light 21.00', 'dark 4.69', 'sepia 17.84']);
});

test('reads Tailwind CSS 4 themes and layers', () => {
  const css = `@import "tailwindcss"; @custom-variant dark (&:is(.dark *));
    @theme inline { --color-text: var(--text) }
    @layer base { :root { --text: oklch(0.145 0 0); --bg: oklch(1 0 0) } .dark { --text: oklch(0.985 0 0); --bg: oklch(0.145 0 0) } }`;
  const results = check(css, { pairs: [{ text: '--color-text', on: '--bg' }], themes: { dark: '.dark' } });
  assert.deepEqual(ratios(results), ['light 19.80', 'dark 18.97']);
});

test('follows light-dark()', () => {
  const css = ':root { color-scheme: light dark; --text: #000; --bg: light-dark(rgb(255, 255, 255), #777) }';
  assert.deepEqual(ratios(check(css, TEXT_ON_BG)), ['light 21.00', 'dark 4.69']);
});

test('uses the fallback of var()', () => {
  const css = ':root { --text: var(--missing, #000); --bg: rgb(var(--channels)); --channels: 255 255 255 }';
  assert.deepEqual(ratios(check(css, TEXT_ON_BG)), ['light 21.00']);
});

test('draws a translucent text color over its background', () => {
  const css = ':root { --text: rgb(0 0 0 / 50%); --bg: #fff }';
  assert.deepEqual(ratios(check(css, TEXT_ON_BG)), ['light 3.95']);
});

test('ignores values behind other conditions and in components', () => {
  const css = `:root { --text: #000; --bg: #fff } .card { --bg: #000 } :root .card { --bg: #000 }
    @media print { :root { --bg: #000 } } @supports (color: red) { :root { --bg: #000 } }`;
  assert.deepEqual(ratios(check(css, TEXT_ON_BG)), ['light 21.00']);
});

test('explains what is wrong', () => {
  const root = (declarations) => `:root { ${declarations} }`;
  const cases = [
    [root('--bg: #fff'), TEXT_ON_BG, /--text on --bg \(light\): --text is not defined/],
    [root('--text: var(--text); --bg: #fff'), TEXT_ON_BG, /refers to itself/],
    [root('--text: 12px; --bg: #fff'), TEXT_ON_BG, /"12px" is not a color/],
    [root('--text: ; --bg: #fff'), TEXT_ON_BG, /is not a color/],
    [root('--text: color-mix(in oklab, red, blue); --bg: #fff'), TEXT_ON_BG, /color-mix.* is not a color/],
    [root('--text: #000; --bg: transparent'), TEXT_ON_BG, /--bg is translucent/],
    [root('--text: #000; --bg: #fff'), { ...TEXT_ON_BG, themes: { dark: '.night' } }, /theme "dark" \(\.night\)/],
    [root('--text: #000; --bg: #fff'), { ...TEXT_ON_BG, level: 'A' }, /Unknown level "A"/],
    ['', {}, /List the color pairs/],
    ['', { pairs: [] }, /List the color pairs/],
    ['', { pairs: ['--text'] }, /Each pair needs/],
    ['', { pairs: [{ text: '--text', on: [] }] }, /Each pair needs/],
    [':root { --text: #000', TEXT_ON_BG, /Unclosed block/],
  ];
  for (const [css, options, message] of cases) assert.throws(() => check(css, options), { message });
});

test('never rounds a failing ratio up to the limit', () => {
  const results = [{ passes: false, ratio: 4.4999, limit: 4.5, text: '--a', background: '--b', theme: 'light' }];
  assert.match(formatFailures(results), /4\.49:1, needs 4\.5:1 {2}--a on --b \(light\)/);
});
