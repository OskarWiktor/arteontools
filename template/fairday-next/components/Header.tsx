import { event } from '@/event.config';

const LINKS = [
  { href: '#schedule', label: 'Schedule' },
  { href: '#speakers', label: 'Speakers' },
  { href: '#venue', label: 'Venue' },
  { href: '#questions', label: 'Questions' },
];

export function Header() {
  return (
    <header className="top">
      <div className="wrap">
        <a className="brand" href="#main">
          {event.name}
        </a>
        <nav className="nav" aria-label="Main">
          {LINKS.map((link) => (
            <a key={link.href} href={link.href}>
              {link.label}
            </a>
          ))}
        </nav>
        <a className="button" href="#tickets">
          Get a ticket
        </a>
      </div>
    </header>
  );
}
