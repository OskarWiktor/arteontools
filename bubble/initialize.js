function(instance, context) {
  var ORIGIN = 'https://arteontools.com';

  // Tools that a language does not have yet. The element shows them in English.
  var MISSING = {
    'pl': 'avif-to-gif avif-to-tiff barrels-to-gallons base64-to-image bmp-to-gif cl-to-oz csv-to-json cups-to-gallons cups-to-liters cups-to-oz cups-to-pints dl-to-ml em-to-rem feet-to-px-dpi feet-to-yards furlongs-to-miles gallons-to-barrels gallons-to-cups gallons-to-ml gallons-to-pints gallons-to-quarts gbps-to-tbps gif-to-avif heic-to-avif heic-to-tiff html-to-markdown image-to-base64 inches-to-pt inches-to-px-dpi json-to-csv json-to-xml json-to-yaml km-to-yards lbs-to-oz lbs-to-stones lbs-to-tons liters-to-cups markdown-to-html meters-to-px-dpi mg-to-oz miles-to-furlongs miles-to-yards ml-to-dl ml-to-gallons ml-to-quarts mm-to-yards oz-to-cl oz-to-cups oz-to-lbs oz-to-mg oz-to-tons pbps-to-tbps pica-to-px-dpi pints-to-cups pints-to-gallons pints-to-quarts pt-to-inches px-to-feet-dpi px-to-inches-dpi px-to-meters-dpi px-to-pica-dpi quarts-to-gallons quarts-to-ml quarts-to-pints rem-to-em stones-to-lbs svg-to-avif svg-to-gif svg-to-tiff tbps-to-gbps tbps-to-pbps tiff-to-avif tons-to-lbs tons-to-oz xml-to-json yaml-to-json yards-to-feet yards-to-km yards-to-miles yards-to-mm',
    'de': 'atm-to-psi avif-to-gif avif-to-tiff barrels-to-gallons base64-to-image bmp-to-gif bmp-to-pdf csv-to-json cups-to-gallons cups-to-oz cups-to-pints em-to-rem feet-to-px-dpi feet-to-yards fog-readability furlongs-to-miles gallons-to-barrels gallons-to-cups gallons-to-ml gallons-to-pints gallons-to-quarts gbps-to-tbps gif-to-avif heic-to-avif html-to-markdown image-to-base64 inches-to-yards json-to-csv json-to-xml json-to-yaml lbs-to-stones markdown-to-html mg-to-oz miles-to-furlongs ml-to-gallons mm-to-yards oz-to-cups oz-to-mg pbps-to-tbps pdf-to-webp pica-to-px-dpi pints-to-cups pints-to-gallons psi-to-atm px-to-feet-dpi px-to-pica-dpi quarts-to-gallons rem-to-em stones-to-lbs svg-to-tiff tbps-to-gbps tbps-to-pbps tiff-to-avif webp-to-pdf xml-to-json yaml-to-json yards-to-feet yards-to-inches yards-to-mm',
    'es': 'au-to-km avif-to-gif csv-to-json em-to-rem gbps-to-tbps gif-to-avif heic-to-avif html-to-markdown inches-to-pt json-to-csv json-to-xml json-to-yaml kg-to-mcg km-to-au lbs-to-stones markdown-to-html mcg-to-kg pbps-to-tbps pica-to-px-dpi pt-to-inches px-to-pica-dpi rem-to-em stones-to-lbs svg-to-avif svg-to-gif tbps-to-gbps tbps-to-pbps xml-to-json yaml-to-json',
    'fr': 'barrels-to-gallons bmp-to-gif bmp-to-tiff cmyk-to-hex csv-to-json em-to-rem feet-to-px-dpi furlongs-to-miles g-to-mcg gallons-to-barrels gallons-to-pints gbps-to-tbps gif-to-jpg heic-to-avif hex-to-cmyk hsl-to-rgb hsv-to-rgb html-to-markdown inches-to-pt jpg-to-gif json-to-csv json-to-xml json-to-yaml lbs-to-stones markdown-to-html mcg-to-g meters-to-px-dpi mg-to-oz miles-to-furlongs mm-to-yards oz-to-mg pbps-to-tbps pica-to-px-dpi pints-to-gallons pints-to-quarts pt-to-inches px-to-feet-dpi px-to-meters-dpi px-to-pica-dpi quarts-to-pints rem-to-em rgb-to-hsl rgb-to-hsv stones-to-lbs svg-to-avif svg-to-gif svg-to-tiff tb-to-tib tbps-to-gbps tbps-to-pbps tib-to-tb tiff-to-bmp xml-to-json yaml-to-json yards-to-mm',
    'pt': 'avif-to-tiff barrels-to-gallons barrels-to-liters bmp-to-webp cl-to-oz csv-to-json cups-to-gallons cups-to-liters cups-to-ml cups-to-oz cups-to-pints dl-to-ml em-to-rem feet-to-px-dpi feet-to-yards fog-readability furlongs-to-miles gallons-to-barrels gallons-to-cups gallons-to-ml gallons-to-pints gallons-to-quarts gbps-to-tbps heic-to-avif html-to-markdown inches-to-pt inches-to-px-dpi inches-to-yards json-to-csv json-to-xml json-to-yaml lbs-to-oz lbs-to-stones liters-to-barrels liters-to-cups liters-to-pints liters-to-quarts markdown-to-html mg-to-oz miles-to-furlongs ml-to-cups ml-to-dl ml-to-gallons ml-to-quarts mm-to-yards oz-to-cl oz-to-cups oz-to-lbs oz-to-mg oz-to-tons pbps-to-tbps pica-to-px-dpi pints-to-cups pints-to-gallons pints-to-liters pt-to-inches px-to-feet-dpi px-to-inches-dpi px-to-pica-dpi quarts-to-gallons quarts-to-liters quarts-to-ml rem-to-em stones-to-lbs svg-to-avif tbps-to-gbps tbps-to-pbps tiff-to-avif tiff-to-webp tons-to-oz webp-to-bmp webp-to-tiff xml-to-json yaml-to-json yards-to-feet yards-to-inches yards-to-mm',
    'it': 'au-to-km avif-to-tiff barrels-to-gallons bmp-to-gif bmp-to-webp csv-to-json cups-to-gallons cups-to-pints dm-to-km em-to-rem feet-to-miles feet-to-px-dpi feet-to-yards furlongs-to-miles gallons-to-barrels gallons-to-cups gallons-to-pints gallons-to-quarts gb-to-gib gbps-to-tbps gib-to-gb heic-to-avif heic-to-tiff html-to-markdown inches-to-pt inches-to-yards json-to-csv json-to-xml json-to-yaml kg-to-mcg km-to-au km-to-dm km-to-yards lbs-to-stones markdown-to-html mcg-to-kg mg-to-oz miles-to-feet miles-to-furlongs miles-to-yards ml-to-quarts mm-to-nm mm-to-yards nm-to-mm oz-to-mg pbps-to-tbps pica-to-px-dpi pints-to-cups pints-to-gallons pints-to-quarts pt-to-inches px-to-feet-dpi px-to-pica-dpi quarts-to-gallons quarts-to-ml quarts-to-pints rem-to-em stones-to-lbs svg-to-avif svg-to-gif tbps-to-gbps tbps-to-pbps tiff-to-avif webp-to-bmp xml-to-json yaml-to-json yards-to-feet yards-to-inches yards-to-km yards-to-miles yards-to-mm',
    'cs': 'avif-to-bmp avif-to-gif avif-to-tiff barrels-to-gallons barrels-to-liters base64-to-image bmp-to-avif bmp-to-gif bmp-to-tiff bmp-to-webp cl-to-oz csv-to-json cups-to-gallons cups-to-liters cups-to-oz cups-to-pints dl-to-liters em-to-rem feet-to-px-dpi feet-to-yards fog-readability furlongs-to-miles gallons-to-barrels gallons-to-cups gallons-to-ml gallons-to-pints gallons-to-quarts gbps-to-tbps gif-to-avif heic-to-avif heic-to-tiff heic-to-webp html-to-markdown image-to-base64 inches-to-pt inches-to-px-dpi inches-to-yards json-to-csv json-to-xml json-to-yaml kg-to-mcg lbs-to-oz lbs-to-stones lbs-to-tons liters-to-barrels liters-to-cups liters-to-dl liters-to-quarts markdown-to-html mcg-to-kg meters-to-px-dpi mg-to-oz miles-to-furlongs miles-to-yards ml-to-gallons ml-to-quarts mm-to-yards oz-to-cl oz-to-cups oz-to-lbs oz-to-mg oz-to-tons pbps-to-tbps pica-to-px-dpi pints-to-cups pints-to-gallons pints-to-quarts pt-to-inches pt-to-px px-to-feet-dpi px-to-inches-dpi px-to-meters-dpi px-to-pica-dpi px-to-pt quarts-to-gallons quarts-to-liters quarts-to-ml quarts-to-pints rem-to-em stones-to-lbs svg-to-avif svg-to-gif svg-to-tiff svg-to-webp tbps-to-gbps tbps-to-pbps tbsp-to-tsp tiff-to-avif tiff-to-bmp tiff-to-webp tons-to-lbs tons-to-oz tsp-to-tbsp webp-to-bmp webp-to-tiff xml-to-json yaml-to-json yards-to-feet yards-to-inches yards-to-miles yards-to-mm'
  };
  // In these languages only the listed tools are available, besides the COMMON ones.
  var COMMON = 'cm-to-px-dpi inches-to-px-dpi mm-to-px-dpi pixel-units-converter pt-to-px px-to-cm-dpi px-to-inches-dpi px-to-mm-dpi px-to-pt px-to-rem rem-to-px typography-units-converter';
  var AVAILABLE = {
    'ar': 'meters-to-px-dpi px-to-meters-dpi',
    'id': 'meters-to-px-dpi px-to-meters-dpi',
    'tr': '',
    'el': 'em-to-px px-to-em',
    'uk': '',
    'ro': 'em-to-px px-to-em',
    'th': 'meters-to-px-dpi px-to-meters-dpi',
    'ja': '',
    'vi': 'meters-to-px-dpi px-to-meters-dpi',
    'hi': ''
  };

  function has(list, slug) {
    return (' ' + list + ' ').indexOf(' ' + slug + ' ') !== -1;
  }

  function isAvailable(language, slug) {
    if (AVAILABLE[language] !== undefined) {
      return has(COMMON, slug) || has(AVAILABLE[language], slug);
    }
    return language === 'en' || (MISSING[language] !== undefined && !has(MISSING[language], slug));
  }

  // Accepts "px-to-rem", "PX to REM" and an address copied from arteontools.com/widgets.
  function toSlug(text) {
    var name = String(text || '').trim().toLowerCase();
    var address = name.match(/arteontools\.com\/embed\/[a-z]{2}\/([a-z0-9-]+)/);
    return (address ? address[1] : name).replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '');
  }

  // Bubble gives colors as rgba(29,78,216,1), the tool needs 1d4ed8.
  function toHex(color) {
    var text = String(color || '').trim();
    var hex = text.match(/^#?([0-9a-f]{6})$/i);
    if (hex) return hex[1].toLowerCase();
    var rgb = text.match(/^rgba?\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})/);
    if (!rgb) return '';
    return rgb.slice(1).map(function (channel) {
      return ('0' + Math.min(255, Number(channel)).toString(16)).slice(-2);
    }).join('');
  }

  instance.data.address = function (properties) {
    var slug = toSlug(properties.other_tool) || toSlug(properties.tool) || 'px-to-rem';
    var language = String(properties.language || 'en').slice(0, 2).toLowerCase();
    if (!isAvailable(language, slug)) language = 'en';

    var query = [];
    var color = toHex(properties.color);
    if (color) query.push('color=' + color);
    if (properties.theme === 'dark' || properties.theme === 'auto') query.push('theme=' + properties.theme);
    if (properties.corners === 'square') query.push('corners=square');
    if (properties.text_size === 'large') query.push('text=large');

    return ORIGIN + '/embed/' + language + '/' + slug + (query.length ? '?' + query.join('&') : '');
  };

  var frame = document.createElement('iframe');
  frame.title = 'ArteonTools';
  frame.loading = 'lazy';
  frame.allow = 'clipboard-write';
  frame.style.cssText = 'display:block;width:100%;height:640px;border:0';
  instance.canvas.append(frame);

  // Bubble limits an element with a fixed height, which would cut the tool off.
  instance.data.fit = function () {
    var height = instance.data.height;
    if (!height) return;
    frame.style.height = height + 'px';
    instance.canvas.css({ height: height + 'px', 'min-height': height + 'px', 'max-height': 'none' });
  };

  // The tool reports its own height, so nothing scrolls inside the frame.
  window.addEventListener('message', function (event) {
    if (event.origin !== ORIGIN || event.source !== frame.contentWindow) return;
    var data = event.data;
    if (!data || data.type !== 'arteon-embed-height') return;
    var height = Math.ceil(Number(data.height));
    if (!(height > 0 && height < 20000)) return;
    instance.data.height = height;
    instance.data.fit();
    instance.publishState('height', height);
  });

  instance.data.frame = frame;
}
