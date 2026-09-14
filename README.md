# Arteon Tools

Free tools for images, data, units, colours and text. All the work happens in your browser, so your files stay on your own device.

**Website:** [arteontools.com](https://arteontools.com)

[English](https://arteontools.com) · [Polski](https://arteontools.com/pl) · [Deutsch](https://arteontools.com/de) · [Español](https://arteontools.com/es) · [Français](https://arteontools.com/fr) · [Português](https://arteontools.com/pt) · [Italiano](https://arteontools.com/it) · [Čeština](https://arteontools.com/cs)

## What is Arteon Tools?

Arteon Tools is a platform with free tools for everyday work on files, numbers, colours and text. You can convert a photo from your phone to JPG, turn centimetres into pixels for print, check whether the colours on your website are easy to read or build an email signature for Gmail and Outlook. Every tool is available in eight languages and works the moment you open the page.

Photos, documents and texts you put into my tools are processed by your own browser and stay on your computer. You can use every tool as many times as you want, and every feature is open to everyone from the first visit.

## Where did the idea come from?

My name is Oskar Wiktor and I run Arteon, my own company based in Poland. I design websites, e-commerce stores and graphics, and I do SEO. I use tools like these every day in my own work, and most of the ones I kept finding were painfully outdated. They load slowly, need a few clicks to do a simple conversion, show aggressive pop-up ads or simply look like they were made a decade ago - because they were. In the age of AI I find that hard to accept. We have artificial intelligence, and you get a kilometres to metres calculator that takes forever to load and needs two clicks.

The second reason is privacy. Many popular converters send your file to their server, convert it there and send it back. For a holiday photo that may be fine. For a scanned ID card, a signed contract or a company invoice it is a completely different story. That is why I built every tool so the file is processed on your device from start to finish.

What you put into a tool stays with you.

## How is it built?

Every page is generated in advance as a static page, so it opens quickly. The tools themselves run in the browser. Images are processed with the browser's own canvas, and for formats such as AVIF, HEIC and PDF I use open-source libraries that also run on your device.

The stack:

- Next.js and React
- TypeScript
- Tailwind CSS
- Vercel

The source code is private for security reasons. This repository is the public home of the project, where you can find a description, a map of the tools and a place for bug reports and ideas.

## Tools

### [Images](https://arteontools.com/images)

Here you convert photos and graphics between JPG, PNG, WebP, AVIF, HEIC, SVG, TIFF, BMP, GIF and PDF. You can also resize and crop an image or turn a logo into a favicon.

- [Format conversion](https://arteontools.com/images/format-conversion)
- [Editing & creation](https://arteontools.com/images/editing-creation)

### [Data](https://arteontools.com/data)

This category converts CSV, XML, YAML, Markdown and HTML to other formats. It also covers data size units such as KB, MB and GB, Unix time and number systems.

- [Format conversion](https://arteontools.com/data/format-conversion)
- [Data size](https://arteontools.com/data/data-size)
- [Numbers & time](https://arteontools.com/data/numbers-time)

### [Measurements](https://arteontools.com/measurements)

These converters switch length, weight and volume between metric and imperial units.

- [Length](https://arteontools.com/measurements/length)
- [Weight](https://arteontools.com/measurements/weight)
- [Volume](https://arteontools.com/measurements/volume)

### [Print & screen](https://arteontools.com/print-and-screen)

Here you turn centimetres, millimetres, inches, feet and metres into pixels at the DPI your project needs. Designers and developers will also find pt, rem, em and pica conversions.

- [Pixels & DPI](https://arteontools.com/print-and-screen/pixels-and-dpi)
- [Typographic units](https://arteontools.com/print-and-screen/typographic-units)

### [Text](https://arteontools.com/text)

This category counts words and characters, checks the length of a meta title and description and generates Lorem Ipsum.

- [Text analysis](https://arteontools.com/text/text-analysis)
- [Generators](https://arteontools.com/text/generators)

### [Colours](https://arteontools.com/colours)

Here you check colour contrast against WCAG, generate a colour palette, pull colours out of an image and convert between HEX, RGB and CMYK.

- [Palettes & contrast](https://arteontools.com/colours/palettes-contrast)
- [Colour conversion](https://arteontools.com/colours/colour-conversion)

### [Business](https://arteontools.com/business)

This category builds company materials: an email signature for Gmail and Outlook and a QR code for a website, a business card or print.

## What's next?

I add new tools all the time and publish a new batch every Tuesday. Everything is tested on my side first, and each Tuesday I release the tools that are ready.

What I am working on:

- **More advanced text tools.** I am building them right now.
- **Tools for private documents and PDF files.** Privacy matters to me enormously, and documents are exactly where it matters most. A contract, an invoice or a scanned ID card should be processed on your computer and stay there.
- **New measurement categories** and more converters in the ones that already exist.
- **Phone support for the larger tools.** The image editor, the favicon generator and the email signature generator are still built for bigger screens, and I will make them comfortable on phones too.

## Found a bug or have an idea?

Open an [issue](../../issues). Tell me which tool you used, what you did, what you expected to happen and which browser you were on. That is enough for me to reproduce the problem and fix it.

If a tool you need is missing, open an issue as well and describe what it should do. You can also write to me through the [contact page](https://arteontools.com/contact).

## About me

Arteon Tools is built by me, through my company [Arteon](https://www.arteonagency.pl), where I design websites, e-commerce stores and graphics and take care of SEO.

## About Arteon

Arteon Tools is built by [Arteon](https://www.arteonagency.pl), a studio from Poland that designs websites, e-commerce stores and graphics and takes care of SEO.
