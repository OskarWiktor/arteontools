import type { CheckOptions } from 'css-token-contrast';
import type { Plugin } from 'vite';

export type { ColorPair } from 'css-token-contrast';

export interface ColorContrastOptions extends CheckOptions {
  /** CSS files that define the custom properties, relative to the Vite root. */
  css: string | string[];
  /** Stop the build when a pair is below the limit. The default is true. */
  failBuild?: boolean;
}

export default function colorContrast(options: ColorContrastOptions): Plugin;
