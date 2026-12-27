import { ImageResponse } from 'next/og';
import { event } from '@/event.config';
import { longDate } from '@/lib/eventDates';
import { countRows, placeSessions } from '@/lib/schedule';

export const dynamic = 'force-static';
export const alt = event.title;
export const size = { width: 1200, height: 630 };
export const contentType = 'image/png';

const BAR_WIDTH = 1056;

export default function OpengraphImage() {
  const row = BAR_WIDTH / countRows(event);
  return new ImageResponse(
    (
      <div style={{ display: 'flex', flexDirection: 'column', width: '100%', height: '100%', background: '#f3f7f6', color: '#10262c' }}>
        <div style={{ display: 'flex', flexDirection: 'column', flex: 1, padding: '64px 72px 0' }}>
          <div style={{ fontSize: 34 }}>{event.name}</div>
          <div style={{ marginTop: 24, fontSize: 96, lineHeight: 1, letterSpacing: -4 }}>{event.headline}</div>
          <div style={{ marginTop: 32, fontSize: 34 }}>{`${longDate(event.date)}, ${event.venue.city}`}</div>
        </div>
        <div style={{ display: 'flex', position: 'relative', height: 190, background: '#0b5563' }}>
          {placeSessions(event).map((session) => (
            <div
              key={session.title}
              style={{
                position: 'absolute',
                left: 72 + session.row * row,
                top: session.room === 'b' ? 97 : 40,
                width: session.rows * row - 4,
                height: session.room ? 53 : 110,
                borderRadius: 3,
                border: session.room ? 'none' : '3px solid #cfe7e4',
                background: session.room === 'a' ? '#cfe7e4' : session.room === 'b' ? '#ffe6a3' : '#0b5563',
              }}
            />
          ))}
        </div>
      </div>
    ),
    size,
  );
}
