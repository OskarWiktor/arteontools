// Runs in the plugin sandbox of Lottie Creator.

const MAX_SAMPLES = 400;

let background = { source: 'custom', color: { r: 255, g: 255, b: 255 } };
let textLimit = 4.5;
let entries = new Map();
let ignoreSelectionEvent = false;

function framesToCheck(property) {
  if (!property.isAnimated || property.keyframes.length === 0) return [undefined];
  const frames = property.keyframes.map((keyframe) => keyframe.frame);
  const first = Math.floor(Math.min(...frames));
  const last = Math.ceil(Math.max(...frames));
  const step = Math.max(1, Math.ceil((last - first) / MAX_SAMPLES));
  const all = new Set(frames);
  for (let frame = first; frame <= last; frame += step) all.add(frame);
  return [...all].sort((a, b) => a - b);
}

// The lowest contrast that the paint reaches at any point of the animation.
function lowestContrast(paint) {
  const property = paint.type === 'SOLID' ? paint.color : paint.stops;
  let lowest = null;
  for (const frame of framesToCheck(property)) {
    const value = frame === undefined ? property.staticValue : property.getValueAt(frame);
    const colors = paint.type === 'SOLID' ? [value] : value.map((stop) => stop.color);
    for (const color of colors) {
      const ratio = contrastRatio(color, background.color);
      if (!lowest || ratio < lowest.ratio) lowest = { ratio, color: toColor(color), frame: frame === undefined ? null : frame };
    }
  }
  return lowest;
}

function collectPaints(container, layer, found) {
  for (const fill of container.fills) found.push({ node: container, layer, paint: fill, kind: 'Fill' });
  for (const stroke of container.strokes) found.push({ node: container, layer, paint: stroke.fill, kind: 'Stroke' });
  for (const shape of container.shapes) if (shape.type === 'GROUP') collectPaints(shape, layer, found);
}

function collectLayer(layer) {
  const found = [];
  if (layer.type === 'TEXT_LAYER') {
    if (layer.fill) found.push({ node: layer, layer, paint: layer.fill, kind: 'Text' });
  } else if (layer.type === 'SHAPE_LAYER') {
    collectPaints(layer, layer, found);
  }
  return found;
}

function scan(status) {
  const scene = creator.activeScene;
  if (background.source === 'scene') {
    if (scene.backgroundColor) background.color = toColor(scene.backgroundColor);
    else background = { source: 'custom', color: background.color };
  }
  entries = new Map();
  const rows = [];
  let nestedScenes = 0;
  for (const layer of scene.layers) {
    if (layer.visible === false || layer.id === background.layerId) continue;
    if (layer.type === 'SCENE_LAYER') nestedScenes += 1;
    for (const item of collectLayer(layer)) {
      const lowest = lowestContrast(item.paint);
      if (!lowest) continue;
      const limit = item.kind === 'Text' ? textLimit : SHAPE_LIMIT;
      const id = String(entries.size);
      entries.set(id, { ...item, limit, frame: lowest.frame });
      const passes = lowest.ratio >= limit;
      rows.push({
        id,
        name: item.node === layer ? layer.name : `${layer.name} / ${item.node.name}`,
        kind: item.paint.type === 'SOLID' ? item.kind : `${item.kind}, gradient`,
        hex: toHex(lowest.color),
        ratio: lowest.ratio,
        ratioText: formatRatio(lowest.ratio),
        limit,
        frame: lowest.frame,
        passes,
        canFix: !passes && item.paint.type === 'SOLID' && nearestPassingShade(lowest.color, background.color, limit) !== null,
      });
    }
  }
  rows.sort((a, b) => Number(a.passes) - Number(b.passes) || a.ratio - b.ratio);
  creator.ui.postMessage({
    type: 'report',
    scene: scene.name,
    background: { source: background.source, hex: toHex(background.color) },
    sceneHasColor: scene.backgroundColor !== null && scene.backgroundColor !== undefined,
    textLimit,
    nestedScenes,
    rows,
    status: status || '',
  });
}

function fix(entry) {
  const property = entry.paint.color;
  if (property.isAnimated) {
    for (const keyframe of property.keyframes) {
      const shade = nearestPassingShade(keyframe.value, background.color, entry.limit);
      if (shade) keyframe.value = shade;
    }
  } else {
    const shade = nearestPassingShade(property.staticValue, background.color, entry.limit);
    if (shade) property.staticValue = shade;
  }
}

function colorOfSelection() {
  for (const node of creator.selection.nodes) {
    const layer = node.type === 'TEXT_LAYER' || node.fills ? node : node.parent;
    const paint = layer && (layer.fill || (layer.fills && layer.fills.find((fill) => fill.type === 'SOLID')));
    if (paint) return toColor(paint.color.getValueAt());
    if (layer && layer.shapes) {
      const found = [];
      collectPaints(layer, layer, found);
      const solid = found.find((item) => item.kind === 'Fill' && item.paint.type === 'SOLID');
      if (solid) return toColor(solid.paint.color.getValueAt());
    }
  }
  return null;
}

function sendTheme(theme) {
  creator.ui.postMessage({ type: 'theme', isLight: theme.isLight });
}

const actions = {
  ready: () => {
    sendTheme(creator.ui.theme);
    if (creator.activeScene.backgroundColor) background.source = 'scene';
    scan();
  },
  refresh: () => scan(),
  'set-background': ({ hex }) => {
    const color = parseHex(hex);
    if (!color) return scan('Type a color such as #1A2B3C.');
    background = { source: 'custom', color };
    scan();
  },
  'scene-background': () => {
    const color = creator.activeScene.backgroundColor;
    if (color) background = { source: 'scene', color: toColor(color) };
    scan(color ? '' : 'This scene has a transparent background. Choose a color instead.');
  },
  'selection-background': () => {
    const color = colorOfSelection();
    if (!color) return scan('Select a layer with a solid fill first.');
    background = { source: 'selection', color, layerId: creator.utils.isLayer(creator.selection.nodes[0]) ? creator.selection.nodes[0].id : undefined };
    scan();
  },
  'set-text-limit': ({ limit }) => {
    if (TEXT_LIMITS.includes(limit)) textLimit = limit;
    scan();
  },
  show: ({ id }) => {
    const entry = entries.get(id);
    if (!entry) return;
    ignoreSelectionEvent = true;
    creator.selection.nodes = [entry.layer];
    if (entry.frame !== null) creator.timeline.goToFrame(entry.frame);
  },
  fix: ({ id }) => {
    const entry = entries.get(id);
    if (!entry || entry.paint.type !== 'SOLID') return;
    fix(entry);
    const passes = lowestContrast(entry.paint).ratio >= entry.limit;
    scan(passes
      ? `Color changed in ${entry.layer.name}. Use undo in Lottie Creator to go back.`
      : `The keyframes of ${entry.layer.name} pass now, but the color is too close to the background between them.`);
  },
  'open-web': () => creator.openLink('https://arteontools.com/colours/palettes-contrast/color-contrast-checker'),
};

creator.ui.show({ width: 340, height: 520 });

creator.ui.onMessage((message) => {
  const action = message && Object.hasOwn(actions, message.type) ? actions[message.type] : null;
  if (!action) return;
  try {
    action(message);
  } catch (error) {
    creator.ui.postMessage({ type: 'error', text: `Something went wrong: ${error && error.message ? error.message : error}` });
  }
});

creator.on('selection:nodes', () => {
  if (ignoreSelectionEvent) {
    ignoreSelectionEvent = false;
    return;
  }
  scan();
});

creator.on('change:theme', sendTheme);
