import { checkFiles, formatFailures, formatSuccess, resolveCssFiles } from 'css-token-contrast';
import path from 'node:path';

const PLUGIN_NAME = 'vite-plugin-color-contrast';

export default function colorContrast(options = {}) {
  const { css, failBuild = true } = options;
  let config;
  let files = [];
  let lastMessage;

  /** A build with a client and a server environment runs the check twice, but one message is enough. */
  function report(type, message) {
    if (message === lastMessage) return;
    lastMessage = message;
    config.logger[type](`[${PLUGIN_NAME}] ${message}`, { timestamp: config.command === 'serve' });
  }

  function reportResults(results) {
    const passes = results.every((result) => result.passes);
    report(passes ? 'info' : 'warn', passes ? formatSuccess(results) : formatFailures(results));
  }

  async function checkWhileServing() {
    try {
      reportResults(await checkFiles(files, options));
    } catch (error) {
      report('error', error.message);
    }
  }

  return {
    name: PLUGIN_NAME,

    configResolved(resolvedConfig) {
      config = resolvedConfig;
      files = resolveCssFiles(css, config.root);
    },

    async buildStart() {
      if (config.command === 'serve') return;
      files.forEach((file) => this.addWatchFile(file));

      const results = await checkFiles(files, options);
      if (failBuild && results.some((result) => !result.passes)) this.error(formatFailures(results));
      reportResults(results);
    },

    async configureServer(server) {
      server.watcher.add(files);
      server.watcher.on('change', (file) => {
        if (files.includes(path.resolve(file))) checkWhileServing();
      });
      await checkWhileServing();
    },
  };
}
