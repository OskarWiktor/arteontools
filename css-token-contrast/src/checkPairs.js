import { readColor } from './colorValue.js';
import { contrastRatio, formatRatio, LIMITS } from './contrast.js';
import { readThemes } from './themeVariables.js';

const PAIR_EXAMPLE = '{ text: "--text", on: ["--background"] }';

function normalizePair(pair, defaultLevel) {
  if (typeof pair?.text !== 'string' || !pair.on || pair.on.length === 0) {
    throw new Error(`Each pair needs a text color and at least one background, for example ${PAIR_EXAMPLE}.`);
  }
  const level = pair.level ?? defaultLevel;
  if (!Object.hasOwn(LIMITS, level)) {
    throw new Error(`Unknown level "${level}". Use "AA" or "AAA".`);
  }
  return {
    text: pair.text,
    backgrounds: [pair.on].flat(),
    limit: LIMITS[level][pair.largeText ? 'large' : 'normal'],
  };
}

function measure(text, background, theme) {
  const backgroundColor = readColor(background, theme);
  if (backgroundColor.alpha < 1) {
    throw new Error(`${background} is translucent, so its contrast depends on what is behind it. List an opaque color.`);
  }
  return contrastRatio(readColor(text, theme), backgroundColor);
}

/** Measures every pair in every theme. */
export function checkPairs(sources, { pairs, themes = {}, level = 'AA' }) {
  if (!Array.isArray(pairs) || pairs.length === 0) {
    throw new Error(`List the color pairs to check in "pairs", for example ${PAIR_EXAMPLE}.`);
  }
  const checks = pairs.map((pair) => normalizePair(pair, level));

  const results = [];
  for (const [name, variables] of readThemes(sources, themes)) {
    const theme = { variables, isDark: name === 'dark' };
    for (const { text, backgrounds, limit } of checks) {
      for (const background of backgrounds) {
        try {
          const ratio = measure(text, background, theme);
          results.push({ theme: name, text, background, limit, ratio, passes: ratio >= limit });
        } catch (error) {
          throw new Error(`${text} on ${background} (${name}): ${error.message}`, { cause: error });
        }
      }
    }
  }
  return results;
}

export function formatSuccess(results) {
  return `Color contrast is fine (pairs checked: ${results.length}).`;
}

export function formatFailures(results) {
  const failures = results.filter((result) => !result.passes);
  const lines = failures.map(
    ({ ratio, limit, text, background, theme }) =>
      `  ${formatRatio(ratio).padStart(5)}:1, needs ${limit}:1  ${text} on ${background} (${theme})`,
  );
  return [`Too hard to read: ${failures.length} of ${results.length} color pairs`, ...lines].join('\n');
}
