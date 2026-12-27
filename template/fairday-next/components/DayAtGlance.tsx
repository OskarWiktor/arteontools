import type { CSSProperties } from 'react';
import { event } from '@/event.config';
import { countRows, listHours, placeSessions } from '@/lib/schedule';

/** Decoration: every block is as wide as its session is long. The schedule below holds the same facts as text. */
export function DayAtGlance() {
  return (
    <div className="glance" aria-hidden="true" style={{ '--rows': countRows(event) } as CSSProperties}>
      <div className="wrap">
        <div className="bars">
          {placeSessions(event).map((session) => (
            <span
              key={`${session.at}${session.room ?? ''}`}
              className={session.room ?? 'both'}
              style={{ gridColumn: `${session.row + 1} / span ${session.rows}` }}
            />
          ))}
        </div>
        <div className="hours">
          {listHours(event).map((hour) => (
            <span key={hour.label} style={{ gridColumn: `${hour.row + 1} / span ${hour.rows}` }}>
              {hour.label.slice(0, 2)}
            </span>
          ))}
        </div>
      </div>
    </div>
  );
}
