'use client';

export function PrintButton() {
  return (
    <button className="button plain" type="button" onClick={() => window.print()}>
      Print the schedule
    </button>
  );
}
