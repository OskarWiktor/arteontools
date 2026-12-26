import type { Rgb } from './contrast';

/** Two colors nobody uses on purpose. A probe that takes them over has no valid color of its own. */
const INHERITED_COLORS = ['rgb(1, 2, 3)', 'rgb(3, 2, 1)'];

function toCssValue(input: string) {
  return input.startsWith('--') ? `var(${input})` : input;
}

/**
 * Lets the browser work out a color in the place where the story is drawn,
 * so var(), light-dark(), color-mix() and the current theme all count.
 */
export function computeColor(input: string, place: Element): string | null {
  const parent = document.createElement('span');
  const probe = document.createElement('span');
  parent.style.display = 'none';
  probe.style.color = toCssValue(input);
  parent.append(probe);
  place.append(parent);

  const colors = INHERITED_COLORS.map((color) => {
    parent.style.setProperty('color', color, 'important');
    return getComputedStyle(probe).color;
  });
  parent.remove();
  return colors[0] === colors[1] ? colors[0] : null;
}

let context: CanvasRenderingContext2D | null = null;

function canvasContext() {
  if (!context) {
    const canvas = document.createElement('canvas');
    canvas.width = 1;
    canvas.height = 1;
    context = canvas.getContext('2d', { willReadFrequently: true });
  }
  if (!context) throw new Error('This browser has no 2D canvas.');
  return context;
}

/** Paints the colors one over another and reads the result, so any color space ends up as sRGB bytes. */
function paint(...colors: string[]) {
  const canvas = canvasContext();
  canvas.clearRect(0, 0, 1, 1);
  for (const color of colors) {
    canvas.fillStyle = color;
    canvas.fillRect(0, 0, 1, 1);
  }
  const [r, g, b, alpha] = canvas.getImageData(0, 0, 1, 1).data;
  return { r, g, b, alpha };
}

export function isOpaque(color: string) {
  return paint(color).alpha === 255;
}

/** A translucent text color is painted over its background, as on the page. */
export function readPaintedColors(textColor: string, backgroundColor: string): { text: Rgb; background: Rgb } {
  return { text: paint(backgroundColor, textColor), background: paint(backgroundColor) };
}
