=== Arteon Tools Widgets ===
Contributors: arteon
Tags: converter, calculator, unit converter, contrast checker, elementor
Requires at least: 6.3
Tested up to: 7.1
Requires PHP: 7.4
Stable tag: 1.0.0
License: GPLv2 or later
License URI: https://www.gnu.org/licenses/gpl-2.0.html

Add free unit converters, calculators and design tools from Arteon Tools to your posts and pages with a block, an Elementor widget or a shortcode.

== Description ==

Arteon Tools Widgets puts a working tool from [Arteon Tools](https://arteontools.com) inside your post or page. Your readers convert units, check color contrast or count words without leaving your site.

You can choose from more than 300 tools, among them:

* unit converters for length, weight, volume, pressure, speed and cooking measures,
* px to rem, cm to px and other converters for web and print design,
* a color contrast checker and color converters,
* a word counter, a reading time calculator and a meta title length checker,
* a QR code generator and an email signature generator.

Each tool is available in up to 18 languages: English, Polish, German, Spanish, French, Portuguese, Italian, Czech, Arabic, Indonesian, Turkish, Greek, Ukrainian, Romanian, Thai, Japanese, Vietnamese and Hindi. By default the widget uses the language of your site when the tool exists in it.

You can match the widget to your site: pick a light or dark theme or follow the visitor's system setting, choose one of seven colors or your own, square or rounded corners, standard or larger text and an optional thin border. The widget adjusts its height to the tool, so there is no scroll bar inside it.

The widgets show no ads and need no account or API key.

= Elementor =

If you build pages with Elementor, search for "Arteon Tools widget" in the Elementor panel. It has the same tool, language and appearance settings as the block.

= Shortcode =

`[arteon_tool tool="px-to-rem"]`

Optional attributes:

* `lang`: a language code such as `de` or `ja`. Leave it out to use the site language.
* `theme`: `light`, `dark` or `auto`.
* `color`: `default`, `blue`, `violet`, `red`, `orange`, `pink`, `graphite` or a hex color such as `1d4ed8`.
* `corners`: `rounded` or `square`.
* `text`: `normal` or `large`.
* `frame`: `none` or `line`.
* `height`: the starting height in pixels, from 200 to 3000.

The tool name is the last part of the widget address on [arteontools.com/widgets](https://arteontools.com/widgets), for example `contrast-checker`, `cm-to-px-dpi` or `word-counter`.

= Link under the widget =

The plugin adds no links to your site unless you allow it. In Settings > Arteon Tools Widgets you can turn on a short line such as "This tool is provided by Arteon Tools" under every widget.

== External services ==

This plugin shows tools hosted on arteontools.com, a service run by Arteon. Without this service the plugin has nothing to display.

When a visitor opens a page with a widget, the visitor's browser loads the tool from https://arteontools.com/embed/ in a frame. As with any web page, arteontools.com receives the visitor's IP address, browser user agent and the address of the page that contains the widget. The tool pages use Vercel Web Analytics, which counts page views without cookies. Everything the visitor types or uploads into a tool is processed in the visitor's browser and is not sent to arteontools.com.

The block editor also loads the same tools to show you a preview while you edit.

* Terms of service: https://arteontools.com/terms-of-service
* Privacy policy: https://arteontools.com/privacy-policy

== Installation ==

1. Install the plugin from the Plugins screen and activate it.
2. In the block editor, add the "Arteon Tools widget" block and pick a tool in the block settings. In Elementor, drag the "Arteon Tools widget" onto the page. In the classic editor, use the `[arteon_tool]` shortcode.

== Frequently Asked Questions ==

= Does the widget slow down my page? =

The frame loads lazily, so the browser fetches the tool only when the visitor scrolls near it.

= Can I use a tool in a language other than my site's? =

Yes. Pick the language in the block settings or add the `lang` attribute to the shortcode. If the tool does not exist in that language, the widget uses your site language or English.

= Is it free? =

Yes. The plugin and the tools are free, with no ads inside the widget.

== Screenshots ==

1. A unit converter in a post.
2. Block settings with the tool, language and appearance options.
3. The widget in Elementor.

== Changelog ==

= 1.0.0 =
* First release: block, Elementor widget, shortcode, 18 languages, appearance options and an optional link under widgets.
