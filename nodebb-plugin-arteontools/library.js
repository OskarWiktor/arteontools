'use strict';

const { listLanguages, listTools, renderTool } = require('./lib/embed');

const VIEWER_LANGUAGE = 'viewer';

let app;

const plugin = module.exports;

plugin.init = async function (params) {
	app = params.app;
};

plugin.defineWidgets = async function (widgets) {
	const content = await app.renderAsync('admin/partials/widgets/arteontools', {
		tools: listTools(),
		languages: listLanguages(),
	});

	return widgets.concat({
		widget: 'arteontools',
		name: 'ArteonTools calculator',
		description: 'A unit converter, color contrast checker or another free tool from arteontools.com.',
		content,
	});
};

plugin.renderToolWidget = async function (widget) {
	const { tool, language, theme, credit } = widget.data;
	const viewerLanguage = widget.templateData?.config?.userLang;

	const html = renderTool({
		tool,
		languages: language && language !== VIEWER_LANGUAGE ? [language, viewerLanguage] : [viewerLanguage],
		theme,
		credit: Boolean(credit),
	});
	return html ? { ...widget, html } : null;
};
