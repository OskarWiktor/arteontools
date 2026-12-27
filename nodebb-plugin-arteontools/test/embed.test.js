'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { listLanguages, listTools, renderTool } = require('../lib/embed');
const plugin = require('../library');

const sourceOf = html => html.match(/data-arteontools-src="([^"]+)"/)[1];

test('opens the tool in the language of the reader', () => {
	assert.equal(sourceOf(renderTool({ tool: 'bar-to-psi', languages: ['pl'] })), 'https://arteontools.com/embed/pl/bar-to-psi');
	assert.equal(sourceOf(renderTool({ tool: 'bar-to-psi', languages: ['pt-BR'] })), 'https://arteontools.com/embed/pt/bar-to-psi');
	assert.equal(sourceOf(renderTool({ tool: 'bar-to-psi', languages: ['en_GB'] })), 'https://arteontools.com/embed/en/bar-to-psi');
});

test('falls back to English for an unknown or missing language', () => {
	for (const languages of [['zh-CN'], [undefined], [''], ['constructor'], [42], []]) {
		assert.equal(sourceOf(renderTool({ tool: 'bar-to-psi', languages })), 'https://arteontools.com/embed/en/bar-to-psi');
	}
});

test('shows nothing for a tool that does not exist', () => {
	for (const tool of ['', undefined, null, 'nope', '../../etc/passwd', '__proto__', 'constructor', '"><script>']) {
		assert.equal(renderTool({ tool, languages: ['en'] }), null);
	}
});

test('ignores an unknown colour setting', () => {
	assert.match(renderTool({ tool: 'bar-to-psi', theme: 'dark' }), /\?theme=dark"/);
	assert.doesNotMatch(renderTool({ tool: 'bar-to-psi', theme: '" onload="alert(1)' }), /onload|theme/);
});

test('adds the link only when asked', () => {
	assert.doesNotMatch(renderTool({ tool: 'bar-to-psi' }), /<a /);
	assert.match(renderTool({ tool: 'bar-to-psi', credit: true }), /<a href="https:\/\/arteontools\.com\/[^"]+">ArteonTools<\/a>/);
});

test('renders every tool in every language', () => {
	for (const { slug } of listTools()) {
		for (const { code } of listLanguages()) {
			assert.match(renderTool({ tool: slug, languages: [code], credit: true }), /^<div class="arteontools-widget" lang="[a-z]{2}"/);
		}
	}
});

test('uses the language chosen by the administrator before that of the reader', async () => {
	const widget = language => ({
		data: { tool: 'bar-to-psi', language },
		templateData: { config: { userLang: 'de' } },
	});
	assert.match((await plugin.renderToolWidget(widget('viewer'))).html, /embed\/de\//);
	assert.match((await plugin.renderToolWidget(widget('pl'))).html, /embed\/pl\//);
	assert.match((await plugin.renderToolWidget(widget(undefined))).html, /embed\/de\//);
	assert.equal(await plugin.renderToolWidget({ data: {} }), null);
});
