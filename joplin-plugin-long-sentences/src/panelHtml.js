const ENTITIES = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' };

function escapeHtml(text) {
  return text.replace(/[&<>"]/g, (character) => ENTITIES[character]);
}

function plural(count, noun) {
  return `${count} ${noun}${count === 1 ? '' : 's'}`;
}

const FOOTER =
  '<footer><a href="https://arteontools.com/text/text-analysis/flesch-reading-ease-score">Reading ease score</a> by ArteonTools</footer>';

function sentenceItem({ start, end, words, text }) {
  return `<li><button type="button" data-start="${start}" data-end="${end}">
    <span class="count">${plural(words, 'word')}</span>
    <span class="text">${escapeHtml(text)}</span>
  </button></li>`;
}

/** The content of the panel for a note, or for no note when the result is null. */
export function panelHtml(result, limit) {
  let body;
  if (!result) body = '<p>Open a note to check its sentences.</p>';
  else if (result.count === 0) body = '<p>This note has no sentences yet.</p>';
  else {
    const summary = `<p>${plural(result.count, 'sentence')}, ${plural(result.average, 'word')} on average.</p>`;
    const list = result.long.length
      ? `<p>${plural(result.long.length, 'sentence')} with more than ${limit} words:</p>
         <ul>${result.long.map(sentenceItem).join('')}</ul>`
      : `<p>No sentence has more than ${limit} words.</p>`;
    body = summary + list;
  }
  return `<main><h1>Long sentences</h1>${body}${FOOTER}</main>`;
}
