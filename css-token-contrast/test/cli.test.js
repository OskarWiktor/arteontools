import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { after, test } from 'node:test';
import { fileURLToPath } from 'node:url';

const COMMAND = fileURLToPath(new URL('../bin/css-token-contrast.js', import.meta.url));
const folder = mkdtempSync(path.join(tmpdir(), 'css-token-contrast-'));

after(() => rmSync(folder, { recursive: true, force: true }));

function run({ css = ':root { --text: #000; --bg: #fff }', config, args = [] }) {
  writeFileSync(path.join(folder, 'app.css'), css);
  if (config !== undefined) writeFileSync(path.join(folder, 'color-contrast.json'), config);
  return spawnSync(process.execPath, [COMMAND, ...args], { cwd: folder, encoding: 'utf8' });
}

const CONFIG = JSON.stringify({ css: 'app.css', pairs: [{ text: '--text', on: '--bg' }] });

test('explains how to start without a config file', () => {
  const { status, stderr } = run({});
  assert.equal(status, 2);
  assert.match(stderr, /color-contrast\.json[\s\S]*--help/);
  assert.equal(run({ args: ['--help'] }).status, 0);
});

test('ends with 0 for readable and 1 for unreadable colors', () => {
  assert.equal(run({ config: CONFIG }).status, 0);
  const { status, stdout } = run({ config: CONFIG, css: ':root { --text: #ccc; --bg: #fff }' });
  assert.equal(status, 1);
  assert.match(stdout, /1\.60:1, needs 4\.5:1/);
});

test('resolves paths from the folder of the config file', () => {
  run({ config: CONFIG });
  const { status } = spawnSync(process.execPath, [COMMAND, path.join(folder, 'color-contrast.json')], { cwd: tmpdir() });
  assert.equal(status, 0);
});

test('ends with 2 for wrong settings', () => {
  assert.match(run({ config: '{ css: }' }).stderr, /not valid JSON/);
  assert.match(run({ config: '{}' }).stderr, /Name the CSS file/);
  assert.equal(run({ config: '{ "css": "missing.css", "pairs": [] }' }).status, 2);
});
