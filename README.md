# ArteonTools

Free tools for images, data, units, colours and text. All the work happens in your browser, so your files stay on your own device. You can also use the tools in AI assistants through a free MCP server and put them on your own website as widgets.

**Website:** [arteontools.com](https://arteontools.com)

[English](https://arteontools.com) · [Polski](https://arteontools.com/pl) · [Deutsch](https://arteontools.com/de) · [Español](https://arteontools.com/es) · [Français](https://arteontools.com/fr) · [Português](https://arteontools.com/pt) · [Italiano](https://arteontools.com/it) · [Čeština](https://arteontools.com/cs) · [العربية](https://arteontools.com/ar) · [Bahasa Indonesia](https://arteontools.com/id) · [Türkçe](https://arteontools.com/tr) · [Ελληνικά](https://arteontools.com/el) · [Українська](https://arteontools.com/uk) · [Română](https://arteontools.com/ro) · [ไทย](https://arteontools.com/th) · [日本語](https://arteontools.com/ja) · [Tiếng Việt](https://arteontools.com/vi) · [हिन्दी](https://arteontools.com/hi)

## What is ArteonTools?

ArteonTools is a platform with more than 330 free tools for everyday work on files, numbers, colours and text. You can convert a photo from your phone to JPG, edit a camera RAW file, turn centimetres into pixels for print, check whether the colours on your website are easy to read or build an email signature for Gmail and Outlook.

The site works in 18 languages. English, Polish, German, Spanish, French, Portuguese, Italian and Czech have the full catalogue. Arabic, Indonesian, Turkish, Greek, Ukrainian, Romanian, Thai, Japanese, Vietnamese and Hindi started in November 2026 with the print and screen converters and the Helios editor, and more tools follow. I write every language version separately for the people who read it, so a German page uses German examples instead of translated Polish ones.

Photos, documents and texts you put into my tools are processed by your own browser and stay on your computer. You don't need an account, and every feature is open to everyone from the first visit.

## Where did the idea come from?

My name is Oskar Wiktor and I run Arteon, my own company based in Poland. I design websites, e-commerce stores and graphics, and I do SEO. I use tools like these every day in my own work, and most of the ones I kept finding were painfully outdated. They load slowly, need a few clicks to do a simple conversion, show aggressive pop-up ads or simply look like they were made a decade ago - because they were. In the age of AI I find that hard to accept. We have artificial intelligence, and you get a kilometres to metres calculator that takes forever to load and needs two clicks.

The second reason is privacy. Many popular converters send your file to their server, convert it there and send it back. For a holiday photo that may be fine. For a scanned ID card, a signed contract or a company invoice it is a completely different story. That is why I built every tool so the file is processed on your device from start to finish.

What you put into a tool stays with you.

## How is it built?

Every page is generated in advance as a static page, so it opens quickly. The tools themselves run in the browser. The image converters use open-source libraries that also run on your device: libavif writes AVIF, libwebp writes WebP, MozJPEG writes JPG and pdf.js reads PDF files. The Helios editor opens camera RAW files with LibRaw.

You can check this yourself. Open your browser's developer tools (F12 on most computers), go to the Network tab and convert a file. The list shows no upload of your file, because the tool's code never sends it anywhere.

The stack:

- Next.js and React
- TypeScript
- Tailwind CSS
- Vercel

The source code is private for security reasons. This repository is the public home of the project, where you can find a description, a map of the tools and a place for bug reports and ideas. How I test the tools and where the figures in the tables come from is described on the [methodology page](https://arteontools.com/methodology).

## Tools

### [Images](https://arteontools.com/images)

Here you convert photos and graphics between JPG, PNG, WebP, AVIF, HEIC, SVG, TIFF, BMP, GIF and PDF, and turn images into Base64 and back. There are 62 format converters. You can also turn a logo into a favicon.

- [Format conversion](https://arteontools.com/images/format-conversion)
- [Editing & creation](https://arteontools.com/images/editing-creation)

### [Data](https://arteontools.com/data)

This category converts between CSV, JSON, XML, YAML, Markdown and HTML. It also covers data size units such as KB, MB and GB, transfer speeds such as Mbps and MB/s, Unix time, binary and hexadecimal numbers and Roman numerals.

- [Format conversion](https://arteontools.com/data/format-conversion)
- [Data size](https://arteontools.com/data/data-size)
- [Transfer speed](https://arteontools.com/data/transfer-speed)
- [Numbers & time](https://arteontools.com/data/numbers-time)

### [Measurements](https://arteontools.com/measurements)

These converters switch length, weight, volume, area, speed and pressure between metric, imperial and US units. The area converter alone knows 296 units, including old land measures such as roods and perches.

- [Length](https://arteontools.com/measurements/length)
- [Weight](https://arteontools.com/measurements/weight)
- [Volume](https://arteontools.com/measurements/volume)
- [Area](https://arteontools.com/measurements/area)
- [Speed](https://arteontools.com/measurements/speed)
- [Pressure](https://arteontools.com/measurements/pressure)

### [Print & screen](https://arteontools.com/print-and-screen)

Here you turn centimetres, millimetres, inches, feet and metres into pixels at the DPI your project needs. Designers and developers will also find pt, rem, em and pica conversions.

- [Pixels & DPI](https://arteontools.com/print-and-screen/pixels-and-dpi)
- [Typographic units](https://arteontools.com/print-and-screen/typographic-units)

### [Text](https://arteontools.com/text)

This category counts words and characters, estimates reading time, scores readability with the Flesch reading ease and the Gunning FOG index, changes letter case, checks the length of a meta title and description and generates Lorem Ipsum.

- [Text analysis](https://arteontools.com/text/text-analysis)
- [Generators](https://arteontools.com/text/generators)

### [Colours](https://arteontools.com/colours)

Here you check colour contrast against WCAG, generate a colour palette, pull colours out of an image and convert between HEX, RGB, CMYK, HSL and HSV.

- [Palettes & contrast](https://arteontools.com/colours/palettes-contrast)
- [Colour conversion](https://arteontools.com/colours/colour-conversion)

### [Business](https://arteontools.com/business)

This category builds company materials: an [email signature](https://arteontools.com/business/free-email-signature-generator) for Gmail and Outlook and a [QR code](https://arteontools.com/business/free-qr-code-generator) for a website, a business card or print.

### [Advanced](https://arteontools.com/advanced)

[Helios](https://arteontools.com/advanced/helios) is a photo and RAW editor. It opens camera RAW files such as CR3 and NEF as well as phone photos in HEIC, lets you fix the light and colour and crop the picture, and saves the result as a JPG. Your project stays in your browser's storage, so your work survives closing the tab.

## ArteonTools in your AI assistant

AI assistants handle words well, but they can slip up with arithmetic. My free MCP server lets Claude, ChatGPT, Mistral Vibe, Perplexity, Cursor, VS Code and other apps use the same code as the tools on the site.

**Server address:** `https://arteontools.com/mcp` (Streamable HTTP, no sign-in and no API key)

It offers eight tools:

- `convert_units` converts a number between about 1,200 units: length, weight, volume, area, speed, pressure, data size, transfer speed and print and screen units such as points, pixels and rem.
- `list_units` lists the units of each quantity with their names and symbols.
- `count_text` counts words, characters, sentences and paragraphs and estimates reading time.
- `check_readability` returns the Flesch reading ease, the Flesch-Kincaid grade and the Gunning FOG index.
- `check_contrast` calculates the WCAG 2.2 contrast ratio and checks AA and AAA.
- `convert_color` converts a colour between HEX, RGB, HSL, CMYK, OKLCH and more than 30 other notations.
- `convert_roman_numerals` turns Roman numerals into ordinary numbers and back.
- `search_tools` finds the right tool on arteontools.com, for example when you want to convert a file.

The assistant sends the server only the number, the units, the colour or the text from your question. The server sends back the result without saving anything and does not accept files at all. The limit is 60 requests per minute.

In Claude Code you add it with one command:

```bash
claude mcp add --transport http arteon https://arteontools.com/mcp
```

In Cursor and other apps that use an `mcpServers` file:

```json
{
  "mcpServers": {
    "arteon": {
      "url": "https://arteontools.com/mcp"
    }
  }
}
```

Step-by-step instructions for 21 apps are on the [AI assistants page](https://arteontools.com/ai-assistants). The server is listed in the Official MCP Registry as `com.arteontools/mcp`.

## Tools on your own website

You can put any tool on a blog, a shop or a company website for free. On the tool page, click **Add this tool to your website**, pick the language, theme, colour, corners, text size and border, then copy the code and paste it into a custom HTML block in WordPress, Wix, Blogger or any other site builder. The widget shows no ads. The full list of tools you can embed is on the [widgets page](https://arteontools.com/widgets).

If you would rather pick the tool from a list than paste code, there are free packages in this repository:

- **[WordPress plugin](wordpress/arteon-tools-widgets)** with an "Arteon Tools widget" block, an `[arteon_tool]` shortcode and an Elementor widget. Download [arteon-tools-widgets-1.0.0.zip](downloads/arteon-tools-widgets-1.0.0.zip) and upload it in Plugins, Add New Plugin, Upload Plugin.
- **[Drupal module](drupal/arteon_tools)** for Drupal 10.3 and 11 with an "Arteon Tools widget" block. Download [arteon_tools-1.0.0.zip](downloads/arteon_tools-1.0.0.zip), unpack it into `modules/custom`, turn it on in Extend, and place the block in Structure, Block layout.
- **[Joomla module](joomla/mod_arteontools)** for Joomla 5 and 6. Download [mod_arteontools-1.0.0.zip](downloads/mod_arteontools-1.0.0.zip), install it in System, Install, Extensions, and add it in Site Modules.
- **[Hugo module](hugo)** with an `arteontool` shortcode for Hugo 0.120 or newer. Import `github.com/OskarWiktor/arteontools/hugo` in your site configuration.
- **[Go package](arteonembed)** for your own Go programs and `html/template`. Install it with `go get github.com/OskarWiktor/arteontools/arteonembed`.
- **[Jekyll plugin](jekyll)** with an `{% arteontool %}` tag for Jekyll 3.10 and 4.
- **[fastlane plugin](fastlane-plugin-color_contrast)** that checks the color contrast of iOS and Android apps in every build. Install it with `fastlane add_plugin color_contrast`.
- **[Gradle plugin](gradle-color-contrast)** that checks the color contrast of an Android app, in the light and the dark theme, as a part of `./gradlew check`.
- **[OpenCart module](opencart)** for OpenCart 4, as a file for the extension installer.
- **[SPIP plugin](spip)** with an `<arteontools>` model for SPIP 4.4.
- **[Bludit plugin](bludit)** with an `[arteontool]` code for Bludit 3.22.
- **[CMSimple_XH plugin](cmsimple)** with a ready code for every tool, for CMSimple_XH 1.7 and 1.8.
- **[PluXml plugin](pluxml)** with an `[arteontool]` code for articles and static pages, documented in French.
- **[REDAXO addon](redaxo)** with an `[arteontool]` code for articles, documented in German.
- **[baserCMS plugin](basercms)** with a short code for pages and blog posts, documented in Japanese.
- **[Redmine plugin](redmine)** with an `arteontool` wiki macro for Redmine 6 and 7.
- **[JetBrains plugin](jetbrains)** for WebStorm, PhpStorm, IntelliJ IDEA and other editors: insert a widget, convert px and rem, check contrast.
- **[Godot addon](godot)** that finds text with too little contrast in the open scene.
- **[Arduino and PlatformIO library](platformio)** that picks a readable text color for any background on a color display.
- **[C++ library](cpp)** `libcolorcontrast` with the same functions for desktop programs, for the build2 package manager.
- **[Delphi and Free Pascal unit](pascal)** `ColorContrast.pas` with the same functions, without the VCL or the LCL.
- **[Squeak package](squeak)** `ColorContrast.st` adds contrast methods to the `Color` class in Squeak Smalltalk.
- **[Scheme library](scheme)** `(arteontools color-contrast)` with the same functions for R7RS Scheme.
- **[Bubble plugin](bubble)** with one element that shows any tool, for apps built on bubble.io.
- **[Java library](java)** for contrast, rem and print sizes, on Maven Central as `com.arteontools:designcalc`.
- **[Vaadin Flow component](vaadin)** with two color fields and the WCAG result, on Maven Central as `com.arteontools:vaadin-contrast-checker`.
- **[Kotlin Multiplatform library](kotlin)** with the same functions, on Maven Central as `com.arteontools:designcalc-kotlin`.
- **[Scala library](scala)** with the same functions for Scala 3 and 2.13, on Maven Central as `com.arteontools:designcalc-scala`.
- **[HP 48 program](hp48)** for contrast, rem and print sizes on a calculator.
- **[PostgreSQL extension](postgresql)** with SQL functions for contrast, print sizes and rem.
- **[Pale Moon extension](palemoon)** that lists text with too little contrast on the current page.
- **[Rust crate](rust)** that checks the WCAG contrast of two colors and finds the closest shade that passes.
- **[Wolfram Language function](wolfram)** that computes the WCAG contrast ratio of two colors.
- **[R package](r)** for contrast, print sizes and rem units.
- **[oEmbed API](oembed)** described in OpenAPI, for blogs and editors that turn links into widgets.
- **[Galaxy tool](galaxy)** that adds the WCAG contrast ratio to a table with colors.
- **[Vite plugin](vite-plugin-color-contrast)**, **[gulp plugin](gulp-color-contrast)** and **[Gatsby plugin](gatsby-plugin-color-contrast)** that stop a build when the color variables in your CSS are too hard to read.
- **[Storybook addon](storybook-addon-color-contrast)** that shows the contrast of your design system colors next to every story.
- **[Sanity plugin](sanity-plugin-color-contrast)** with a field for a text and a background color that tells editors whether people can read the pair.
- **[Node-RED node](node-red-text-contrast)** that picks the readable text color for a changing background, for dashboards and status tiles.
- **[Joplin plugin](joplin-plugin-long-sentences)** that lists the long sentences of a note and takes you to each one.
- **[NodeBB plugin](nodebb-plugin-arteontools)** that adds a calculator widget to a forum, in the language of each member.
- **[Fairday event page](template/fairday-next)**, a Next.js template for a conference or a workshop day, also as [plain HTML](template/fairday) and for [Eleventy](template/fairday-eleventy).
- **[Dagger module](dagger/color-contrast)** that runs the same check of CSS color variables in a container.
- **[Tekton task](tekton)** that fails a CI pipeline when text and background colors have too little contrast.
- **[Command line tool](wasmer)** for contrast, print sizes and rem, which runs on Wasmer.
- **[openSUSE spec file](opensuse)** and **[SlackBuild](slackbuilds)** for the same command line tool.
- **[n8n workflow template](n8n)** that checks which brand color pairs are readable.
- **[Penpot plugin](penpot/print-size)** that creates boards in real paper sizes and shows how large the selected layers print.
- **[Piwigo plugin](piwigo)** that shows the print size, aspect ratio and megapixels of each photo.
- **[Vim plugin](vim)** for Vim and Neovim: convert px and rem, check contrast, insert a widget.
- **[LibreOffice Calc extension](libreoffice)** with six functions for pixels, print sizes and colour contrast.
- **[LaTeX package](latex/contrastcheck)** that checks the contrast of text and background colours.
- **[Haxe library](haxe)** that builds the widget HTML for the JavaScript, PHP, Python and Neko targets.
- **[Anki deck](anki)** with paper sizes, envelopes, points, picas and pixels for print.
- **[Racket package](racket)** that returns widgets as X-expressions or HTML.
- **[D library](d)** for DUB, with the same options as the Go and Haxe packages.
- **[SWI-Prolog pack](prolog/pack)** with a predicate and a grammar rule for `html_write`.
- **[GNU Octave package](octave)** with functions for colour contrast, print sizes in pixels and rem.
- **[Swift package](swift)** with the same calculations for apps on Apple platforms and Linux.
- **[Julia package](julia)** with the same calculations for scripts and notebooks.
- **[Ada crate](ada)** for Alire with the same calculations.

They have the same settings as the code on the tool page. The link to ArteonTools under the widget is off until you turn it on.

## What's next?

I add new tools and languages based on messages from people who use them and on what I need in my own client work. Everything is tested on my side first, and each update is described on the [news page](https://arteontools.com/news). On the [blog](https://arteontools.com/blog) I write guides, starting with photos and RAW files.

What I am working on:

- **More tools in the ten newest languages,** so that every language has the full catalogue.
- **More tools in the MCP server,** including the more advanced ones.
- **Tools for private documents and PDF files.** Privacy matters to me enormously, and documents are exactly where it matters most. A contract, an invoice or a scanned ID card should be processed on your computer and stay there.

## Found a bug or have an idea?

Open an [issue](../../issues). Tell me which tool you used, what you did, what you expected to happen and which browser you were on. That is enough for me to reproduce the problem and fix it.

If a tool you need is missing, open an issue as well and describe what it should do. You can also write to me through the [contact page](https://arteontools.com/contact) or at contact@arteontools.com.

## About Arteon

ArteonTools is built by me, through my company [Arteon](https://www.arteonagency.pl), a studio from Poland that designs websites, e-commerce stores and graphics and takes care of SEO. More about the company and who is responsible for the tools is on the [about page](https://arteontools.com/about).
