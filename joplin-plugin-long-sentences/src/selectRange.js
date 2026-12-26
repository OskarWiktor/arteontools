/** Adds an editor command that selects a part of the note and scrolls to it. */
export default function contentScript() {
  return {
    plugin(editorControl) {
      // CodeMirror 5, the old editor, has no "cm6" property.
      if (!editorControl.cm6) return;

      editorControl.registerCommand('arteontools.selectRange', (start, end) => {
        const view = editorControl.editor;
        const { length } = view.state.doc;
        const anchor = Math.min(start, length);
        view.dispatch({
          selection: { anchor, head: Math.min(end, length) },
          effects: view.constructor.scrollIntoView(anchor, { y: 'center' }),
        });
        view.focus();
      });
    },
  };
}
