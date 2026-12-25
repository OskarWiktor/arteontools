/**
 * Print Size for Penpot.
 *
 * This file talks to Penpot: it reads the selection and creates boards.
 * The panel itself is panel.html, served from arteontools.com, because a content
 * delivery network does not serve HTML pages. No design data leaves the
 * browser: the panel gets only the width and height of the selection.
 */
const PANEL_URL = 'https://arteontools.com/embed/penpot/print-size/panel.html';
const MAX_SIDE = 40000;
const GAP = 100;

penpot.ui.open('Print Size', PANEL_URL, { width: 320, height: 620 });

let watched = [];

function sendSelection() {
  const shapes = penpot.selection;
  if (shapes.length === 0) {
    penpot.ui.sendMessage({ type: 'selection', count: 0 });
    return;
  }
  const boxes = shapes.map((shape) => shape.bounds);
  const left = Math.min(...boxes.map((box) => box.x));
  const top = Math.min(...boxes.map((box) => box.y));
  const right = Math.max(...boxes.map((box) => box.x + box.width));
  const bottom = Math.max(...boxes.map((box) => box.y + box.height));
  penpot.ui.sendMessage({
    type: 'selection',
    count: shapes.length,
    width: right - left,
    height: bottom - top,
  });
}

/** Resizing a layer does not change the selection, so each layer is watched. */
function watchSelection() {
  watched.forEach((listener) => penpot.off(listener));
  watched = penpot.selection.map((shape) =>
    penpot.on('shapechange', sendSelection, { shapeId: shape.id }),
  );
  sendSelection();
}

function isSide(value) {
  return Number.isInteger(value) && value >= 1 && value <= MAX_SIDE;
}

/** To the right of everything on the page, or in the middle of an empty page. */
function findPlace(width, height) {
  const boxes = penpot.currentPage.root.children.map((shape) => shape.bounds);
  if (boxes.length === 0) {
    const { center } = penpot.viewport;
    return {
      x: Math.round(center.x - width / 2),
      y: Math.round(center.y - height / 2),
    };
  }
  return {
    x: Math.round(Math.max(...boxes.map((box) => box.x + box.width))) + GAP,
    y: Math.round(Math.min(...boxes.map((box) => box.y))),
  };
}

function createBoard({ name, width, height, bleed }) {
  if (!isSide(width) || !isSide(height)) return;
  const place = findPlace(width, height);
  const undo = penpot.history.undoBlockBegin();
  const board = penpot.createBoard();
  board.name = String(name);
  board.resize(width, height);
  board.x = place.x;
  board.y = place.y;
  if (bleed > 0) {
    board.addRulerGuide('vertical', bleed);
    board.addRulerGuide('vertical', width - bleed);
    board.addRulerGuide('horizontal', bleed);
    board.addRulerGuide('horizontal', height - bleed);
  }
  penpot.history.undoBlockFinish(undo);
  penpot.selection = [board];
  penpot.viewport.zoomIntoView([board]);
  penpot.ui.sendMessage({ type: 'created', width, height });
}

penpot.ui.onMessage((message) => {
  if (!message || typeof message !== 'object') return;
  if (message.type === 'ready') {
    penpot.ui.sendMessage({ type: 'theme', theme: penpot.theme });
    watchSelection();
  }
  if (message.type === 'create') createBoard(message);
});

penpot.on('selectionchange', watchSelection);
penpot.on('themechange', (theme) =>
  penpot.ui.sendMessage({ type: 'theme', theme }),
);
