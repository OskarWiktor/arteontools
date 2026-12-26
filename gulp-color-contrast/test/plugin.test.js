import assert from 'node:assert/strict';
import { Readable } from 'node:stream';
import { pipeline } from 'node:stream/promises';
import { test } from 'node:test';
import Vinyl from 'vinyl';
import colorContrast from '../src/index.js';

const PAIRS = [{ text: '--text', on: '--bg' }];
const cssFile = (path, css) => new Vinyl({ path, contents: Buffer.from(css) });

async function run(files, options = { pairs: PAIRS }) {
  const output = [];
  await pipeline(Readable.from(files), colorContrast(options), async (stream) => {
    for await (const file of stream) output.push(file);
  });
  return output;
}

test('passes readable files through unchanged', async () => {
  const file = cssFile('/app.css', ':root { --text: #000; --bg: #fff }');
  assert.deepEqual(await run([file]), [file]);
});

test('checks several files as one stylesheet', async () => {
  const files = [cssFile('/light.css', ':root { --text: #000; --bg: #fff }'), cssFile('/dark.css', '.dark { --bg: #111 }')];
  await assert.rejects(run(files, { pairs: PAIRS, themes: { dark: '.dark' } }), {
    plugin: 'gulp-color-contrast',
    message: /1 of 2 color pairs\n\s+1\.11:1, needs 4\.5:1 {2}--text on --bg \(dark\)/,
  });
});

test('only warns when failBuild is off', async () => {
  const files = [cssFile('/app.css', ':root { --text: #ccc; --bg: #fff }')];
  assert.equal((await run(files, { pairs: PAIRS, failBuild: false })).length, 1);
});

test('explains wrong input', async () => {
  await assert.rejects(run([]), /No CSS files came in/);
  await assert.rejects(run([new Vinyl({ path: '/folder' })]), /No CSS files came in/);
  await assert.rejects(run([new Vinyl({ path: '/a.css', contents: Readable.from(['a']) })]), /Streaming files/);
  await assert.rejects(run([cssFile('/app.css', 'a {}')], undefined), /not defined/);
  await assert.rejects(run([cssFile('/app.css', 'a {}')], {}), /List the color pairs/);
  await assert.rejects(run([cssFile('/photo.png', '\x89PNG\x00{')]), /photo\.png|not defined/);
});
