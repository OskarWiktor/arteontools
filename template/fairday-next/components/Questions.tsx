import { event } from '@/event.config';

export function Questions() {
  return (
    <section className="section questions" id="questions">
      <div className="wrap asks">
        <h2>Before you book</h2>
        <div>
          {event.questions.map(({ question, answer }) => (
            <details key={question}>
              <summary>{question}</summary>
              <p>{answer}</p>
            </details>
          ))}
        </div>
      </div>
    </section>
  );
}
