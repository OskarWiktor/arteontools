import { createHash } from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { copyFile, mkdir, readFile, rm, writeFile } from 'node:fs/promises';
import { build } from 'esbuild';
import { create } from 'tar';

const manifest = JSON.parse(await readFile('src/manifest.json', 'utf8'));
const packageJson = JSON.parse(await readFile('package.json', 'utf8'));
if (manifest.version !== packageJson.version) {
  throw new Error(`Set the same version in package.json (${packageJson.version}) and src/manifest.json (${manifest.version}).`);
}

await Promise.all(['dist', 'publish'].map((folder) => rm(folder, { recursive: true, force: true })));
await Promise.all(['dist', 'publish'].map((folder) => mkdir(folder)));

const shared = { bundle: true, outdir: 'dist', platform: 'node', target: 'node20' };
await build({ ...shared, entryPoints: ['src/index.js'], format: 'iife' });
await build({ ...shared, entryPoints: ['src/selectRange.js'], format: 'cjs' });
await Promise.all(['manifest.json', 'panel.css', 'panel.js'].map((file) => copyFile(`src/${file}`, `dist/${file}`)));

// Joplin installs the archive and reads the description of the plugin from the JSON file beside it.
const archive = `publish/${manifest.id}.jpl`;
await create({ file: archive, cwd: 'dist', portable: true, strict: true }, [
  'index.js',
  'manifest.json',
  'panel.css',
  'panel.js',
  'selectRange.js',
]);
const hash = createHash('sha256').update(await readFile(archive)).digest('hex');
const git = (...args) => execFileSync('git', args, { encoding: 'utf8' }).trim();
await writeFile(
  `publish/${manifest.id}.json`,
  JSON.stringify(
    {
      ...manifest,
      _publish_hash: `sha256:${hash}`,
      _publish_commit: `${git('rev-parse', '--abbrev-ref', 'HEAD')}:${git('rev-parse', 'HEAD')}`,
    },
    null,
    2,
  ),
);
