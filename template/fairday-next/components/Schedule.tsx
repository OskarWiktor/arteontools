import type { CSSProperties } from 'react';
import { event } from '@/event.config';
import { startOf } from '@/lib/eventDates';
import { countRows, listHours, placeSessions, type PlacedSession } from '@/lib/schedule';
import { PrintButton } from './PrintButton';
import { SessionSlot } from './SessionSlot';

function place(row: number, rows: number): CSSProperties {
  return { '--from': row, '--long': rows } as CSSProperties;
}

function slotClass({ room, pause }: PlacedSession): string {
  return `in-${room ?? 'both'}${pause ? ' pause' : ''}`;
}

export function Schedule() {
  const start = startOf(event);
  return (
    <section className="section" id="schedule">
      <div className="wrap">
        <div className="plan-head">
          <div>
            <h2>The day, hour by hour</h2>
            <p className="lead">
              Sessions in the {event.rooms.a.toLowerCase()} and the {event.rooms.b.toLowerCase()} run side by side. Longer blocks
              are longer sessions.
            </p>
          </div>
          <PrintButton />
        </div>
        <ol className="plan" style={{ '--rows': countRows(event) } as CSSProperties}>
          <li className="track track-a" aria-hidden="true">
            {event.rooms.a}
          </li>
          <li className="track track-b" aria-hidden="true">
            {event.rooms.b}
          </li>
          {listHours(event).map((hour) => (
            <li key={hour.label} className="hour" style={place(hour.row, hour.rows)} aria-hidden="true">
              {hour.label}
            </li>
          ))}
          {placeSessions(event).map((session) => (
            <li key={`${session.at}${session.room ?? ''}`} className={slotClass(session)} style={place(session.row, session.rows)}>
              <SessionSlot start={start} from={session.from} minutes={session.minutes}>
                {session.room && <span className="hall">{event.rooms[session.room]}</span>}{' '}
                <time dateTime={session.at}>
                  {session.at} to {session.until}
                </time>
                <h3>{session.title}</h3>
                {session.who && <p className="who">{session.who}</p>}
              </SessionSlot>
            </li>
          ))}
        </ol>
      </div>
    </section>
  );
}
