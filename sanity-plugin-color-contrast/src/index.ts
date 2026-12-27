import { definePlugin } from 'sanity';
import { colorPair } from './colorPair';

export type { ColorPairDefinition, ColorPairValue } from './colorPair';
export type { ContrastRequirement, Level } from './contrast';
export { readableOn } from './readableOn';

/** Adds the `colorPair` field type to the Studio. */
export const colorContrast = definePlugin({
  name: 'sanity-plugin-color-contrast',
  schema: { types: [colorPair] },
});
