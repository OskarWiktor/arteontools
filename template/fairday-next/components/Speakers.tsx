import Image, { type StaticImageData } from 'next/image';
import { event } from '@/event.config';
import clara from '@/images/clara.svg';
import ines from '@/images/ines.svg';
import leon from '@/images/leon.svg';
import marit from '@/images/marit.svg';
import priya from '@/images/priya.svg';
import tomasz from '@/images/tomasz.svg';

const PHOTOS: Record<string, StaticImageData> = { clara, ines, leon, marit, priya, tomasz };

export function Speakers() {
  return (
    <section className="section people" id="speakers">
      <div className="wrap">
        <h2>{event.speakersHeading}</h2>
        <ul>
          {event.speakers.map((speaker) => (
            <li key={speaker.name}>
              <Image src={PHOTOS[speaker.photo]} width={88} height={88} alt="" />
              <div>
                <h3>{speaker.name}</h3>
                <p className="role">{speaker.role}</p>
                <p>{speaker.about}</p>
              </div>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}
