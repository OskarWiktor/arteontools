import type { CustomValidator, ValidationContext } from 'sanity';
import { type ContrastRequirement, contrastRatio, formatRatio, getLimit, parseHex, type Rgb } from './contrast';

function readColor(value: unknown): Rgb | undefined {
  const hex = typeof value === 'object' && value !== null && 'hex' in value ? value.hex : value;
  return typeof hex === 'string' ? parseHex(hex) : undefined;
}

export function describeContrast(text: Rgb, background: Rgb, requirement: ContrastRequirement): true | string {
  const ratio = contrastRatio(text, background);
  const limit = getLimit(requirement);
  if (ratio >= limit) return true;
  return `This text is hard to read: its contrast is ${formatRatio(ratio)}, and level ${requirement.level ?? 'AA'} asks for ${limit}:1.`;
}

/**
 * Validates a text color against a background color in a neighboring field.
 * Both fields can hold a hex string or a value from `@sanity/color-input`.
 *
 * ```ts
 * defineField({ name: 'text', type: 'color', validation: (rule) => rule.custom(readableOn('background')) })
 * ```
 */
export function readableOn(backgroundField: string, requirement: ContrastRequirement = {}): CustomValidator<unknown> {
  return (value: unknown, { parent }: ValidationContext) => {
    const text = readColor(value);
    const background = readColor((parent as Record<string, unknown> | undefined)?.[backgroundField]);
    return text && background ? describeContrast(text, background, requirement) : true;
  };
}
