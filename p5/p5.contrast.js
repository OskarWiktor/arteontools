/*!
 * p5.contrast 1.0.0
 * WCAG contrast between colors and readable text colors for p5.js.
 * https://arteontools.com/colours/palettes-contrast/color-contrast-checker
 * MIT License, ArteonTools
 */
(function () {
  'use strict';

  // Relative luminance from 0-255 channels, as defined in WCAG 2.
  function luminance(rgb) {
    var linear = rgb.map(function (value) {
      var c = value / 255;
      return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4);
    });
    return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2];
  }

  function ratioOf(a, b) {
    var la = luminance(a);
    var lb = luminance(b);
    return (Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05);
  }

  function addon(p5, fn) {
    // Reads any value that color() accepts as 0-255 red, green and blue,
    // whatever colorMode() the sketch uses.
    function channels(sketch, value) {
      if (value === null || value === undefined) {
        throw new TypeError('p5.contrast: a color is missing');
      }
      var c = value instanceof p5.Color ? value : sketch.color(value);
      sketch.push();
      sketch.colorMode(sketch.RGB, 255, 255, 255, 255);
      var rgb = [sketch.red(c), sketch.green(c), sketch.blue(c)];
      sketch.pop();
      if (rgb.some(isNaN)) {
        throw new TypeError('p5.contrast: cannot read a color from ' + String(value));
      }
      return rgb.map(function (v) {
        return Math.min(255, Math.max(0, v));
      });
    }

    fn.contrastRatio = function (first, second) {
      return ratioOf(channels(this, first), channels(this, second));
    };

    fn.contrastLevel = function (first, second, largeText) {
      var ratio = this.contrastRatio(first, second);
      var aaa = largeText ? 4.5 : 7;
      var aa = largeText ? 3 : 4.5;
      return ratio >= aaa ? 'AAA' : ratio >= aa ? 'AA' : 'fail';
    };

    fn.readableColor = function (background) {
      var bg = channels(this, background);
      var onBlack = ratioOf(bg, [0, 0, 0]);
      var onWhite = ratioOf(bg, [255, 255, 255]);
      this.push();
      this.colorMode(this.RGB, 255, 255, 255, 255);
      var result = onWhite >= onBlack ? this.color(255) : this.color(0);
      this.pop();
      return result;
    };
  }

  if (typeof p5 === 'undefined') {
    return;
  }
  if (typeof p5.registerAddon === 'function') {
    p5.registerAddon(addon);
  } else {
    addon(p5, p5.prototype);
  }
})();
