const byId = (id) => document.getElementById(id);
const REFRESH_MS = 5000;

const state = { revision: 0, colors: [], canEdit: false, selected: null, saving: false, queued: false };

const labelOf = (color) => color.name || color.hex;

function setMessage(text) {
  byId('message').textContent = text;
}

function setStatus(text) {
  byId('status').textContent = text;
}

function element(tag, properties = {}, children = []) {
  const node = Object.assign(document.createElement(tag), properties);
  node.append(...children);
  return node;
}

async function load() {
  const response = await fetch('api/palette', { cache: 'no-store' });
  if (!response.ok) throw new Error(`The server answered ${response.status}`);
  const palette = await response.json();
  const changed = palette.revision !== state.revision || palette.canEdit !== state.canEdit;
  Object.assign(state, palette);
  return changed;
}

// Only one save runs at a time. Changes made meanwhile go out in the next one.
async function save() {
  if (state.saving) {
    state.queued = true;
    return;
  }
  state.saving = true;
  setStatus('Saving');
  try {
    do {
      state.queued = false;
      const response = await fetch('api/palette', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ revision: state.revision, colors: state.colors }),
      });
      if (response.status === 409) {
        state.queued = false;
        await load();
        state.selected = null;
        render();
        setStatus('');
        setMessage('Someone else changed this palette at the same time, so the newest version is shown. Please make your change again.');
        return;
      }
      if (!response.ok) throw new Error(`The server answered ${response.status}`);
      state.revision = (await response.json()).revision;
    } while (state.queued);
    setStatus('All changes are saved.');
  } catch {
    setStatus('');
    setMessage('The last change could not be saved. Check your connection and change something again.');
  } finally {
    state.saving = false;
  }
}

function update() {
  setMessage('');
  render();
  save();
}

function addColors(colors) {
  const known = new Set(state.colors.map((color) => color.hex));
  const fresh = colors.filter((color) => !known.has(color.hex));
  if (!fresh.length) {
    setMessage('This palette already has that color.');
    return false;
  }
  const room = MAX_COLORS - state.colors.length;
  if (room <= 0) {
    setMessage(`A palette holds up to ${MAX_COLORS} colors. Remove one first.`);
    return false;
  }
  state.colors.push(...fresh.slice(0, room));
  update();
  if (fresh.length > room) setMessage(`A palette holds up to ${MAX_COLORS} colors, and only the first ${room} of these fit.`);
  return true;
}

function renderColors() {
  byId('colors-empty').hidden = state.colors.length > 0;
  byId('colors').replaceChildren(...state.colors.map((color, index) => {
    if (!state.canEdit) {
      const swatch = element('div', { className: 'swatch' });
      swatch.style.background = color.hex;
      return element('li', {}, [swatch, element('span', { textContent: color.name || 'No name' }), element('code', { textContent: color.hex })]);
    }
    const picker = element('input', { type: 'color', className: 'swatch', value: color.hex.toLowerCase(), ariaLabel: `Change ${labelOf(color)}` });
    picker.addEventListener('change', () => {
      const hex = picker.value.toUpperCase();
      if (state.colors.some((other, place) => place !== index && other.hex === hex)) {
        setMessage('This palette already has that color.');
        picker.value = color.hex.toLowerCase();
        return;
      }
      color.hex = hex;
      update();
    });
    const name = element('input', { type: 'text', value: color.name, maxLength: 40, placeholder: 'No name', ariaLabel: `Name of ${color.hex}` });
    name.addEventListener('change', () => {
      color.name = name.value.trim();
      update();
    });
    const remove = element('button', { type: 'button', className: 'quiet', textContent: 'Remove', ariaLabel: `Remove ${labelOf(color)}` });
    remove.addEventListener('click', () => {
      state.colors.splice(index, 1);
      state.selected = null;
      update();
      (byId('colors').querySelectorAll('button')[Math.min(index, state.colors.length - 1)] || byId('add-name')).focus();
    });
    return element('li', {}, [picker, name, element('code', { textContent: color.hex }), remove]);
  }));
}

