# Long sentences for Joplin

This plugin finds the long sentences in the open note and shows how many words each one has. Click a sentence to go to it in the editor and split it in two.

![The panel beside the note lists two long sentences, and the first one is selected in the editor](https://arteontools.com/embed/docs/joplin-plugin-long-sentences/screenshot.png)

## Install

1. In Joplin, open the settings and choose **Plugins**.
2. Search for `Long Sentences`, press **Install** and restart Joplin.

## Use

The panel opens on the right and follows your typing. The longest sentence comes first. The **Long sentences** button above the note, or the same item in the **Tools** menu, hides the panel and shows it again.

A sentence counts as long when it has more than 25 words. To change this number, open **Long Sentences** in the settings.

## What is counted

- Paragraphs, quotes, tasks and list items. Each list item is a text of its own, even without a full stop.
- The visible text of a link, without its address.

Headings, tables, pictures and code blocks are left out.

## Limits

- The plugin finds the end of a sentence by its punctuation, so an abbreviation such as "Dr." can end it too early.
- You can go to a sentence only in the Markdown editor. In the Rich Text editor and in the viewer, the panel shows the list alone.
- The language of Joplin decides how words are separated. This matters for languages written without spaces, such as Japanese and Thai.
- The plugin does not work in the mobile app.

Your notes stay on your computer. The plugin sends nothing.

## Compatibility

Tested with Joplin 3.3 and 3.8 on Linux.

The plugin was made with AI assistance. License: MIT.

## Links

- [Documentation](https://arteontools.com/embed/docs/joplin-plugin-long-sentences/index.html)
- [Reading ease score](https://arteontools.com/text/text-analysis/flesch-reading-ease-score), which rates how easy a whole text is to read
- [ArteonTools](https://arteontools.com), free tools for text, images and colors
