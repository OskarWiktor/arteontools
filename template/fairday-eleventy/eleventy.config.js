function toMinutes(time) {
  const match = /^(\d{1,2}):(\d{2})$/.exec(time);
  if (!match) throw new Error(`Write the time as HH:MM, for example 09:30. Found: ${time}`);
  return Number(match[1]) * 60 + Number(match[2]);
}

export default function (eleventyConfig) {
  for (const folder of ['css', 'js', 'fonts', 'images']) {
    eleventyConfig.addPassthroughCopy(`src/${folder}`);
  }

  eleventyConfig.addFilter('minutesFrom', (session, dayStart) => {
    const minutes = toMinutes(session.start) - dayStart * 60;
    if (minutes < 0) throw new Error(`"${session.title}" starts before day_start.`);
    return minutes;
  });

  eleventyConfig.addFilter('minutesLong', (session) => {
    const minutes = toMinutes(session.end) - toMinutes(session.start);
    if (minutes <= 0) throw new Error(`"${session.title}" must end after it starts.`);
    return minutes;
  });

  return { dir: { input: 'src', output: '_site' } };
}
