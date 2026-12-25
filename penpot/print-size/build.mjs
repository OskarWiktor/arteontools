/** Puts texts.json into the panel: node build.mjs writes panel.html. */
import { readFileSync, writeFileSync } from 'node:fs';

const read = (name) => readFileSync(new URL(name, import.meta.url), 'utf8');
const texts = JSON.parse(read('texts.json'));
const keys = Object.keys(texts.en).join();
for (const [language, entries] of Object.entries(texts)) {
  if (Object.keys(entries).join() !== keys) throw new Error(`Keys differ in ${language}`);
}
const rows = Object.entries(texts).map(([code, entries]) => `  ${code}: ${JSON.stringify(entries)},`);
writeFileSync(
  new URL('panel.html', import.meta.url),
  read('panel.template.html').replace('/*TEXTS*/', () => `{\n${rows.join('\n')}\n}`),
);
