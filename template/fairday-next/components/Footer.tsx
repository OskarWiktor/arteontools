import { event } from '@/event.config';

export function Footer() {
  return (
    <footer className="foot">
      <div className="wrap">
        <p>
          {event.name} {event.date.slice(0, 4)}. Write to <a href={`mailto:${event.email}`}>{event.email}</a>
        </p>
        <p>
          Template by <a href="https://arteontools.com/">ArteonTools</a>
        </p>
      </div>
    </footer>
  );
}
