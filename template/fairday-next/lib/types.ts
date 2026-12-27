export type Room = 'a' | 'b';

export interface Session {
  /** Start on a 24-hour clock, for example "09:30". Use steps of five minutes. */
  at: string;
  minutes: number;
  title: string;
  who?: string;
  /** Leave out when everybody attends. */
  room?: Room;
  /** Coffee, lunch and other breaks. */
  pause?: boolean;
}

export interface Speaker {
  name: string;
  /** File name in the images folder, see components/Speakers.tsx. */
  photo: string;
  role: string;
  about: string;
}

export interface Ticket {
  name: string;
  price: number;
  about: string;
  action: string;
  url: string;
}

export interface EventConfig {
  name: string;
  headline: string;
  title: string;
  description: string;
  intro: string;
  date: string;
  starts: string;
  ends: string;
  utcOffset: string;
  email: string;
  venue: {
    name: string;
    street: string;
    city: string;
    country: string;
    heading: string;
    notes: string[];
    mapAlt: string;
  };
  rooms: Record<Room, string>;
  sessions: Session[];
  speakersHeading: string;
  speakers: Speaker[];
  currency: string;
  ticketsNote: string;
  tickets: Ticket[];
  questions: { question: string; answer: string }[];
}
