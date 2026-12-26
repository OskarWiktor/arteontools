# Fairday for Zola

A one-page theme for a conference, workshop day or local event. Everything on the page comes from one file, `content/_index.md`.

![The opening of the page: a large headline, the date, the place and a strip with the sessions of the day](screenshot.png)

[Demo](https://arteontools.com/embed/templates/fairday/index.html)

## What it does

- The schedule covers two rooms, and each block is as tall as its session is long.
- The browser prints only the schedule, on a single A4 or Letter page.
- The "Add to calendar" button creates the calendar file on the visitor's device.
- On the day of the event the page marks the sessions that are on now.
- Text contrast is at least 4.5:1, keyboard focus is visible and the page works without JavaScript.

## Installation

Fairday needs Zola 0.23 or newer. The theme lives in the `zola-fairday` branch:

```bash
git submodule add -b zola-fairday https://github.com/OskarWiktor/arteontools themes/fairday
```

Add this line to your `zola.toml`, above any `[section]`:

```toml
theme = "fairday"
```

Then copy the example content and start the site:

```bash
cp themes/fairday/content/_index.md content/_index.md
zola serve
```

## Your event

Edit `content/_index.md`.

- `starts_at` and `ends_at` need a time zone at the end, for example `+02:00`. The calendar button and the "on now" marker use them.
- `day_start` and `day_end` are full hours and set the first and last row of the schedule.
- Each `[[extra.sessions]]` block is one session. `room` is `"first"`, `"second"` or `"both"`. Times use a five-minute grid. Add `is_break = true` for breaks.
- Ticket links start as `#`. Replace them with the address of your ticket shop.

To use your own portraits and map, put the files in `static/images/` and change the paths in the same file. The menu labels and buttons are in `templates/index.html`, which you can copy to your own `templates/` folder and edit.

## Colors

Copy `static/css/style.css` to your own `static/css/` folder and change the variables in `:root`. You can check the new pairs with a [contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker).

## License

The theme, portraits and map are under the MIT license. The Archivo font is under the SIL Open Font License 1.1 (`static/fonts/OFL.txt`). Names, places and prices in the demo are invented. The theme was made with AI assistance and tested with Zola 0.23.6.
