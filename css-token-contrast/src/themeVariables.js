import postcss from 'postcss';

const ROOT_SELECTORS = new Set([':root', 'html', ':host', '*']);
const DARK_MEDIA = '(prefers-color-scheme:dark)';

function normalizeSelector(selector) {
  return selector.replace(/["']/g, '').replace(/\s+/g, ' ').trim();
}

function isDarkMedia(params) {
  return params.toLowerCase().replace(/\s+/g, '') === DARK_MEDIA;
}

/** Selectors that switch a theme on, also when they are written together with the root: ".dark", ":root.dark", "html.dark". */
function themeSelectorVariants(selector) {
  const theme = normalizeSelector(selector);
  return new Set([theme, `:root${theme}`, `html${theme}`]);
}

/** Describes where a declaration lives, or returns null when it depends on a condition the plugin does not follow. */
function readContext(declaration) {
  const context = { selectors: null, dark: false };
  for (let node = declaration.parent; node && node.type !== 'root'; node = node.parent) {
    if (node.type === 'rule') {
      if (context.selectors && !isOnlyNesting(context.selectors)) return null;
      context.selectors = node.selectors.map(normalizeSelector);
      continue;
    }
    if (node.name === 'layer') continue;
    if (node.name === 'theme') {
      context.selectors = [':root'];
      continue;
    }
    if (node.name === 'media' && isDarkMedia(node.params)) {
      context.dark = true;
      continue;
    }
    return null;
  }
  return context.selectors && context;
}

/** ":root:not([data-theme=light])" in a dark media query is the root of a page that lets people override the system theme. */
function withoutNot(selector) {
  return selector.replace(/:not\([^)]*\)$/, '');
}

function isOnlyNesting(selectors) {
  return selectors.length === 1 && selectors[0] === '&';
}

/**
 * Collects custom properties from CSS sources.
 * Returns the variables of every theme by name. A theme inherits the variables it does not change.
 */
export function readThemes(sources, themeSelectors) {
  const base = new Map();
  const systemDark = new Map();
  const named = new Map(
    Object.entries(themeSelectors).map(([name, selector]) => [
      name,
      { selectors: themeSelectorVariants(selector), variables: new Map() },
    ]),
  );

  for (const { css, file } of sources) {
    postcss.parse(css, { from: file }).walkDecls(/^--/, (declaration) => {
      const context = readContext(declaration);
      if (!context) return;

      const isRoot = context.selectors.some((selector) =>
        ROOT_SELECTORS.has(context.dark ? withoutNot(selector) : selector),
      );
      if (isRoot) (context.dark ? systemDark : base).set(declaration.prop, declaration.value);
      if (context.dark) return;

      for (const theme of named.values()) {
        if (context.selectors.some((selector) => theme.selectors.has(selector))) {
          theme.variables.set(declaration.prop, declaration.value);
        }
      }
    });
  }

  const themes = new Map([['light', base]]);
  const usesLightDark = [...base.values()].some((value) => /\blight-dark\(/i.test(value));
  if (systemDark.size > 0 || (usesLightDark && !named.has('dark'))) {
    themes.set('dark', new Map([...base, ...systemDark]));
  }
  for (const [name, theme] of named) {
    if (theme.variables.size === 0) {
      throw new Error(`No custom properties found for the theme "${name}" (${themeSelectors[name]}).`);
    }
    const inherited = name === 'dark' ? [...base, ...systemDark] : base;
    themes.set(name, new Map([...inherited, ...theme.variables]));
  }
  return themes;
}
