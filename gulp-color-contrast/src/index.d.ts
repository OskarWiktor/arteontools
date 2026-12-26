import type { CheckOptions } from 'css-token-contrast';
import type { Transform } from 'node:stream';

export type { ColorPair } from 'css-token-contrast';

export interface ColorContrastOptions extends CheckOptions {
  /** Stop the task when a pair is below the limit. The default is true. */
  failBuild?: boolean;
}

export default function colorContrast(options: ColorContrastOptions): Transform;
