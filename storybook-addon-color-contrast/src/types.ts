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

/** The value of `parameters.colorContrast`. */
export interface ColorContrastParameters {
  pairs: ColorPair[];
  /** WCAG level. The default is "AA". */
  level?: Level;
}

export interface PairResult {
  text: string;
  background: string;
  textColor: string;
  backgroundColor: string;
  limit: number;
  ratio?: number;
  /** Why the pair could not be measured. */
  problem?: string;
}
