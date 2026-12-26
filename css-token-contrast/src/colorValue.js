import { converter, parse } from 'culori';
import valueParser from 'postcss-value-parser';

const toRgb = converter('rgb');

function splitArguments(nodes) {
  const comma = nodes.findIndex((node) => node.type === 'div' && node.value === ',');
  if (comma === -1) return [nodes, null];
  return [nodes.slice(0, comma), nodes.slice(comma + 1)];
}

/** Replaces var() and light-dark() with their values in the given theme. */
function resolveNodes(nodes, theme, visited) {
  return nodes
    .map((node) => {
      if (node.type !== 'function') return valueParser.stringify(node);

      const name = node.value.toLowerCase();
      const [first, second] = splitArguments(node.nodes);
      if (name === 'light-dark' && second) {
        return resolveNodes(theme.isDark ? second : first, theme, visited).trim();
      }
      if (name !== 'var') return `${node.value}(${resolveNodes(node.nodes, theme, visited)})`;

      const variable = valueParser.stringify(first).trim();
      if (visited.includes(variable)) {
        throw new Error(`${variable} refers to itself.`);
      }
      const value = theme.variables.get(variable);
      if (value !== undefined) {
        return resolveNodes(valueParser(value).nodes, theme, [...visited, variable]).trim();
      }
      if (second) return resolveNodes(second, theme, visited).trim();
      throw new Error(`${variable} is not defined.`);
    })
    .join('');
}

/** "210 40% 98%" is how shadcn/ui kept its colors before Tailwind CSS 4: the channels of hsl() without the function. */
function parseColor(value) {
  const color = parse(value);
  if (color) return color;
  return /^[\d.]+(deg)?\s+[\d.]+%\s+[\d.]+%$/.test(value) ? parse(`hsl(${value})`) : undefined;
}

function toByte(channel) {
  return Math.round(Math.min(1, Math.max(0, channel ?? 0)) * 255);
}

/** Returns { r, g, b, alpha } with channels from 0 to 255, for a variable name or a color value. */
export function readColor(input, theme) {
  const source = input.startsWith('--') ? `var(${input})` : input;
  const value = resolveNodes(valueParser(source).nodes, theme, []).trim();
  const color = parseColor(value);
  if (!color) throw new Error(`"${value}" is not a color this plugin can read.`);

  const rgb = toRgb(color);
  return { r: toByte(rgb.r), g: toByte(rgb.g), b: toByte(rgb.b), alpha: rgb.alpha ?? 1 };
}
