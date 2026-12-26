import { checkFiles, formatFailures, formatSuccess, resolveCssFiles } from 'css-token-contrast';

export function pluginOptionsSchema({ Joi }) {
  const level = Joi.string().valid('AA', 'AAA');
  return Joi.object({
    css: Joi.alternatives(Joi.string(), Joi.array().items(Joi.string()).min(1))
      .required()
      .description('CSS files that define the custom properties, relative to the site folder'),
    pairs: Joi.array()
      .items(
        Joi.object({
          text: Joi.string().required(),
          on: Joi.alternatives(Joi.string(), Joi.array().items(Joi.string()).min(1)).required(),
          level,
          largeText: Joi.boolean(),
        }),
      )
      .min(1)
      .required()
      .description('Text colors with the backgrounds they appear on'),
    themes: Joi.object().pattern(Joi.string(), Joi.string()).description('Selectors that switch a theme on'),
    level: level.default('AA'),
    failBuild: Joi.boolean().default(true).description('Stop "gatsby build" when a pair is below the limit'),
  });
}

/** `gatsby develop` only warns, so that a color you are still choosing does not stop your work. */
export async function onPreBuild({ reporter, store }, options) {
  await check(reporter, store, options, options.failBuild);
}

export async function onPreBootstrap({ reporter, store }, options) {
  if (process.env.NODE_ENV !== 'production') await check(reporter, store, options, false);
}

async function check(reporter, store, { css, pairs, themes, level }, failBuild) {
  const files = resolveCssFiles(css, store.getState().program.directory);
  try {
    const results = await checkFiles(files, { pairs, themes, level });
    if (results.every((result) => result.passes)) {
      reporter.info(formatSuccess(results));
      return;
    }
    if (failBuild) throw new Error(formatFailures(results));
    reporter.warn(formatFailures(results));
  } catch (error) {
    reporter.panicOnBuild(`gatsby-plugin-color-contrast: ${error.message}`);
  }
}
