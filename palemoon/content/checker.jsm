"use strict";

this.EXPORTED_SYMBOLS = ["ContrastChecker"];

const WHITE = { r: 255, g: 255, b: 255, a: 1 };

/** Reads the computed value of a CSS color. Returns null for notations other than rgb() and rgba(). */
function parseColor(value) {
  if (value === "transparent") return { r: 0, g: 0, b: 0, a: 0 };
  const match = /^rgba?\(\s*([\d.]+)[,\s]+([\d.]+)[,\s]+([\d.]+)(?:\s*[,/]\s*([\d.]+))?\s*\)$/.exec(value);
  if (!match) return null;
  return { r: +match[1], g: +match[2], b: +match[3], a: match[4] === undefined ? 1 : +match[4] };
}

/** Puts a color with transparency on top of an opaque color. */
function blend(top, bottom) {
  const mix = (channel) => top[channel] * top.a + bottom[channel] * (1 - top.a);
  return { r: mix("r"), g: mix("g"), b: mix("b"), a: 1 };
}

function luminance(color) {
  const linear = (value) => {
    const channel = value / 255;
    return channel <= 0.04045 ? channel / 12.92 : Math.pow((channel + 0.055) / 1.055, 2.4);
  };
  return 0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b);
}

function contrastRatio(first, second) {
  const a = luminance(first);
  const b = luminance(second);
  return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
}

function toHex(color) {
  const part = (value) => ("0" + Math.round(value).toString(16)).slice(-2);
  return "#" + part(color.r) + part(color.g) + part(color.b);
}

/**
 * Finds the color behind an element. Returns null when an image, a gradient or
 * an element with opacity is on the way, because the color cannot be known then.
 */
function findBackground(window, element) {
  const layers = [];
  for (let node = element; node && node.nodeType === 1; node = node.parentNode) {
    const style = window.getComputedStyle(node, null);
    if (parseFloat(style.opacity) < 1) return null;
    const color = parseColor(style.backgroundColor);
    if (!color) return null;
    if (style.backgroundImage !== "none") return null;
    if (color.a > 0) layers.push(color);
    if (color.a === 1) break;
  }
  return layers.reduceRight((below, layer) => blend(layer, below), WHITE);
}

function isVisible(style, element) {
  if (style.visibility !== "visible" || style.display === "none") return false;
  const box = element.getBoundingClientRect();
  return box.width > 1 && box.height > 1;
}

/** WCAG counts text as large from 18 pt, or from 14 pt when it is bold. */
function isLarge(style) {
  const points = parseFloat(style.fontSize) * 0.75;
  const weight = style.fontWeight === "bold" ? 700 : parseInt(style.fontWeight, 10) || 400;
  return points >= 18 || (points >= 14 && weight >= 700);
}

this.ContrastChecker = {
  contrastRatio,
  parseColor,

  /** Checks every element of the page that contains text of its own. */
  check(window) {
    const document = window.document;
    const report = { checked: 0, skipped: 0, problems: [] };
    if (!document.body) return report;
    const seen = new Set();
    const walker = document.createTreeWalker(document.body, 4 /* SHOW_TEXT */, null, false);
    while (walker.nextNode()) {
      const text = walker.currentNode.data.replace(/\s+/g, " ").trim();
      const element = walker.currentNode.parentNode;
      if (!text || !element || seen.has(element)) continue;
      if (/^(script|style|noscript|template|title|option)$/i.test(element.localName)) continue;
      seen.add(element);
      const style = window.getComputedStyle(element, null);
      if (!style || !isVisible(style, element)) continue;
      const color = parseColor(style.color);
      const background = findBackground(window, element);
      if (!color || !background) {
        report.skipped++;
        continue;
      }
      report.checked++;
      const shown = blend(color, background);
      const ratio = contrastRatio(shown, background);
      const needed = isLarge(style) ? 3 : 4.5;
      if (ratio < needed) {
        report.problems.push({ element, text, ratio, needed, color: toHex(shown), background: toHex(background) });
      }
    }
    report.problems.sort((a, b) => a.ratio - b.ratio);
    return report;
  },
};
