import assert from 'node:assert/strict';
import { mkdtemp, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { setTimeout as wait } from 'node:timers/promises';
import { after, before, test } from 'node:test';
import { build, createServer } from 'vite';
import colorContrast from '../src/index.js';

const READABLE = ':root { --text: #222; --bg: #fff } body { color: var(--text) }';
const UNREADABLE = ':root { --text: #aaa; --bg: #fff } body { color: var(--text) }';
const PAIRS = [{ text: '--text', on: ['--bg'] }];

let root;

before(async () => {
  root = await mkdtemp(path.join(tmpdir(), 'vite-color-contrast-'));
  await writeFile(path.join(root, 'index.html'), '<link rel="stylesheet" href="/app.css"><p>Text</p>');
});

after(() => rm(root, { recursive: true, force: true }));

async function viteConfig(css, options, messages) {
  await writeFile(path.join(root, 'app.css'), css);
  const log = (message) => void messages.push(message);
  return {
    root,
    configFile: false,
    customLogger: { info: log, warn: log, warnOnce: log, error: log, clearScreen() {}, hasErrorLogged: () => false, hasWarned: false },
    plugins: [colorContrast({ css: 'app.css', pairs: PAIRS, ...options })],
  };
}

async function runBuild(css, options) {
  const messages = [];
  await build(await viteConfig(css, options, messages));
  return messages.filter((message) => message.includes('vite-plugin-color-contrast'));
}

test('a readable theme builds', async () => {
  assert.deepEqual(await runBuild(READABLE), ['[vite-plugin-color-contrast] Color contrast is fine (pairs checked: 1).']);
});

test('an unreadable theme stops the build', async () => {
  await assert.rejects(runBuild(UNREADABLE), /Too hard to read: 1 of 1 color pairs\n\s+2\.32:1, needs 4\.5:1 {2}--text on --bg \(light\)/);
});

test('an unreadable theme only warns when failBuild is off', async () => {
  const [message] = await runBuild(UNREADABLE, { failBuild: false });
  assert.match(message, /Too hard to read: 1 of 1 color pairs/);
});

test('a missing file or setting stops the build', async () => {
  await assert.rejects(runBuild(READABLE, { css: 'missing.css' }), /missing\.css/);
  await assert.rejects(runBuild(READABLE, { css: undefined }), /Name the CSS file/);
  await assert.rejects(runBuild(READABLE, { pairs: undefined }), /List the color pairs/);
});

test('the dev server starts with a warning and checks again after a change', async () => {
  const messages = [];
  const server = await createServer({ ...(await viteConfig(UNREADABLE, {}, messages)), server: { port: 0 } });
  try {
    await server.listen();
    assert.ok(messages.some((message) => message.includes('Too hard to read')));
    await wait(500);
    await writeFile(path.join(root, 'app.css'), READABLE);
    for (let i = 0; i < 50 && !messages.some((message) => message.includes('pairs checked')); i += 1) await wait(100);
    assert.ok(messages.some((message) => message.includes('pairs checked: 1')));
  } finally {
    await server.close();
  }
});
