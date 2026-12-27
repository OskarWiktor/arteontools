import type { EventConfig } from './types';

type When = Pick<EventConfig, 'date' | 'starts' | 'ends' | 'utcOffset'>;

export function startOf({ date, starts, utcOffset }: When): string {
  return `${date}T${starts}:00${utcOffset}`;
}

export function endOf({ date, ends, utcOffset }: When): string {
  return `${date}T${ends}:00${utcOffset}`;
}

/** "Saturday 18 September 2027" */
export function longDate(date: string): string {
  const parts = new Intl.DateTimeFormat('en-GB', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
    year: 'numeric',
    timeZone: 'UTC',
  }).formatToParts(new Date(`${date}T00:00:00Z`));
  const pick = (type: string) => parts.find((part) => part.type === type)?.value;
  return `${pick('weekday')} ${pick('day')} ${pick('month')} ${pick('year')}`;
}
