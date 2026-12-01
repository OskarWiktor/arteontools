# Arteon Tools Widget

Adds a block with one of more than 300 free tools from
[Arteon Tools](https://arteontools.com): unit converters (centimeters to
pixels, px to rem, bar to psi and many more), a color contrast checker, a word
and character counter and other everyday tools. The block is available in 18
languages and follows the site language by default.

## Requirements

Drupal 10.3 or newer. The module has no other dependencies.

## Installation

Install it as you would normally install a contributed Drupal module. For
further information, see
[Installing Drupal Modules](https://www.drupal.org/docs/extending-drupal/installing-drupal-modules).

## Configuration

1. Go to Structure, Block layout and click Place block next to a region.
2. Pick "Arteon Tools widget".
3. Choose the tool, the language, the theme (light, dark or matching the
   system), one of seven colors or your own color, rounded or square corners,
   the text size, the border and the starting height.
4. Save the block. On the page the widget adjusts its height to the tool by
   itself.

"Link under the widget" adds a line such as "This tool is provided by Arteon
Tools" with a link to the tool page. It is off until you turn it on.

## External service

The tool runs in an iframe loaded from arteontools.com. When a visitor opens a
page with the block, their browser connects to arteontools.com, which receives
the visitor's IP address, browser details and the address of your page, as
with any embedded content. Everything typed into the tool is processed in the
visitor's browser. See the [terms of service](https://arteontools.com/terms-of-service)
and the [privacy policy](https://arteontools.com/privacy-policy).

## Maintainers

- Arteon, contact@arteontools.com
