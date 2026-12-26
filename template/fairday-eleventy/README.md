# Fairday for Eleventy

A starter for a one-page conference, workshop day or local event website. Everything on the page comes from one file, `src/_data/event.json`.

[Demo](https://arteontools.com/embed/templates/fairday/index.html)

## What it does

- The schedule covers two rooms, and each block is as tall as its session is long.
- The browser prints only the schedule, on a single A4 or Letter page.
- The "Add to calendar" button creates the calendar file on the visitor's device.
- On the day of the event the page marks the sessions that are on now.
- Text contrast is at least 4.5:1, keyboard focus is visible and the page works without JavaScript.

## Start

```bash
npx degit OskarWiktor/arteontools/template/fairday-eleventy my-event
cd my-event
npm install
npm start
```

`npm run build` writes the finished site to `_site`.

## Your event

Edit `src/_data/event.json`.

- `starts_at` and `ends_at` need a time zone at the end, for example `+02:00`. The calendar button and the "on now" marker use them.
- `day_start` and `day_end` are full hours and set the first and last row of the schedule.
- Each item in `sessions` is one session. `room` is `"first"`, `"second"` or `"both"`. Times use a five-minute grid. Add `"is_break": true` for breaks. The build stops with a message if a time is written in the wrong way.
- Ticket links start as `#`. Replace them with the address of your ticket shop.

Portraits and the map are in `src/images`. Menu labels and buttons are in `src/index.njk`.

## Colors

Change the variables in `:root` at the top of `src/css/style.css`. You can check the new pairs with a [contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker).

## License

The starter, portraits and map are under the MIT license. The Archivo font is under the SIL Open Font License 1.1 (`src/fonts/OFL.txt`). Names, places and prices in the demo are invented. The starter was made with AI assistance and tested with Eleventy 3.2.0.
