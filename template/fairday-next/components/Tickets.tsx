import { event } from '@/event.config';

export function Tickets() {
  const price = new Intl.NumberFormat('en', { style: 'currency', currency: event.currency, trailingZeroDisplay: 'stripIfInteger' });
  return (
    <section className="section tickets" id="tickets">
      <div className="wrap">
        <h2>Tickets</h2>
        <p className="lead">{event.ticketsNote}</p>
        <table className="prices">
          <tbody>
            {event.tickets.map((ticket) => (
              <tr key={ticket.name}>
                <th scope="row">{ticket.name}</th>
                <td className="cost">{price.format(ticket.price)}</td>
                <td>{ticket.about}</td>
                <td>
                  <a className="button plain" href={ticket.url}>
                    {ticket.action}
                  </a>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </section>
  );
}
