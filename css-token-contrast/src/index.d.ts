export type Level = 'AA' | 'AAA';

export interface ColorPair {
  /** The text color: a custom property such as "--text", or a color value. */
  text: string;
  /** One or more backgrounds the text appears on. */
  on: string | string[];
  /** Overrides the level for this pair. */
  level?: Level;
  /** Use the lower limit for large text: 24px and more, or bold from 18.66px. */
  largeText?: boolean;
}

export interface CheckOptions {
  pairs: ColorPair[];
  /** Selectors that switch a theme on, for example { dark: ".dark" }. */
  themes?: Record<string, string>;
  /** WCAG level. The default is "AA". */
  level?: Level;
}

export interface CssSource {
  css: string;
  /** Shown in messages about broken CSS. */
  file: string;
}

export interface PairResult {
  theme: string;
  text: string;
  background: string;
  ratio: number;
  limit: number;
  passes: boolean;
}

/** Measures every pair in every theme. */
export function checkPairs(sources: CssSource[], options: CheckOptions): PairResult[];

/** Reads CSS files and measures the color pairs in them. */
export function checkFiles(files: string[], options: CheckOptions): Promise<PairResult[]>;

/** Turns one path or a list of paths into absolute paths. */
export function resolveCssFiles(css: string | string[] | undefined, root: string): string[];

/** One line for a check without failures. */
export function formatSuccess(results: PairResult[]): string;

/** A list of the pairs below the limit. */
export function formatFailures(results: PairResult[]): string;
