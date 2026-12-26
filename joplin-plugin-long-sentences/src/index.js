import { panelHtml } from './panelHtml.js';
import { findLongSentences } from './sentences.js';

/* global joplin */

const LIMIT = 'limit';
const DEFAULT_LIMIT = 25;
const SETTING_INTEGER = 1;

async function registerSettings() {
  await joplin.settings.registerSection('longSentences', {
    label: 'Long Sentences',
    iconName: 'fas fa-align-left',
  });
  await joplin.settings.registerSettings({
    [LIMIT]: {
      section: 'longSentences',
      type: SETTING_INTEGER,
      value: DEFAULT_LIMIT,
      minimum: 5,
      maximum: 100,
      step: 1,
      public: true,
      label: 'Show sentences with more words than this',
    },
  });
}

/** The Rich Text editor and the hidden Markdown editor accept the command too, but the user would see nothing. */
async function isMarkdownEditorVisible() {
  const [isMarkdown, panes] = await joplin.settings.globalValues(['editor.codeView', 'noteVisiblePanes']);
  return isMarkdown && panes.includes('editor');
}

async function goToSentence({ start, end }) {
  if (await isMarkdownEditorVisible()) {
    await joplin.commands.execute('editor.execCommand', { name: 'arteontools.selectRange', args: [start, end] });
    return;
  }
  await joplin.views.dialogs.showToast({
    message: 'Open the note in the Markdown editor to go to the sentence.',
    type: 'info',
  });
}

joplin.plugins.register({
  async onStart() {
    await registerSettings();
    await joplin.contentScripts.register('codeMirrorPlugin', 'arteontools.selectRange', './selectRange.js');

    const panel = await joplin.views.panels.create('longSentences');
    await joplin.views.panels.addScript(panel, './panel.css');
    await joplin.views.panels.addScript(panel, './panel.js');

    async function refresh() {
      if (!(await joplin.views.panels.visible(panel))) return;
      const [note, limit, [locale]] = await Promise.all([
        joplin.workspace.selectedNote(),
        joplin.settings.value(LIMIT),
        joplin.settings.globalValues(['locale']),
      ]);
      const result = note ? findLongSentences(note.body, { limit, locale }) : null;
      await joplin.views.panels.setHtml(panel, panelHtml(result, limit));
    }

    await joplin.views.panels.onMessage(panel, goToSentence);
    await joplin.workspace.onNoteSelectionChange(refresh);
    await joplin.workspace.onNoteChange(refresh);
    await joplin.settings.onChange(refresh);

    await joplin.commands.register({
      name: 'toggleLongSentences',
      label: 'Long sentences',
      iconName: 'fas fa-align-left',
      async execute() {
        await joplin.views.panels.show(panel, !(await joplin.views.panels.visible(panel)));
        await refresh();
      },
    });
    await joplin.views.menuItems.create('longSentencesMenu', 'toggleLongSentences', 'tools');
    await joplin.views.toolbarButtons.create('longSentencesButton', 'toggleLongSentences', 'noteToolbar');

    await joplin.views.panels.setHtml(panel, panelHtml(null, DEFAULT_LIMIT));
    await refresh();
  },
});
