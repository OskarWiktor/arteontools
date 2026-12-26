import React, { useEffect, useState } from 'react';
import { useChannel, useParameter } from 'storybook/manager-api';
import { PARAMETER, REQUEST_EVENT, RESULTS_EVENT } from './constants';
import { formatRatio } from './contrast';
import type { ColorContrastParameters, PairResult } from './types';

const EXAMPLE = `export const parameters = {
  colorContrast: {
    pairs: [{ text: '--text', on: ['--background', '--card'] }],
  },
};`;

const PANEL: React.CSSProperties = { margin: 0, padding: 16, fontSize: 13, lineHeight: 1.5, overflowX: 'auto' };
const CELL: React.CSSProperties = { padding: '8px 16px 8px 0', textAlign: 'left', verticalAlign: 'middle' };
const NUMBER_CELL: React.CSSProperties = { ...CELL, fontVariantNumeric: 'tabular-nums', whiteSpace: 'nowrap' };
const CODE: React.CSSProperties = { fontFamily: 'ui-monospace, Consolas, monospace' };

function Sample({ textColor, backgroundColor }: PairResult) {
  return (
    <span
      aria-hidden="true"
      style={{
        display: 'inline-block',
        padding: '4px 10px',
        borderRadius: 4,
        boxShadow: '0 0 0 1px rgb(128 128 128 / 40%)',
        color: textColor,
        background: backgroundColor,
        fontSize: 16,
      }}
    >
      Aa
    </span>
  );
}

function verdict({ ratio, limit }: PairResult) {
  if (ratio === undefined) return 'Not measured';
  return ratio >= limit ? 'Passes' : 'Too low';
}

function ResultRow({ result }: { result: PairResult }) {
  const passes = result.ratio !== undefined && result.ratio >= result.limit;
  return (
    <tr style={{ borderTop: '1px solid rgb(128 128 128 / 30%)' }}>
      <td style={CELL}>{!result.problem && <Sample {...result} />}</td>
      <td style={{ ...CELL, ...CODE }}>{result.text}</td>
      <td style={{ ...CELL, ...CODE }}>{result.background}</td>
      {result.ratio === undefined ? (
        <td style={CELL} colSpan={2}>
          {result.problem}
        </td>
      ) : (
        <>
          <td style={NUMBER_CELL}>{formatRatio(result.ratio)} : 1</td>
          <td style={NUMBER_CELL}>{result.limit} : 1</td>
        </>
      )}
      <td style={{ ...CELL, fontWeight: passes ? 400 : 700 }}>{verdict(result)}</td>
    </tr>
  );
}

function SetupHint() {
  return (
    <div style={PANEL}>
      <p style={{ margin: '0 0 12px' }}>
        List the color pairs of your design system in <code style={CODE}>.storybook/preview</code> to see their
        contrast here.
      </p>
      <pre style={CODE}>{EXAMPLE}</pre>
    </div>
  );
}

export function ContrastPanel() {
  const options = useParameter<ColorContrastParameters | null>(PARAMETER, null);
  const [results, setResults] = useState<PairResult[]>([]);
  const emit = useChannel({ [RESULTS_EVENT]: setResults });

  // The story may have been drawn before anyone opened the panel.
  useEffect(() => emit(REQUEST_EVENT), [emit]);

  if (!options?.pairs?.length) return <SetupHint />;
  if (results.length === 0) return <p style={PANEL}>Measuring the colors of this story.</p>;

  const failures = results.filter((result) => !(result.ratio !== undefined && result.ratio >= result.limit)).length;

  return (
    <div style={PANEL}>
      <p role="status" style={{ margin: '0 0 12px' }}>
        {failures === 0
          ? `Color contrast is fine (pairs checked: ${results.length}).`
          : `Pairs to look at: ${failures} of ${results.length}.`}
      </p>
      <table style={{ borderCollapse: 'collapse', fontSize: 'inherit' }}>
        <thead>
          <tr>
            {['Sample', 'Text', 'Background', 'Contrast', 'Needed', 'Result'].map((label) => (
              <th key={label} scope="col" style={CELL}>
                {label}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {results.map((result, index) => (
            <ResultRow key={index} result={result} />
          ))}
        </tbody>
      </table>
    </div>
  );
}
