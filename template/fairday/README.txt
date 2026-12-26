FAIRDAY 1.0.0
A one-page HTML template for a conference, workshop day or local event.
Made by ArteonTools, https://arteontools.com/

START
Open index.html in a browser. There is nothing to install or build.

CHANGE THE DATE AND PLACE
Edit data-event, data-start, data-end and data-place on the <body> tag. The calendar
file and the "on now" marker use them. Keep the time zone at the end of each date,
for example +02:00. Then change the same date in the visible text.

CHANGE THE SCHEDULE
Each session is one <li> in the list with the class "plan".
  in-a       main hall
  in-b       studio
  in-both    both rooms, for shared sessions and breaks
  --from     start, in five-minute steps after 09:00 (09:30 is 6)
  --long     length in five-minute steps (45 minutes is 9)
  data-from, data-minutes    the same two values in minutes
Update the time in <time> as well. The strip under the headline is decoration and has
one <span> per session: its first number is --from plus 1, the second is --long.
A day that does not start at 09:00 needs new labels in the "hour" items.
A day longer than eight hours needs a larger number than 96 in css/style.css.

CHANGE THE COLORS
Edit the variables in :root at the top of css/style.css. All text in the template has a
contrast of at least 4.5:1. You can check your own colors here:
https://arteontools.com/en/tools/contrast-checker

TICKETS
The ticket buttons point to "#". Replace it with the address of your ticket shop.

LICENSE
Template: MIT, see LICENSE.txt. You may use it for personal and commercial sites.
Font: Archivo, SIL Open Font License 1.1, see fonts/OFL.txt.
Portraits, map and icon were drawn for this template and are covered by the MIT license.
Names, places and prices in the demo are invented.
This template was made with the help of AI and tested by automated browser checks.
