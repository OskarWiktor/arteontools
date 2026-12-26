/* Fairday 1.0.0. The page works without this file.
   It adds the "Add to calendar" and "Print the schedule" buttons and a marker on the session that is on now. */
(function () {
  'use strict';

  var event = document.querySelector('[data-event]');
  if (!event) return;

  var button = document.querySelector('[data-calendar]');

  function utc(value) {
    return new Date(value).toISOString().replace(/[-:]|\.\d{3}/g, '');
  }

  function escapeText(value) {
    return value.replace(/([\\;,])/g, '\\$1').replace(/\r?\n/g, '\\n');
  }

  function calendarFile() {
    var data = event.dataset;
    return [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//Fairday template//EN',
      'BEGIN:VEVENT',
      'UID:' + utc(data.start) + '@' + (location.hostname || 'localhost'),
      'DTSTAMP:' + utc(Date.now()),
      'DTSTART:' + utc(data.start),
      'DTEND:' + utc(data.end),
      'SUMMARY:' + escapeText(data.event),
      'LOCATION:' + escapeText(data.place || ''),
      'END:VEVENT',
      'END:VCALENDAR',
      ''
    ].join('\r\n');
  }

  if (button) {
    button.hidden = false;
    button.addEventListener('click', function () {
      var url = URL.createObjectURL(new Blob([calendarFile()], { type: 'text/calendar' }));
      var link = document.createElement('a');
      link.href = url;
      link.download = 'event.ics';
      link.click();
      setTimeout(function () { URL.revokeObjectURL(url); }, 1000);
    });
  }

  var printer = document.querySelector('[data-print]');
  if (printer) {
    printer.hidden = false;
    printer.addEventListener('click', function () { window.print(); });
  }

  function markCurrent() {
    var minutes = (Date.now() - new Date(event.dataset.start)) / 60000;
    document.querySelectorAll('.plan [data-from]').forEach(function (item) {
      var from = Number(item.dataset.from);
      var on = minutes >= from && minutes < from + Number(item.dataset.minutes);
      item.querySelector('.slot').classList.toggle('now', on);
    });
  }

  markCurrent();
  setInterval(markCurrent, 60000);
})();
