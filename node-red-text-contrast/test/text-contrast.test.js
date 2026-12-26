const assert = require('node:assert/strict');
const { after, afterEach, before, test } = require('node:test');
const helper = require('node-red-node-test-helper');
const textContrast = require('../nodes/text-contrast.js');

helper.init(require.resolve('node-red'));

before(() => new Promise((resolve) => helper.startServer(resolve)));
after(() => new Promise((resolve) => helper.stopServer(resolve)));
afterEach(() => helper.unload());

/** Sends one message through the node and returns the message it sends on, or the error it reports. */
async function run(message, settings = {}) {
  const flow = [
    { id: 'tab', type: 'tab' },
    { id: 'node', z: 'tab', type: 'text-contrast', darkText: '#111111', lightText: '#ffffff', ...settings, wires: [['out']] },
    { id: 'out', z: 'tab', type: 'helper' },
    { id: 'errors', z: 'tab', type: 'catch', wires: [['caught']] },
    { id: 'caught', z: 'tab', type: 'helper' },
  ];
  await helper.load([textContrast, require('@node-red/nodes/core/common/25-catch.js')], flow);
  return new Promise((resolve) => {
    helper.getNode('out').on('input', resolve);
    helper.getNode('caught').on('input', (msg) => resolve({ error: msg.error.message }));
    helper.getNode('node').receive(message);
  });
}

test('picks dark text on yellow', async () => {
  const msg = await run({ payload: '#ffcc00', topic: 'kept' });
  assert.equal(msg.textColor, '#111111');
  assert.equal(msg.background, '#ffcc00');
  assert.equal(msg.contrast, 12.48);
  assert.equal(msg.readable, true);
  assert.equal(msg.payload, '#ffcc00');
  assert.equal(msg.topic, 'kept');
});

test('picks light text on dark red', async () => {
  const msg = await run({ payload: { r: 139, g: 0, b: 0 } });
  assert.equal(msg.textColor, '#ffffff');
  assert.equal(msg.contrast, 10.01);
});

test('reads the forms in which flows carry colors', async () => {
  for (const payload of ['orange', 'ORANGE', ' #FFA500 ', 'ffa500', 'rgb(255, 165, 0)', [255, 165, 0], { r: 255, g: 165, b: 0 }]) {
    assert.equal((await run({ payload })).background, '#ffa500', JSON.stringify(payload));
    await helper.unload();
  }
});

test('measures a single text color', async () => {
  const msg = await run({ payload: '#ffffff' }, { darkText: '#777777', lightText: '' });
  assert.equal(msg.textColor, '#777777');
  assert.equal(msg.contrast, 4.47);
  assert.equal(msg.readable, false);
});

test('uses the limit of the chosen level', async () => {
  const single = { darkText: '#777777', lightText: '' };
  assert.equal((await run({ payload: '#ffffff' }, { ...single, level: 'large' })).readable, true);
  await helper.unload();
  assert.equal((await run({ payload: '#ffffff' }, { darkText: '#595959', lightText: '', level: 'AAA' })).readable, true);
});

test('reads another message property', async () => {
  const msg = await run({ payload: 21.5, tile: { color: '#000' } }, { property: 'tile.color' });
  assert.equal(msg.textColor, '#ffffff');
  assert.equal(msg.contrast, 21);
  assert.equal(msg.payload, 21.5);
});

test('reports values that are not opaque colors', async () => {
  for (const payload of ['warm', '', 12, null, undefined, {}, [1, 2], { r: 300, g: 0, b: 0 }, { r: '1', g: 2, b: 3 }, true]) {
    assert.match((await run({ payload })).error, /is not a color/, JSON.stringify(payload));
    await helper.unload();
  }
  assert.match((await run({ payload: 'rgb(0 0 0 / 50%)' })).error, /translucent/);
});
