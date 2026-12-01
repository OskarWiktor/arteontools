/*
 * Editor part of the "Arteon Tools widget" block. Written without JSX and
 * without a build step, so the plugin ships exactly the code that runs.
 * The front end is rendered in PHP (includes/render.php).
 */
(function (wp) {
  var el = wp.element.createElement;
  var __ = wp.i18n.__;
  var sprintf = wp.i18n.sprintf;
  var be = wp.blockEditor;
  var c = wp.components;
  var data = window.arteonToolsWidgets || {
    catalog: { locales: {} },
    siteLang: 'en',
  };
  var catalog = data.catalog;

  var LANG_NAMES = {
    pl: 'Polski',
    en: 'English',
    de: 'Deutsch',
    es: 'Español',
    fr: 'Français',
    pt: 'Português',
    it: 'Italiano',
    cs: 'Čeština',
    ar: 'العربية',
    id: 'Bahasa Indonesia',
    tr: 'Türkçe',
    el: 'Ελληνικά',
    uk: 'Українська',
    ro: 'Română',
    th: 'ไทย',
    ja: '日本語',
    vi: 'Tiếng Việt',
    hi: 'हिन्दी',
  };
  var PRESET_COLORS = [
    'default',
    'blue',
    'violet',
    'red',
    'orange',
    'pink',
    'graphite',
  ];

  function findTool(slug, lang) {
    var locale = catalog.locales[lang];
    if (!locale) return null;
    for (var i = 0; i < locale.tools.length; i++) {
      if (locale.tools[i][0] === slug) return locale.tools[i];
    }
    return null;
  }

  var toolOptionsCache = null;

  /*
   * Every tool once, named in the site language when the tool has it, then
   * in English, so the list stays readable whatever language a widget uses.
   */
  function allToolOptions() {
    if (toolOptionsCache) return toolOptionsCache;
    var order = [data.siteLang, 'en'].concat(Object.keys(catalog.locales));
    var labels = {};
    for (var i = order.length - 1; i >= 0; i--) {
      var locale = catalog.locales[order[i]];
      if (!locale) continue;
      for (var j = 0; j < locale.tools.length; j++) {
        labels[locale.tools[j][0]] = locale.tools[j][1];
      }
    }
    toolOptionsCache = Object.keys(labels)
      .map(function (slug) {
        return { value: slug, label: labels[slug] };
      })
      .sort(function (x, y) {
        return x.label.localeCompare(y.label);
      });
    return toolOptionsCache;
  }

  function langsWithTool(slug) {
    return Object.keys(catalog.locales).filter(function (lang) {
      return !!findTool(slug, lang);
    });
  }

  /* Same order as arteon_tools_widgets_resolve_lang() in PHP. */
  function resolveLang(slug, lang) {
    var candidates = [lang, data.siteLang, 'en'].concat(
      Object.keys(catalog.locales),
    );
    for (var i = 0; i < candidates.length; i++) {
      if (candidates[i] && findTool(slug, candidates[i])) return candidates[i];
    }
    return null;
  }

  function frameSrc(lang, a) {
    var query = [];
    if (a.theme !== 'light') query.push('theme=' + a.theme);
    if (a.color !== 'default') query.push('color=' + a.color.replace('#', ''));
    if (a.corners !== 'rounded') query.push('corners=' + a.corners);
    if (a.text !== 'normal') query.push('text=' + a.text);
    var src = catalog.origin + '/embed/' + lang + '/' + a.tool;
    return query.length ? src + '?' + query.join('&') : src;
  }

  /* Same rules as arteon_tools_widgets_frame_style() in PHP. */
  function frameStyle(a) {
    var style = {
      display: 'block',
      width: '100%',
      height: a.height + 'px',
      border: 0,
    };
    if (a.frame === 'line') {
      style.border = '1px solid #c9ccc2';
      style.borderRadius = a.corners === 'square' ? 0 : '12px';
    }
    return style;
  }

  function isHex(value) {
    return /^#?[0-9a-f]{6}$/i.test(value);
  }

  function Edit(props) {
    var a = props.attributes;
    var set = props.setAttributes;
    var blockProps = be.useBlockProps();
    var lang = resolveLang(a.tool, a.lang);
    var tool = lang ? findTool(a.tool, lang) : null;
    var toolOptions = allToolOptions();
    var isCustomColor = PRESET_COLORS.indexOf(a.color) === -1;

    var langOptions = [
      { value: '', label: __('Same as the site', 'arteon-tools-widgets') },
    ].concat(
      langsWithTool(a.tool).map(function (code) {
        return { value: code, label: LANG_NAMES[code] || code };
      }),
    );

    var inspector = el(
      be.InspectorControls,
      null,
      el(
        c.PanelBody,
        { title: __('Tool', 'arteon-tools-widgets') },
        el(c.ComboboxControl, {
          label: __('Tool', 'arteon-tools-widgets'),
          value: a.tool,
          options: toolOptions,
          onChange: function (value) {
            if (value) set({ tool: value });
          },
        }),
        el(c.SelectControl, {
          label: __('Language', 'arteon-tools-widgets'),
          value: a.lang,
          options: langOptions,
          onChange: function (value) {
            set({ lang: value });
          },
        }),
      ),
      el(
        c.PanelBody,
        { title: __('Appearance', 'arteon-tools-widgets') },
        el(c.SelectControl, {
          label: __('Theme', 'arteon-tools-widgets'),
          value: a.theme,
          options: [
            { value: 'light', label: __('Light', 'arteon-tools-widgets') },
            { value: 'dark', label: __('Dark', 'arteon-tools-widgets') },
            {
              value: 'auto',
              label: __('Match system', 'arteon-tools-widgets'),
            },
          ],
          onChange: function (value) {
            set({ theme: value });
          },
        }),
        el(c.SelectControl, {
          label: __('Widget color', 'arteon-tools-widgets'),
          value: isCustomColor ? 'custom' : a.color,
          options: [
            { value: 'default', label: __('Default', 'arteon-tools-widgets') },
            { value: 'blue', label: __('Blue', 'arteon-tools-widgets') },
            { value: 'violet', label: __('Violet', 'arteon-tools-widgets') },
            { value: 'red', label: __('Red', 'arteon-tools-widgets') },
            { value: 'orange', label: __('Orange', 'arteon-tools-widgets') },
            { value: 'pink', label: __('Pink', 'arteon-tools-widgets') },
            {
              value: 'graphite',
              label: __('Graphite', 'arteon-tools-widgets'),
            },
            {
              value: 'custom',
              label: __('Custom color', 'arteon-tools-widgets'),
            },
          ],
          onChange: function (value) {
            set({ color: value === 'custom' ? '#1d4ed8' : value });
          },
        }),
        isCustomColor &&
          el(c.ColorPicker, {
            color: isHex(a.color) ? a.color : '#1d4ed8',
            enableAlpha: false,
            onChange: function (value) {
              var hex = String(value).slice(0, 7).toLowerCase();
              if (isHex(hex)) set({ color: hex });
            },
          }),
        el(c.SelectControl, {
          label: __('Corners', 'arteon-tools-widgets'),
          value: a.corners,
          options: [
            { value: 'rounded', label: __('Rounded', 'arteon-tools-widgets') },
            { value: 'square', label: __('Square', 'arteon-tools-widgets') },
          ],
          onChange: function (value) {
            set({ corners: value });
          },
        }),
        el(c.SelectControl, {
          label: __('Text size', 'arteon-tools-widgets'),
          value: a.text,
          options: [
            { value: 'normal', label: __('Standard', 'arteon-tools-widgets') },
            { value: 'large', label: __('Larger', 'arteon-tools-widgets') },
          ],
          onChange: function (value) {
            set({ text: value });
          },
        }),
        el(c.SelectControl, {
          label: __('Border', 'arteon-tools-widgets'),
          value: a.frame,
          options: [
            { value: 'none', label: __('No border', 'arteon-tools-widgets') },
            { value: 'line', label: __('Thin line', 'arteon-tools-widgets') },
          ],
          onChange: function (value) {
            set({ frame: value });
          },
        }),
        el(c.RangeControl, {
          label: __('Starting height (px)', 'arteon-tools-widgets'),
          help: __(
            'On the published page the height adjusts to the tool by itself.',
            'arteon-tools-widgets',
          ),
          value: a.height,
          min: 200,
          max: 3000,
          onChange: function (value) {
            set({ height: value || 640 });
          },
        }),
      ),
      !data.showCredit &&
        el(
          c.PanelBody,
          {
            title: __('Link under the widget', 'arteon-tools-widgets'),
            initialOpen: false,
          },
          el(
            'p',
            null,
            __(
              'The link to Arteon Tools under widgets is off. You can turn it on in the plugin settings.',
              'arteon-tools-widgets',
            ),
          ),
          el(
            c.ExternalLink,
            { href: data.settingsUrl },
            __('Open settings', 'arteon-tools-widgets'),
          ),
        ),
    );

    var preview = tool
      ? el(
          'div',
          { style: { position: 'relative' } },
          el('iframe', {
            src: frameSrc(lang, a),
            title: tool[1],
            loading: 'lazy',
            style: frameStyle(a),
          }),
          /* Lets a click select the block; once selected, the tool can be used. */
          !props.isSelected &&
            el('div', { style: { position: 'absolute', inset: 0 } }),
        )
      : el(
          c.Placeholder,
          {
            icon: 'calculator',
            label: __('Arteon Tools widget', 'arteon-tools-widgets'),
          },
          sprintf(
            /* translators: %s: tool slug. */
            __(
              'The tool "%s" does not exist. Pick another one in the block settings.',
              'arteon-tools-widgets',
            ),
            a.tool,
          ),
        );

    return el('div', blockProps, inspector, preview);
  }

  wp.blocks.registerBlockType('arteon-tools/widget', {
    edit: Edit,
    save: function () {
      return null;
    },
  });
})(window.wp);
