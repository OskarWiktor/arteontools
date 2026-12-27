import { Card, Flex, Stack, Text, TextInput } from '@sanity/ui';
import { type ChangeEvent, useId, useState } from 'react';
import { parseHex, toHex } from './contrast';

interface ColorFieldProps {
  label: string;
  value: string | undefined;
  readOnly: boolean | undefined;
  onChange: (color: string | undefined) => void;
  onFocus: () => void;
}

export function ColorField({ label, value, readOnly, onChange, onFocus }: ColorFieldProps) {
  const id = useId();
  const color = parseHex(value ?? '');
  // Keeps an unfinished code such as "#1d4" while it is being typed.
  const [draft, setDraft] = useState<string>();

  const handleTyping = (event: ChangeEvent<HTMLInputElement>) => {
    const typed = event.currentTarget.value;
    setDraft(typed);
    if (!typed.trim()) onChange(undefined);
    const typedColor = parseHex(typed);
    if (typedColor) onChange(toHex(typedColor));
  };

  const isUnfinished = draft !== undefined && draft.trim() !== '' && !parseHex(draft);

  return (
    <Stack gap={3} flex={1}>
      <Text as="label" htmlFor={id} size={1} weight="medium">
        {label}
      </Text>
      <Flex gap={2} align="center">
        <Card border radius={2} overflow="hidden" style={{ flex: 'none', height: 33, width: 40 }}>
          <input
            type="color"
            aria-label={`${label}: pick a color`}
            value={color ? toHex(color) : '#ffffff'}
            disabled={readOnly}
            onFocus={onFocus}
            onChange={(event) => {
              setDraft(undefined);
              onChange(event.currentTarget.value);
            }}
            style={{ border: 0, cursor: readOnly ? 'default' : 'pointer', height: 49, margin: -8, padding: 0, width: 56 }}
          />
        </Card>
        <TextInput
          id={id}
          value={draft ?? value ?? ''}
          placeholder="#1d4ed8"
          spellCheck={false}
          autoComplete="off"
          readOnly={readOnly}
          customValidity={isUnfinished ? 'Enter a hex color, for example #1d4ed8.' : undefined}
          onFocus={onFocus}
          onBlur={() => setDraft(undefined)}
          onChange={handleTyping}
        />
      </Flex>
    </Stack>
  );
}
