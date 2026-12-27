import { endOf, startOf } from './eventDates.ts';
import type { EventConfig } from './types';

function toUtcStamp(value: string): string {
  return new Date(value).toISOString().replace(/[-:]|\.\d{3}/g, '');
}

function escapeText(value: string): string {
  return value.replace(/([\\;,])/g, '\\$1').replace(/\r?\n/g, '\\n');
}

/** Lines of a calendar file may hold 75 bytes, longer ones continue after a space. */
function foldLine(line: string): string {
  const encoder = new TextEncoder();
  const lines = [''];
  let size = 0;
  for (const character of line) {
    const bytes = encoder.encode(character).length;
    if (size + bytes > 75) {
      lines.push(' ');
      size = 1;
    }
    lines[lines.length - 1] += character;
    size += bytes;
  }
  return lines.join('\r\n');
}

export function createCalendarFile(event: EventConfig): string {
  const start = toUtcStamp(startOf(event));
  const { name, street, city } = event.venue;
  return [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Fairday template//EN',
    'BEGIN:VEVENT',
    `UID:${start}-${encodeURIComponent(event.name.toLowerCase())}`,
    `DTSTAMP:${start}`,
    `DTSTART:${start}`,
    `DTEND:${toUtcStamp(endOf(event))}`,
    `SUMMARY:${escapeText(event.name)}`,
    `DESCRIPTION:${escapeText(event.description)}`,
    `LOCATION:${escapeText(`${name}, ${street}, ${city}`)}`,
    'END:VEVENT',
    'END:VCALENDAR',
    '',
  ]
    .map(foldLine)
    .join('\r\n');
}
