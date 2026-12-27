import { event } from '@/event.config';
import { createCalendarFile } from '@/lib/calendarFile';

export const dynamic = 'force-static';

export function GET() {
  return new Response(createCalendarFile(event), {
    headers: {
      'Content-Type': 'text/calendar; charset=utf-8',
      'Content-Disposition': 'attachment; filename="event.ics"',
    },
  });
}
