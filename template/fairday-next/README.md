# Fairday, an event page for Next.js

A one-page site for a conference, workshop day or meetup. You write the program once, in `event.config.ts`, and the template builds the schedule, the calendar file, the social image and the event data for search engines from it.

[![Deploy with Vercel](https://vercel.com/button)](https://vercel.com/new/clone?repository-url=https%3A%2F%2Fgithub.com%2FOskarWiktor%2Farteontools%2Ftree%2Fmain%2Ftemplate%2Ffairday-next&project-name=fairday&repository-name=fairday)

[See the demo](https://arteontools.com/embed/templates/fairday-next/index.html)

![The Fairday page: a large headline, the date and a strip that shows how long each session is](https://arteontools.com/embed/templates/fairday-next/screenshot.png)

## What it does

- Draws two rooms side by side, and every session is as tall as it is long.
- Stops the build with a clear message when two sessions share a room at the same time or a session falls outside the day.
- Marks the session that is running right now, in the time zone of the venue.
- Offers an `.ics` file for calendars at `/event.ics`.
- Prints the schedule alone, on one page.
- Works on phones and with a keyboard, and the program can be read without JavaScript.

It uses the App Router, Server Components, TypeScript and plain CSS. Next.js and React are the only dependencies.

## Start

You need Node.js 22.18 or newer.

```bash
npx create-next-app@latest my-event --example https://github.com/OskarWiktor/arteontools/tree/main/template/fairday-next
cd my-event
npm run dev
```

Open http://localhost:3000 and edit `event.config.ts`. The page reloads by itself.

## Make it yours

| What | Where |
| --- | --- |
| Texts, sessions, speakers, tickets | `event.config.ts` |
| Seven colors for the whole page | `:root` in `app/globals.css` |
| Photos of speakers | `images/`, then the list in `components/Speakers.tsx` |
| Map | `images/map.svg` |
| Order of the sections | `app/page.tsx` |

The people, the shop day and the venue in the sample are made up.

## Commands

| Command | What it does |
| --- | --- |
| `npm run dev` | Starts the page for editing |
| `npm run build` | Builds the page |
| `npm test` | Checks the schedule and the calendar file |
| `npm run lint` | Checks the code |

## Other hosts

`STATIC_EXPORT=1 npm run build` puts plain files in `out/`, which any web server can host. Set `SITE_URL` to the address of the site, so that the social image gets a full address. If the page lives in a folder of a larger site, also set `BASE_PATH`, for example `/event`.

## License

The code is under the MIT license. The Archivo font is under the SIL Open Font License, see `fonts/OFL.txt`. The template was made with AI assistance by [ArteonTools](https://arteontools.com), a site with free tools for text, images and colors.
