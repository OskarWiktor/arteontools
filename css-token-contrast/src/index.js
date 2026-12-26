import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { checkPairs } from './checkPairs.js';

export { checkPairs, formatFailures, formatSuccess } from './checkPairs.js';

/** Turns the "css" option into absolute paths. */
export function resolveCssFiles(css, root) {
  return [css ?? []].flat().map((file) => path.resolve(root, file));
}

/** Reads CSS files and measures the color pairs in them. */
export async function checkFiles(files, options) {
  if (files.length === 0) {
    throw new Error('Name the CSS file with your colors in "css", for example "src/index.css".');
  }
  const sources = await Promise.all(files.map(async (file) => ({ file, css: await readFile(file, 'utf8') })));
  return checkPairs(sources, options);
}
