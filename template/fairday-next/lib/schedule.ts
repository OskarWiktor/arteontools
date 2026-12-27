import type { EventConfig, Session } from './types';

/** One row of the schedule grid is five minutes. */
export const MINUTES_PER_ROW = 5;

export function toMinutes(clock: string): number {
  const match = /^([01]\d|2[0-3]):([0-5]\d)$/.exec(clock);
  if (!match) throw new Error(`"${clock}" is not a time. Write it as HH:MM, for example 09:30.`);
  return Number(match[1]) * 60 + Number(match[2]);
}

export function toClock(minutes: number): string {
  const hours = Math.floor(minutes / 60) % 24;
  return `${String(hours).padStart(2, '0')}:${String(minutes % 60).padStart(2, '0')}`;
}

export interface PlacedSession extends Session {
  /** Minutes from the start of the day. */
  from: number;
  /** End on a 24-hour clock. */
  until: string;
  /** First grid row, counted from zero. */
  row: number;
  /** Length in grid rows. */
  rows: number;
}

type Day = Pick<EventConfig, 'starts' | 'ends' | 'sessions'>;

/** Turns the times from the config into grid rows and stops the build when two sessions collide. */
export function placeSessions({ starts, ends, sessions }: Day): PlacedSession[] {
  const dayStart = toMinutes(starts);
  const dayEnd = toMinutes(ends);
  if (dayEnd <= dayStart) throw new Error('The day has to end after it starts.');

  const placed = sessions.map((session) => {
    const start = toMinutes(session.at);
    const end = start + session.minutes;
    if (session.minutes <= 0 || start % MINUTES_PER_ROW || session.minutes % MINUTES_PER_ROW) {
      throw new Error(`"${session.title}" has to start and last in steps of ${MINUTES_PER_ROW} minutes.`);
    }
    if (start < dayStart || end > dayEnd) {
      throw new Error(`"${session.title}" is outside the day, which runs from ${starts} to ${ends}.`);
    }
    const from = start - dayStart;
    return { ...session, from, until: toClock(end), row: from / MINUTES_PER_ROW, rows: session.minutes / MINUTES_PER_ROW };
  });

  placed.sort((one, two) => one.from - two.from || (one.room ?? '').localeCompare(two.room ?? ''));

  placed.forEach((one, index) => {
    const clash = placed
      .slice(index + 1)
      .find((two) => two.from < one.from + one.minutes && (!one.room || !two.room || one.room === two.room));
    if (clash) throw new Error(`"${one.title}" and "${clash.title}" are in the same room at the same time.`);
  });

  return placed;
}

export function countRows({ starts, ends }: Pick<EventConfig, 'starts' | 'ends'>): number {
  return Math.ceil((toMinutes(ends) - toMinutes(starts)) / MINUTES_PER_ROW);
}

/** Full hours inside the day, with the grid row where each one starts. */
export function listHours({ starts, ends }: Pick<EventConfig, 'starts' | 'ends'>): { label: string; row: number; rows: number }[] {
  const dayStart = toMinutes(starts);
  const dayEnd = toMinutes(ends);
  const hours = [];
  for (let minute = Math.ceil(dayStart / 60) * 60; minute < dayEnd; minute += 60) {
    hours.push({
      label: toClock(minute),
      row: (minute - dayStart) / MINUTES_PER_ROW,
      rows: Math.min(60, dayEnd - minute) / MINUTES_PER_ROW,
    });
  }
  return hours;
}
