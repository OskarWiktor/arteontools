interface ColorPairSwatchProps {
  text: string;
  background: string;
}

export function ColorPairSwatch({ text, background }: ColorPairSwatchProps) {
  return (
    <span
      aria-hidden
      style={{ alignItems: 'center', background, color: text, display: 'flex', fontWeight: 600, inset: 0, justifyContent: 'center', position: 'absolute' }}
    >
      Aa
    </span>
  );
}
