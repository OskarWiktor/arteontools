'use strict';

const catalog = require('./catalog.json');

const DEFAULT_LANGUAGE = 'en';
const THEMES = ['light', 'dark', 'auto'];
const START_HEIGHT = 640;

const HTML_ENTITIES = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };

const escapeHtml = text => String(text).replace(/[&<>"']/g, character => HTML_ENTITIES[character]);

const own = (object, key) => (Object.hasOwn(object, key) ? object[key] : undefined);

const findTool = (language, slug) => {
	const locale = own(catalog.locales, language);
	return locale && own(locale.tools, slug);
};

/** NodeBB writes languages as "pt-BR" or "en-GB", the tools use "pt" and "en". */
const toToolLanguage = language => String(language || '').toLowerCase().split(/[-_]/)[0];

/** The first of the asked languages that has this tool, or English. */
function pickLanguage(slug, languages) {
	return [...languages.map(toToolLanguage), DEFAULT_LANGUAGE].find(language => findTool(language, slug));
}

function listTools() {
	return Object.entries(catalog.locales[DEFAULT_LANGUAGE].tools)
		.map(([slug, [name]]) => ({ slug, name }))
		.sort((a, b) => a.name.localeCompare(b.name, 'en', { sensitivity: 'base' }));
}

function listLanguages() {
	return Object.keys(catalog.locales)
		.map(code => ({ code, name: new Intl.DisplayNames(['en'], { type: 'language' }).of(code) }))
		.sort((a, b) => a.name.localeCompare(b.name, 'en'));
}

function creditLine(language, toolPath) {
	const [before, after] = catalog.locales[language].credit.split('{brand}');
	const link = `<a href="${catalog.origin}${escapeHtml(toolPath)}">${catalog.brand}</a>`;
	return `<p class="text-xs text-muted mt-2 mb-0">${escapeHtml(before)}${link}${escapeHtml(after)}</p>`;
}

/**
 * The HTML of one tool, or null when the chosen tool does not exist.
 * static/client.js gives the frame its address.
 */
function renderTool({ tool, languages = [], theme, credit = false }) {
	const slug = String(tool || '').trim();
	const language = pickLanguage(slug, languages);
	if (!language) {
		return null;
	}

	const [name, toolPath] = findTool(language, slug);
	const query = THEMES.includes(theme) && theme !== 'light' ? `?theme=${theme}` : '';
	const source = `${catalog.origin}/embed/${language}/${slug}${query}`;
	const direction = language === 'ar' ? 'rtl' : 'ltr';

	return [
		`<div class="arteontools-widget" lang="${language}" dir="${direction}">`,
		`<iframe data-arteontools-src="${escapeHtml(source)}" title="${escapeHtml(name)}" loading="lazy" ` +
			`allow="clipboard-write" style="display:block;width:100%;height:${START_HEIGHT}px;border:0"></iframe>`,
		credit ? creditLine(language, toolPath) : '',
		'</div>',
	].join('');
}

module.exports = { listLanguages, listTools, renderTool };
