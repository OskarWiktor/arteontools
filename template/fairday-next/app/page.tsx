import { EventData } from '@/components/EventData';
import { Footer } from '@/components/Footer';
import { Header } from '@/components/Header';
import { Opening } from '@/components/Opening';
import { Questions } from '@/components/Questions';
import { Schedule } from '@/components/Schedule';
import { Speakers } from '@/components/Speakers';
import { Tickets } from '@/components/Tickets';
import { Venue } from '@/components/Venue';

export default function EventPage() {
  return (
    <>
      <a className="skip" href="#main">
        Skip to the content
      </a>
      <Header />
      <main id="main">
        <Opening />
        <Schedule />
        <Speakers />
        <Tickets />
        <Venue />
        <Questions />
      </main>
      <Footer />
      <EventData />
    </>
  );
}
