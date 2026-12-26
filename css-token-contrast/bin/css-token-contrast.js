#!/usr/bin/env node
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { checkFiles, formatFailures, formatSuccess, resolveCssFiles } from '../src/index.js';

const DEFAULT_CONFIG = 'color-contrast.json';
const USAGE = `Usage: css-token-contrast [config file]

Reads ${DEFAULT_CONFIG} when no file is given. An example of its content:

{
  "css": "src/index.css",
  "themes": { "dark": ".dark" },
  "pairs": [{ "text": "--text", "on": ["--background", "--card"] }]
}`;

async function readConfig(file) {
  const content = await readFile(file, 'utf8');
  try {
    return JSON.parse(content);
  } catch (error) {
    throw new Error(`${file} is not valid JSON: ${error.message}`, { cause: error });
  }
}

/** Returns the exit code: 0 when every pair passes and 1 when one of them does not. */
async function run(configFile) {
  const { css, ...options } = await readConfig(configFile);
  const files = resolveCssFiles(css, path.dirname(path.resolve(configFile)));
  const results = await checkFiles(files, options);
  const passes = results.every((result) => result.passes);
  console.log(passes ? formatSuccess(results) : formatFailures(results));
  return passes ? 0 : 1;
}

const [argument = DEFAULT_CONFIG] = process.argv.slice(2);

if (argument === '--help' || argument === '-h') {
  console.log(USAGE);
} else {
  try {
    process.exitCode = await run(argument);
  } catch (error) {
    console.error(`${error.message}\n\nRun "css-token-contrast --help" for an example.`);
    process.exitCode = 2;
  }
}