function renderMatrix() {
  byId('pairs').hidden = state.colors.length < 2;
  const head = element('tr', {}, [element('td'), ...state.colors.map((color) => element('th', { scope: 'col', textContent: labelOf(color) }))]);
  const rows = state.colors.map((text, row) => element('tr', {}, [
    element('th', { scope: 'row', textContent: labelOf(text) }),
    ...state.colors.map((background, column) => {
      if (row === column) return element('td');
      const ratio = contrastRatio(parseHex(text.hex), parseHex(background.hex));
      const rating = ratingFor(ratio);
      const cell = element('button', {
        type: 'button',
        ariaPressed: String(state.selected?.row === row && state.selected?.column === column),
        ariaLabel: `${labelOf(text)} on ${labelOf(background)}: ${formatRatio(ratio)}, ${rating}`,
      }, [formatRatio(ratio), element('small', { className: ratio < 3 ? 'tag low' : 'tag', textContent: rating })]);
      cell.style.color = text.hex;
      cell.style.background = background.hex;
      cell.addEventListener('click', () => {
        state.selected = { row, column };
        renderMatrix();
        byId('matrix').rows[row + 1].cells[column + 1].firstChild.focus();
      });
      return element('td', {}, [cell]);
    }),
  ]));
  byId('matrix').replaceChildren(element('thead', {}, [head]), element('tbody', {}, rows));
  renderDetail();
}

function renderDetail() {
  byId('detail').hidden = !state.selected;
  if (!state.selected) return;
  const text = state.colors[state.selected.row];
  const background = state.colors[state.selected.column];
  const ratio = contrastRatio(parseHex(text.hex), parseHex(background.hex));
  const shade = ratio < 4.5 ? nearestPassingShade(parseHex(text.hex), parseHex(background.hex), 4.5) : null;
  const shadeHex = shade && toHex(shade);
  byId('sample').style.color = text.hex;
  byId('sample').style.background = background.hex;
  byId('detail-title').textContent = `${labelOf(text)} on ${labelOf(background)}`;
  const verdicts = {
    AAA: 'It passes level AAA, so it is easy to read at any size.',
    AA: 'It passes level AA for text of any size.',
    'Large text': 'Use it only for large text, icons and borders.',
    'Too low': 'It is too hard to read, so avoid it for text and icons.',
  };
  byId('detail-text').textContent = `The contrast ratio is ${formatRatio(ratio)}. ${verdicts[ratingFor(ratio)]}`
    + (shadeHex ? ` The closest text color that reaches 4.5 is ${shadeHex}.` : '');
  const fix = byId('fix');
  fix.hidden = !shadeHex || state.colors.some((color) => color.hex === shadeHex);
  fix.textContent = `Add ${shadeHex} to the palette`;
  fix.onclick = () => addColors([{ name: text.name ? `${text.name} readable`.slice(0, 40) : '', hex: shadeHex }]);
}

function render() {
  document.body.classList.toggle('viewer', !state.canEdit);
  renderColors();
  renderMatrix();
}

function copyText(text) {
  const area = element('textarea', { value: text });
  area.style.cssText = 'position:fixed;top:0;opacity:0';
  document.body.append(area);
  area.select();
  const copied = document.execCommand('copy');
  area.remove();
  return copied;
}

byId('add-form').addEventListener('submit', (event) => {
  event.preventDefault();
  const color = parseHex(byId('add-hex').value);
  if (!color) {
    setMessage('Enter a hex code with 3 or 6 characters, for example #1D4ED8.');
    byId('add-hex').focus();
    return;
  }
  if (!addColors([{ name: byId('add-name').value.trim(), hex: toHex(color) }])) return;
  byId('add-form').reset();
  byId('add-name').focus();
});

byId('paste-add').addEventListener('click', () => {
  const colors = parsePastedColors(byId('paste').value);
  if (!colors.length) {
    setMessage('There are no hex codes in this text.');
    return;
  }
  if (addColors(colors)) byId('paste').value = '';
});

byId('copy').addEventListener('click', () => {
  const copied = copyText(toCss(state.colors));
  byId('copy').focus();
  setStatus(copied ? 'The CSS is in your clipboard.' : 'Your browser did not allow copying.');
});

async function refresh() {
  const isTyping = ['INPUT', 'TEXTAREA'].includes(document.activeElement?.tagName);
  if (document.hidden || state.saving || isTyping) return;
  try {
    const before = state.revision;
    if (await load()) {
      if (before !== state.revision) state.selected = null;
      render();
    }
  } catch {
    // The next refresh tries again.
  }
}

load().then(render).catch(() => setMessage('The palette could not be opened. Reload the page to try again.'));
setInterval(refresh, REFRESH_MS);
