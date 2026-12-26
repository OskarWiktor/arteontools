/** Replaces every character except line breaks, so that positions in the note stay the same. */
function blank(match) {
  return match.replace(/[^\n]/g, ' ');
}

/** Keeps the captured text of a construct such as [text](address) and blanks the characters around it. */
function keepText(match, before, text) {
  return blank(before) + text + blank(match.slice(before.length + text.length));
}

/** Blanks the parts of a Markdown note that are not sentences. The result has the same length as the note. */
export function hideMarkup(markdown) {
  return markdown
    .replace(/^---\n[\w-]+:[\s\S]*?\n---(?=\n|$)/, blank)
    .replace(/^ {0,3}(`{3,}|~{3,})[^\n]*\n[\s\S]*?(?:^ {0,3}\1[`~]*[ \t]*$|$(?![\s\S]))/gm, blank)
    .replace(/<!--[\s\S]*?-->/g, blank)
    .replace(/\$\$[\s\S]*?\$\$/g, blank)
    .replace(/<\/?[a-z][^<>\n]*>/gi, blank)
    .replace(/!\[[^\]\n]*\]\([^)\n]*\)/g, blank)
    .replace(/(\[)([^\]\n]*)\](?:\([^)\n]*\)|\[[^\]\n]*\])/g, keepText)
    .replace(/^ {0,3}\[[^\]\n]+\]:[^\n]*$/gm, blank)
    .replace(/\bhttps?:\/\/[^\s<>)]+/g, blank)
    .replace(/^[ \t]*\|[^\n]*$/gm, blank)
    .replace(/[*~`]+|(?<![\p{L}\p{N}])_+|_+(?![\p{L}\p{N}])/gu, blank);
}

const HEADING = /^ {0,3}#{1,6}(?:[ \t]|$)/;
const DIVIDER = /^ {0,3}(?:=+|-+)[ \t]*$/;
const MARKER = /^[ \t]*(?:>[ \t]?)*(?:(?:[-+]|\d{1,9}[.)])[ \t]+)?(?:\[[ xX]\][ \t]+)?/;

/** Splits the text into paragraphs, list items and quotes. A sentence never runs from one into the next. */
function* readBlocks(text) {
  let start = null;
  let position = 0;
  for (const line of text.split('\n')) {
    const marker = line.match(MARKER)[0];
    const isBlank = line.trim() === '' || line.length === marker.length;
    const startsBlock = marker.trim() !== '' || HEADING.test(line) || DIVIDER.test(line);
    if (start !== null && (isBlank || startsBlock)) {
      yield { start, end: position };
      start = null;
    }
    if (HEADING.test(line)) {
      // A heading ends with its line, so the paragraph below starts a new block.
    } else if (!isBlank && !DIVIDER.test(line)) {
      start ??= position + marker.length;
    }
    position += line.length + 1;
  }
  if (start !== null) yield { start, end: text.length };
}

function segmenter(locale, granularity) {
  try {
    return new Intl.Segmenter(locale.replace('_', '-'), { granularity });
  } catch {
    return new Intl.Segmenter(undefined, { granularity });
  }
}

/** Returns the sentences of a note as { start, end, words }, with positions in the note. */
export function readSentences(markdown, locale = 'en') {
  const text = hideMarkup(markdown);
  const sentenceSegmenter = segmenter(locale, 'sentence');
  const wordSegmenter = segmenter(locale, 'word');
  const sentences = [];
  for (const block of readBlocks(text)) {
    // The segmenter would end a sentence at a line break inside a paragraph.
    const source = text.slice(block.start, block.end).replaceAll('\n', ' ');
    for (const { segment, index } of sentenceSegmenter.segment(source)) {
      const words = [...wordSegmenter.segment(segment)].filter((part) => part.isWordLike).length;
      if (words === 0) continue;
      const start = block.start + index + (segment.length - segment.trimStart().length);
      sentences.push({ start, end: block.start + index + segment.trimEnd().length, words });
    }
  }
  return sentences;
}

/** Returns what the panel shows: totals and the sentences above the limit, the longest first. */
export function findLongSentences(markdown, { limit, locale }) {
  const sentences = readSentences(markdown, locale);
  const text = hideMarkup(markdown);
  const words = sentences.reduce((sum, sentence) => sum + sentence.words, 0);
  return {
    count: sentences.length,
    average: sentences.length ? Math.round(words / sentences.length) : 0,
    long: sentences
      .filter((sentence) => sentence.words > limit)
      .map((sentence) => ({ ...sentence, text: text.slice(sentence.start, sentence.end).replace(/\s+/g, ' ') }))
      .sort((a, b) => b.words - a.words),
  };
}
