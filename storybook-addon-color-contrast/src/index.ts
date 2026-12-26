import { definePreviewAddon } from 'storybook/internal/csf';
import * as preview from './preview';
import type { ColorContrastParameters } from './types';

export type { ColorContrastParameters, ColorPair, Level } from './types';

export interface ColorContrastTypes {
  parameters: {
    /** Color pairs shown in the Color contrast panel. */
    colorContrast?: ColorContrastParameters;
  };
}

/** For projects that use the CSF factories: `definePreview({ addons: [colorContrast()] })`. */
export default () => definePreviewAddon<ColorContrastTypes>(preview as never);
