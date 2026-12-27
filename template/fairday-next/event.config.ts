import type { EventConfig } from './lib/types';

// Everything on the page comes from this file: the schedule, the calendar file,
// the social image and the event data for search engines.
export const event: EventConfig = {
  name: 'Fairday',
  headline: 'Shut the shop for a day',
  title: 'Fairday: one day for people who run small shops',
  description: 'Talks, workshops and a long lunch for owners of small shops. Saturday 18 September 2027 in Rotterdam.',
  intro:
    'Fairday is one Saturday of talks, workshops and a long lunch for people who run small shops and rarely get to meet each other.',

  date: '2027-09-18',
  starts: '09:00',
  ends: '17:00',
  // Offset of the venue from UTC on that day.
  utcOffset: '+02:00',

  email: 'hello@example.com',
  venue: {
    name: 'Old Rope Works',
    street: '12 Quay Street',
    city: 'Rotterdam',
    country: 'NL',
    heading: 'An old rope factory by the water',
    notes: [
      'Eight minutes on foot from the tram stop',
      'Covered racks for 60 bicycles',
      'No car park, so please come by train',
    ],
    mapAlt: 'Map: the Old Rope Works stands on the quay, two streets south of the tram stop.',
  },

  // Rooms are the two columns of the schedule. Leave out `room` for sessions everybody attends.
  rooms: { a: 'Main hall', b: 'Studio' },
  sessions: [
    { at: '09:00', minutes: 30, title: 'Doors open, coffee and name badges', pause: true },
    {
      at: '09:30',
      minutes: 45,
      title: 'The shop that opens three days a week',
      who: 'Marit Solberg on closing more often and earning the same',
    },
    { at: '10:20', minutes: 40, room: 'a', title: 'Price it once, explain it once', who: 'Tomasz Wrona, ceramic studio owner' },
    {
      at: '10:20',
      minutes: 60,
      room: 'b',
      title: 'Photograph ten products in one hour',
      who: 'Workshop with Inês Duarte. Bring a phone.',
    },
    { at: '11:05', minutes: 45, room: 'a', title: 'What our returns taught us', who: 'Priya Raman, children’s clothing' },
    { at: '11:25', minutes: 25, room: 'b', title: 'A shop window that works at night', who: 'Leon Abt, sign painter' },
    { at: '11:50', minutes: 60, title: 'Lunch in the courtyard', who: 'Included in every ticket', pause: true },
    { at: '12:50', minutes: 45, room: 'a', title: 'Opening a second shop, then closing it', who: 'Clara Nwosu, bookseller' },
    {
      at: '12:50',
      minutes: 75,
      room: 'b',
      title: 'Write a product page people finish',
      who: 'Workshop with Clara Nwosu’s editor, Joel Park',
    },
    { at: '13:40', minutes: 40, room: 'a', title: 'Selling on market day without a card reader', who: 'Marit Solberg and Leon Abt' },
    { at: '14:20', minutes: 30, title: 'Coffee and the swap table', pause: true },
    { at: '14:50', minutes: 60, title: 'Ask a shop owner anything', who: 'All speakers, questions from the room' },
    { at: '15:50', minutes: 70, title: 'Drinks until the lights go out', pause: true },
  ],

  speakersHeading: 'Six people who have stood behind the counter',
  speakers: [
    {
      name: 'Marit Solberg',
      photo: 'marit',
      role: 'Runs a hardware shop in a town of 900',
      about: 'Cut opening days from six to three and wrote down what happened every week.',
    },
    {
      name: 'Tomasz Wrona',
      photo: 'tomasz',
      role: 'Makes and sells tableware',
      about: 'Rewrote his price list 14 times before he found one that needs no explaining.',
    },
    {
      name: 'Inês Duarte',
      photo: 'ines',
      role: 'Product photographer',
      about: 'Shoots for shops that have one window, one table and no studio.',
    },
    {
      name: 'Priya Raman',
      photo: 'priya',
      role: 'Founder of a children’s clothing label',
      about: 'Reads every return slip herself and changes one pattern each season because of it.',
    },
    { name: 'Leon Abt', photo: 'leon', role: 'Sign painter', about: 'Has lettered more than 200 shop fronts by hand.' },
    {
      name: 'Clara Nwosu',
      photo: 'clara',
      role: 'Bookseller',
      about: 'Opened a second shop, closed it after a year and will tell you the numbers.',
    },
  ],

  currency: 'EUR',
  ticketsNote: 'Prices include tax. There are 180 seats.',
  // Put the address of your ticket shop in `url`.
  tickets: [
    { name: 'One seat', price: 60, about: 'The full day, lunch and coffee.', action: 'Buy one seat', url: '#tickets' },
    {
      name: 'Shop pair',
      price: 100,
      about: 'Two people from the same shop. You can split up between the hall and the studio.',
      action: 'Buy a shop pair',
      url: '#tickets',
    },
    {
      name: 'First-year shop',
      price: 25,
      about: 'For shops that opened less than 12 months ago. We ask for your opening date.',
      action: 'Buy a first-year seat',
      url: '#tickets',
    },
  ],

  questions: [
    {
      question: 'Can I move between the hall and the studio?',
      answer:
        'Yes. Talks in the hall need no booking. Workshops in the studio have 24 places and fill up in the order people arrive.',
    },
    {
      question: 'Is the building accessible?',
      answer:
        'Both rooms are on the ground floor, the doors are 95 cm wide and there is an accessible toilet next to the studio. The hall has a hearing loop.',
    },
    {
      question: 'What if I can’t come after all?',
      answer: 'Send your ticket to someone else at any time, or ask for a refund until two weeks before the day.',
    },
    {
      question: 'Will the talks be recorded?',
      answer: 'The hall talks will be. Everyone with a ticket gets the link within a week.',
    },
  ],
};
