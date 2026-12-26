import { checkPairs, formatFailures, formatSuccess } from 'css-token-contrast';
import { Transform } from 'node:stream';

const PLUGIN_NAME = 'gulp-color-contrast';

function pluginError(message) {
  const error = new Error(message);
  return Object.assign(error, { name: 'Error', plugin: PLUGIN_NAME, showStack: false });
}

/**
 * Passes the files through unchanged. When the last file is read, it checks all of them together,
 * because one file may define the colors and another one the dark theme.
 */
export default function colorContrast({ failBuild = true, ...options } = {}) {
  const sources = [];

  return new Transform({
    objectMode: true,

    transform(file, _encoding, done) {
      if (file.isStream()) {
        done(pluginError('Streaming files are not supported. Remove "buffer: false" from gulp.src().'));
        return;
      }
      if (file.isBuffer()) sources.push({ file: file.path, css: file.contents.toString() });
      done(null, file);
    },

    flush(done) {
      try {
        if (sources.length === 0) throw new Error('No CSS files came in. Check the path in gulp.src().');
        const results = checkPairs(sources, options);
        const passes = results.every((result) => result.passes);
        if (!passes && failBuild) throw new Error(formatFailures(results));
        console.log(`[${PLUGIN_NAME}] ${passes ? formatSuccess(results) : formatFailures(results)}`);
        done();
      } catch (error) {
        // gulp 5 stops silently when a plugin fails inside .pipe(), so the reason is printed here as well.
        console.error(`[${PLUGIN_NAME}] ${error.message}`);
        done(pluginError(error.message));
      }
    },
  });
}
