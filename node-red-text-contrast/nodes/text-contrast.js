const { pickTextColor, readColor } = require('./contrast.js');

/** Contrast limits from WCAG 2.2, success criteria 1.4.3 and 1.4.6. */
const LIMITS = { AA: 4.5, AAA: 7, large: 3 };

module.exports = function registerTextContrast(RED) {
  function TextContrastNode(config) {
    RED.nodes.createNode(this, config);

    const limit = LIMITS[config.level] ?? LIMITS.AA;
    const property = config.property || 'payload';
    let textColors = [];
    try {
      textColors = [config.darkText, config.lightText].filter((color) => color?.trim()).map(readColor);
      if (textColors.length === 0) throw new Error('Enter at least one text color.');
    } catch (error) {
      this.status({ fill: 'red', shape: 'ring', text: 'check the text colors' });
      this.error(error.message);
      return;
    }

    this.on('input', (msg, send, done) => {
      try {
        const background = readColor(RED.util.getMessageProperty(msg, property));
        const { color, ratio } = pickTextColor(background, textColors);
        const passes = ratio >= limit;
        // Rounded down, so that 4.499 is never shown as a passing 4.5.
        const contrast = Math.floor(ratio * 100 + 1e-9) / 100;

        msg.background = background;
        msg.textColor = color;
        msg.contrast = contrast;
        msg.readable = passes;
        this.status({ fill: passes ? 'green' : 'yellow', shape: 'dot', text: `${color} on ${background}, ${contrast.toFixed(2)}:1` });
        send(msg);
        done();
      } catch (error) {
        this.status({ fill: 'red', shape: 'ring', text: 'not a color' });
        done(error);
      }
    });
  }

  RED.nodes.registerType('text-contrast', TextContrastNode);
};
