import { Badge, Button, Card, Flex, Stack, Text } from '@sanity/ui';
import { type ObjectInputProps, set, setIfMissing, unset } from 'sanity';
import { ColorField } from './ColorField';
import { COLOR_PAIR_TYPE, type ColorPairValue } from './colorPair';
import { type ContrastRequirement, contrastRatio, findReadableShade, formatRatio, getLimit, parseHex, toHex } from './contrast';

type ColorName = 'text' | 'background';

export function ColorPairInput({ value, schemaType, readOnly, onChange, onPathFocus }: ObjectInputProps) {
  const { text, background }: ColorPairValue = value ?? {};
  const requirement: ContrastRequirement = schemaType.options ?? {};

  const saveColor = (name: ColorName, color: string | undefined) => {
    const otherColor = name === 'text' ? background : text;
    if (color) onChange([setIfMissing({ _type: COLOR_PAIR_TYPE }), set(color, [name])]);
    else onChange(otherColor ? unset([name]) : unset());
  };

  const colorField = (name: ColorName, label: string) => (
    <ColorField
      label={label}
      value={value?.[name]}
      readOnly={readOnly}
      onChange={(color) => saveColor(name, color)}
      onFocus={() => onPathFocus([name])}
    />
  );

  return (
    <Stack gap={4}>
      <Flex gap={4} wrap="wrap">
        {colorField('text', 'Text')}
        {colorField('background', 'Background')}
      </Flex>
      <ContrastResult
        text={text}
        background={background}
        requirement={requirement}
        onUseShade={readOnly ? undefined : (shade) => saveColor('text', shade)}
      />
    </Stack>
  );
}

interface ContrastResultProps extends Pick<ColorPairValue, ColorName> {
  requirement: ContrastRequirement;
  onUseShade?: (shade: string) => void;
}

function ContrastResult({ text = '', background = '', requirement, onUseShade }: ContrastResultProps) {
  const textColor = parseHex(text);
  const backgroundColor = parseHex(background);
  if (!textColor || !backgroundColor) {
    return (
      <Text muted size={1}>
        Choose both colors to see whether the text is readable.
      </Text>
    );
  }

  const { level = 'AA', largeText } = requirement;
  const limit = getLimit(requirement);
  const ratio = contrastRatio(textColor, backgroundColor);
  const isReadable = ratio >= limit;
  const shade = isReadable ? undefined : findReadableShade(textColor, backgroundColor, limit);

  return (
    <Stack gap={3}>
      <Card border radius={2} padding={4} style={{ background, color: text }}>
        <span style={{ font: `${largeText ? '600 24px' : '400 16px'}/1.4 system-ui, sans-serif` }}>
          The quick brown fox jumps over the lazy dog.
        </span>
      </Card>
      <Flex gap={3} align="center" wrap="wrap" role="status">
        <Badge tone={isReadable ? 'positive' : 'critical'}>{isReadable ? `Passes ${level}` : `Fails ${level}`}</Badge>
        <Text size={1}>
          Contrast {formatRatio(ratio)}, at least {limit}:1 needed
        </Text>
      </Flex>
      {shade && onUseShade && (
        <Flex>
          <Button
            mode="ghost"
            fontSize={1}
            padding={3}
            text={`Use the readable shade ${toHex(shade)}`}
            onClick={() => onUseShade(toHex(shade))}
          />
        </Flex>
      )}
      {!isReadable && !shade && (
        <Text muted size={1}>
          No shade of this text color reaches {limit}:1 here. Choose a lighter or a darker background.
        </Text>
      )}
    </Stack>
  );
}
