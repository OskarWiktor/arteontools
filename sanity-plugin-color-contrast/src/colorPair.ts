import { defineField, defineType, type ObjectDefinition } from 'sanity';
import { ColorPairInput } from './ColorPairInput';
import { ColorPairSwatch } from './ColorPairSwatch';
import { type ContrastRequirement, parseHex } from './contrast';
import { describeContrast } from './readableOn';

export const COLOR_PAIR_TYPE = 'colorPair';

export interface ColorPairValue {
  _type?: typeof COLOR_PAIR_TYPE;
  text?: string;
  background?: string;
}

export interface ColorPairDefinition extends Omit<ObjectDefinition, 'type' | 'fields' | 'options'> {
  type: typeof COLOR_PAIR_TYPE;
  options?: ContrastRequirement & ObjectDefinition['options'];
}

declare module 'sanity' {
  interface IntrinsicDefinitions {
    colorPair: ColorPairDefinition;
  }
}

const isHexColor = (value: string | undefined) =>
  !value || parseHex(value) ? true : 'Enter a hex color, for example #1d4ed8.';

export const colorPair = defineType({
  name: COLOR_PAIR_TYPE,
  title: 'Text and background color',
  type: 'object',
  fields: [
    defineField({ name: 'text', title: 'Text', type: 'string', validation: (rule) => rule.custom(isHexColor) }),
    defineField({ name: 'background', title: 'Background', type: 'string', validation: (rule) => rule.custom(isHexColor) }),
  ],
  validation: (rule) =>
    rule.custom((value: ColorPairValue | undefined, context) => {
      const text = parseHex(value?.text ?? '');
      const background = parseHex(value?.background ?? '');
      const requirement: ContrastRequirement = context.type?.options ?? {};
      return text && background ? describeContrast(text, background, requirement) : true;
    }),
  components: { input: ColorPairInput },
  preview: {
    select: { text: 'text', background: 'background' },
    prepare: ({ text, background }) => ({
      title: text && background ? `${text} on ${background}` : 'No colors yet',
      media: text && background ? ColorPairSwatch({ text, background }) : undefined,
    }),
  },
});
