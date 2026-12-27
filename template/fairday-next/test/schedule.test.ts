import assert from 'node:assert/strict';
import { test } from 'node:test';
import { event } from '../event.config.ts';
import { createCalendarFile } from '../lib/calendarFile.ts';
import { longDate } from '../lib/eventDates.ts';
import { countRows, listHours, placeSessions } from '../lib/schedule.ts';

const day = { starts: '09:00', ends: '12:00' };

test('the sample program fits the day', () => {
  const placed = placeSessions(event);
  assert.equal(placed.length, 13);
  assert.deepEqual([placed[0].row, placed[0].rows, placed[0].until], [0, 6, '09:30']);
  assert.equal(placed.at(-1)?.until, '17:00');
  assert.equal(countRows(event), 96);
  assert.equal(listHours(event).length, 8);
});

test('sessions are sorted by time', () => {
  const placed = placeSessions({
    ...day,
    sessions: [
      { at: '10:00', minutes: 30, title: 'Second' },
      { at: '09:00', minutes: 30, title: 'First' },
    ],
  });
  assert.deepEqual(placed.map((session) => session.title), ['First', 'Second']);
});

test('two rooms can run at the same time, one room cannot', () => {
  const talk = { at: '09:00', minutes: 30, title: 'Talk', room: 'a' as const };
  const workshop = { at: '09:15', minutes: 30, title: 'Workshop', room: 'b' as const };
  assert.equal(placeSessions({ ...day, sessions: [talk, workshop] }).length, 2);
  assert.throws(() => placeSessions({ ...day, sessions: [talk, { ...workshop, room: 'a' }] }), /same room at the same time/);
  assert.throws(() => placeSessions({ ...day, sessions: [talk, { ...workshop, room: undefined }] }), /same room/);
});

test('a long session clashes with a later one even when a short one lies between', () => {
  const sessions = [
    { at: '09:00', minutes: 120, title: 'Long', room: 'a' as const },
    { at: '09:00', minutes: 30, title: 'Short', room: 'b' as const },
    { at: '10:00', minutes: 30, title: 'Late', room: 'a' as const },
  ];
  assert.throws(() => placeSessions({ ...day, sessions }), /"Long" and "Late"/);
});

test('wrong times stop the build with a clear message', () => {
  const at = (time: string, minutes = 30) => () => placeSessions({ ...day, sessions: [{ at: time, minutes, title: 'Talk' }] });
  assert.throws(at('9:00'), /HH:MM/);
  assert.throws(at('25:00'), /HH:MM/);
  assert.throws(at('09:02'), /steps of 5 minutes/);
  assert.throws(at('09:00', 0), /steps of 5 minutes/);
  assert.throws(at('11:45'), /outside the day/);
  assert.throws(at('08:30'), /outside the day/);
  assert.throws(() => placeSessions({ starts: '17:00', ends: '09:00', sessions: [] }), /end after it starts/);
});

test('hours start at the first full hour', () => {
  assert.deepEqual(listHours({ starts: '09:30', ends: '11:15' }), [
    { label: '10:00', row: 6, rows: 12 },
    { label: '11:00', row: 18, rows: 3 },
  ]);
});

test('the calendar file uses UTC, escapes commas and folds long lines', () => {
  const file = createCalendarFile(event);
  assert.match(file, /DTSTART:20270918T070000Z\r\n/);
  assert.match(file, /DTEND:20270918T150000Z\r\n/);
  assert.match(file, /LOCATION:Old Rope Works\\, 12 Quay Street\\, Rotterdam\r\n/);
  for (const line of file.split('\r\n')) assert.ok(Buffer.byteLength(line) <= 75, line);
});

test('the date is written out in full', () => {
  assert.equal(longDate('2027-09-18'), 'Saturday 18 September 2027');
});
