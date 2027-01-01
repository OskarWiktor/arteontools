// Writes paper-sizes.excalidrawlib. Needs Playwright, because text widths are measured in Excalidraw itself.
const fs = require('node:fs');
const path = require('node:path');
const { chromium } = require('playwright');

const PX_PER_MM = 2;
const INCH = 25.4;
const FONT_FAMILY = 6; // Nunito
const LINE_HEIGHT = 1.35;
const COLORS = { trim: '#1e1e1e', bleed: '#e03131', safe: '#1971c2' };

const inches = (width, height) => [width * INCH, height * INCH];

// bleed and safe are distances from the trim edge in millimetres.
const SIZES = [
  { name: 'A2', size: [420, 594], label: '420 × 594 mm', bleed: 3, safe: 5 },
  { name: 'A3', size: [297, 420], label: '297 × 420 mm', bleed: 3, safe: 5 },
  { name: 'A4', size: [210, 297], label: '210 × 297 mm', bleed: 3, safe: 5 },
  { name: 'A5', size: [148, 210], label: '148 × 210 mm', bleed: 3, safe: 5 },
  { name: 'A6', size: [105, 148], label: '105 × 148 mm', bleed: 3, safe: 5 },
  { name: 'DL flyer', size: [99, 210], label: '99 × 210 mm', bleed: 3, safe: 5 },
  { name: 'US Letter', size: inches(8.5, 11), label: '8.5 × 11 in', bleed: INCH / 8, safe: INCH / 4 },
  { name: 'US Legal', size: inches(8.5, 14), label: '8.5 × 14 in', bleed: INCH / 8, safe: INCH / 4 },
  { name: 'US Tabloid', size: inches(11, 17), label: '11 × 17 in', bleed: INCH / 8, safe: INCH / 4 },
  { name: 'Business card, Europe', size: [85, 55], label: '85 × 55 mm', bleed: 3, safe: 3 },
  { name: 'Business card, US', size: inches(3.5, 2), label: '3.5 × 2 in', bleed: INCH / 8, safe: INCH / 8 },
  { name: 'Business card, Japan', size: [91, 55], label: '91 × 55 mm', bleed: 3, safe: 3 },
  { name: 'DL envelope', size: [220, 110], label: '220 × 110 mm', flap: true },
  { name: 'C5 envelope', size: [229, 162], label: '229 × 162 mm', flap: true },
  { name: 'C6 envelope', size: [162, 114], label: '162 × 114 mm', flap: true },
  { name: 'No. 10 envelope, US', size: inches(9.5, 4.125), label: '9.5 × 4.125 in', flap: true },
];

let counter = 0;
const nextId = () => `arteontools-paper-${(counter += 1)}`;
const round = (value) => Math.round(value * 100) / 100;

function baseElement(type, x, y, width, height, groupId) {
  return {
    id: nextId(), type, x: round(x), y: round(y), width: round(width), height: round(height), angle: 0,
    strokeColor: COLORS.trim, backgroundColor: 'transparent', fillStyle: 'solid', strokeWidth: 2, strokeStyle: 'solid',
    roughness: 0, opacity: 100, groupIds: [groupId], frameId: null, roundness: null, seed: counter, version: 1,
    versionNonce: counter, isDeleted: false, boundElements: null, updated: 1, link: null, locked: false,
  };
}

function textElement(text, fontSize, centerX, top, groupId, measure) {
  const width = measure(text, fontSize);
  return {
    ...baseElement('text', centerX - width / 2, top, width, fontSize * LINE_HEIGHT, groupId),
    text, originalText: text, fontSize, fontFamily: FONT_FAMILY, textAlign: 'center', verticalAlign: 'top',
    containerId: null, autoResize: true, lineHeight: LINE_HEIGHT,
  };
}

function buildItem(spec, measure) {
  const groupId = nextId();
  const [width, height] = spec.size.map((side) => side * PX_PER_MM);
  const inset = (distance, color, style) => ({
    ...baseElement('rectangle', distance, distance, width - 2 * distance, height - 2 * distance, groupId),
    strokeColor: color, strokeStyle: style,
  });
  const elements = [{ ...inset(0, COLORS.trim, 'solid'), backgroundColor: '#ffffff' }];
  if (spec.bleed) elements.push(inset(-spec.bleed * PX_PER_MM, COLORS.bleed, 'dashed'));
  if (spec.safe) elements.push(inset(spec.safe * PX_PER_MM, COLORS.safe, 'dotted'));
  if (spec.flap) {
    const depth = height * 0.42;
    elements.push({
      ...baseElement('line', 0, 0, width, depth, groupId),
      points: [[0, 0], [round(width / 2), round(depth)], [round(width), 0]],
      lastCommittedPoint: null, startBinding: null, endBinding: null, startArrowhead: null, endArrowhead: null, polygon: false,
    });
  }
  const fittingSize = (text, share) => (width * share) / measure(text, 1);
  const nameSize = Math.min(height / 6, width / 6, fittingSize(spec.name, 0.78));
  const labelSize = round(Math.min(nameSize * 0.8, fittingSize(spec.label, 0.7)));
  const blockHeight = (nameSize + labelSize) * LINE_HEIGHT;
  const top = spec.flap ? height * 0.5 : (height - blockHeight) / 2;
  elements.push(textElement(spec.name, round(nameSize), width / 2, top, groupId, measure));
  elements.push(textElement(spec.label, labelSize, width / 2, top + nameSize * LINE_HEIGHT, groupId, measure));
  return { id: nextId(), status: 'unpublished', name: `${spec.name} (${spec.label})`, created: Date.UTC(2027, 0, 1), elements };
}

async function main() {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  await page.goto('https://excalidraw.com/', { waitUntil: 'load' });
  await page.waitForTimeout(4000);
  const widths = await page.evaluate(async (requests) => {
    await document.fonts.load('20px Nunito');
    const context = document.createElement('canvas').getContext('2d');
    context.font = '100px Nunito';
    return Object.fromEntries(requests.map((text) => [text, context.measureText(text).width / 100]));
  }, SIZES.flatMap((spec) => [spec.name, spec.label]));
  await browser.close();
  const measure = (text, fontSize) => widths[text] * fontSize;
  const library = { type: 'excalidrawlib', version: 2, source: 'https://excalidraw.com', libraryItems: SIZES.map((spec) => buildItem(spec, measure)) };
  fs.writeFileSync(path.join(__dirname, 'paper-sizes.excalidrawlib'), `${JSON.stringify(library, null, 2)}\n`);
}

main();
