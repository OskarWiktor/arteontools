import Image from 'next/image';
import { event } from '@/event.config';
import map from '@/images/map.svg';

export function Venue() {
  const { venue } = event;
  return (
    <section className="section place" id="venue">
      <div className="wrap">
        <div>
          <h2>{venue.heading}</h2>
          <address>
            {venue.name}
            <br />
            {venue.street}, {venue.city}
          </address>
          <ul>
            {venue.notes.map((note) => (
              <li key={note}>{note}</li>
            ))}
          </ul>
        </div>
        <Image src={map} width={720} height={480} alt={venue.mapAlt} />
      </div>
    </section>
  );
}
