import assert from 'node:assert/strict';
import { test } from 'node:test';
import { panelHtml } from '../src/panelHtml.js';
import { findLongSentences, hideMarkup, readSentences } from '../src/sentences.js';

/** The sentences of a note as text with their number of words. */
function read(markdown, locale) {
  return readSentences(markdown, locale).map(({ start, end, words }) => [markdown.slice(start, end), words]);
}

test('counts the words of each sentence', () => {
  assert.deepEqual(read('One two three. Four five! Six?'), [
    ['One two three.', 3],
    ['Four five!', 2],
    ['Six?', 1],
  ]);
});

test('joins the lines of a paragraph and separates paragraphs without a full stop', () => {
  assert.deepEqual(read('First line\nsecond line.\n\nNo full stop here\n\nAnother one'), [
    ['First line\nsecond line.', 4],
    ['No full stop here', 4],
    ['Another one', 2],
  ]);
});

test('treats list items, tasks and quotes as separate texts', () => {
  assert.deepEqual(read('Shopping:\n- milk and bread\n- [ ] call the bank\n1. first step\n> a quote'), [
    ['Shopping:', 1],
    ['milk and bread', 3],
    ['call the bank', 3],
    ['first step', 2],
    ['a quote', 2],
  ]);
});

test('leaves out headings, code, tables, pictures and addresses', () => {
  const note = [
    '---',
    'title: Not a sentence',
    '---',
    '# A heading',
    'Text under it.',
    '```js',
    'const code = 1;',
    '```',
    '| a | b |',
    '| --- | --- |',
    '![a picture](:/123)',
    '<!-- a comment -->',
    'See https://example.com/a.b?c=d for more.',
    '[1]: https://example.com',
  ].join('\n');
  assert.deepEqual(read(note), [
    ['Text under it.', 3],
    ['See https://example.com/a.b?c=d for more.', 3],
  ]);
});

test('keeps the text between two dividers at the start of a note', () => {
  assert.deepEqual(read('---\nJust some text.\n\n---\nMore.'), [
    ['Just some text.', 3],
    ['More.', 1],
  ]);
});

test('counts the text of links and emphasized words, and code spans as text', () => {
  assert.equal(read('Read **the [user guide](https://example.com/a) first**.')[0][1], 5);
  assert.equal(read('Set `max_size` and snake_case.')[0][1], 4);
});

test('keeps every position in the note', () => {
  const note = '---\na: b\n---\n**Bold** [link](x) ~~old~~ `code` 😀 end.\n~~~\ncode\n~~~\nAfter 😀 it.';
  assert.equal(hideMarkup(note).length, note.length);
  assert.equal(read(note).at(-1)[0], 'After 😀 it.');
});

test('code that is never closed hides the rest of the note', () => {
  assert.deepEqual(read('Before.\n```\nnot a sentence. nor this.'), [['Before.', 1]]);
});

test('works in languages without spaces and with other full stops', () => {
  assert.equal(read('今日は天気がいいです。明日は雨が降ります。', 'ja_JP').length, 2);
  assert.equal(read('यह पहला वाक्य है। यह दूसरा है।', 'hi_IN').length, 2);
  assert.equal(read('Zażółć gęślą jaźń. Drugie zdanie.', 'pl_PL').length, 2);
});

test('accepts an unknown locale, an empty note and a note without words', () => {
  assert.equal(read('One. Two.', 'not a locale').length, 2);
  assert.deepEqual(read(''), []);
  assert.deepEqual(read('... !!! 😀\n\n- \n>'), []);
});

test('lists the sentences above the limit, the longest first', () => {
  const result = findLongSentences('One two three. One two three four five. One two. One two three four.', { limit: 3, locale: 'en_GB' });
  assert.equal(result.count, 4);
  assert.equal(result.average, 4);
  assert.deepEqual(result.long.map(({ words }) => words), [5, 4]);
});

test('shows a sentence without Markdown characters', () => {
  const [sentence] = findLongSentences('Go **to\nthe** [guide](x) now.', { limit: 1, locale: 'en_GB' }).long;
  assert.equal(sentence.text, 'Go to the guide now.');
});

test('reads a very long note quickly', () => {
  const started = Date.now();
  readSentences('A sentence with [a link](https://example.com) and `code` in it. '.repeat(20000));
  readSentences('<'.repeat(50000) + '['.repeat(50000) + '$$'.repeat(20001));
  assert.ok(Date.now() - started < 5000, `${Date.now() - started} ms`);
});

test('shows the text of a note as text, not as HTML', () => {
  const html = panelHtml(findLongSentences('<img src=x onerror=alert(1)> a "b" & c < d.', { limit: 1, locale: 'en' }), 1);
  assert.ok(!html.includes('<img'));
  assert.ok(html.includes('&amp;'));
});
