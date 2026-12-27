import { event } from '@/event.config';
import { longDate } from '@/lib/eventDates';
import { DayAtGlance } from './DayAtGlance';

export function Opening() {
  return (
    <section className="opening">
      <div className="wrap">
        <h1>{event.headline}</h1>
        <div className="facts">
          <div>
            <p>{event.intro}</p>
            <div className="actions">
              <a className="button" href="#tickets">
                Get a ticket
              </a>
              <a className="button plain" href={`${process.env.BASE_PATH ?? ''}/event.ics`} download="event.ics">
                Add to calendar
              </a>
            </div>
          </div>
          <dl>
            <dt>When</dt>
            <dd>
              {longDate(event.date)}, {event.starts} to {event.ends}
            </dd>
          </dl>
          <dl>
            <dt>Where</dt>
            <dd>
              {event.venue.name}, {event.venue.city}
            </dd>
          </dl>
        </div>
      </div>
      <DayAtGlance />
    </section>
  );
}
