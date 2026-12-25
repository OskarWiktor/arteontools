package com.arteontools.ide;

import com.intellij.codeInsight.hint.HintManager;
import com.intellij.openapi.actionSystem.ActionUpdateThread;
import com.intellij.openapi.actionSystem.AnActionEvent;
import com.intellij.openapi.actionSystem.CommonDataKeys;
import com.intellij.openapi.command.WriteCommandAction;
import com.intellij.openapi.editor.Caret;
import com.intellij.openapi.editor.Document;
import com.intellij.openapi.editor.Editor;
import com.intellij.openapi.fileEditor.FileDocumentManager;
import com.intellij.openapi.project.DumbAwareAction;
import com.intellij.openapi.project.Project;
import com.intellij.openapi.util.TextRange;
import org.jetbrains.annotations.NotNull;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

/** Converts lengths in the selection, or the one at the caret, for every caret in the editor. */
public abstract class ConvertUnitsAction extends DumbAwareAction {
    private final boolean toRem;

    private ConvertUnitsAction(boolean toRem) {
        this.toRem = toRem;
    }

    public static final class ToRem extends ConvertUnitsAction {
        public ToRem() {
            super(true);
        }
    }

    public static final class ToPx extends ConvertUnitsAction {
        public ToPx() {
            super(false);
        }
    }

    @Override
    public @NotNull ActionUpdateThread getActionUpdateThread() {
        return ActionUpdateThread.BGT;
    }

    @Override
    public void update(@NotNull AnActionEvent event) {
        event.getPresentation().setEnabledAndVisible(
                event.getProject() != null && event.getData(CommonDataKeys.EDITOR) != null);
    }

    @Override
    public void actionPerformed(@NotNull AnActionEvent event) {
        Project project = event.getProject();
        Editor editor = event.getData(CommonDataKeys.EDITOR);
        if (project == null || editor == null) {
            return;
        }
        Document document = editor.getDocument();
        BigDecimal rootSize = ArteonToolsSettings.rootFontSize(project);
        List<Change> changes = new ArrayList<>();
        for (Caret caret : editor.getCaretModel().getAllCarets()) {
            TextRange range = rangeFor(caret, document);
            if (range == null) {
                continue;
            }
            String before = document.getText(range);
            String after = toRem ? CssUnits.pxToRem(before, rootSize) : CssUnits.remToPx(before, rootSize);
            boolean alreadyListed = changes.stream().anyMatch(change -> change.range.equals(range));
            if (!before.equals(after) && !alreadyListed) {
                changes.add(new Change(range, after));
            }
        }
        if (changes.isEmpty()) {
            HintManager.getInstance().showInformationHint(editor, toRem
                    ? "Put the caret on a px value or select some CSS with px values."
                    : "Put the caret on a rem value or select some CSS with rem values.");
            return;
        }
        if (!editor.isViewer() && FileDocumentManager.getInstance().requestWriting(document, project)) {
            WriteCommandAction.runWriteCommandAction(project, getTemplateText(), null, () -> {
                // From the end, so the earlier ranges stay valid.
                for (int i = changes.size() - 1; i >= 0; i--) {
                    Change change = changes.get(i);
                    document.replaceString(change.range.getStartOffset(), change.range.getEndOffset(), change.text);
                }
            });
        }
    }

    private TextRange rangeFor(Caret caret, Document document) {
        if (caret.hasSelection()) {
            return caret.getSelectionRange();
        }
        int offset = caret.getOffset();
        int line = document.getLineNumber(offset);
        int lineStart = document.getLineStartOffset(line);
        String text = document.getText(new TextRange(lineStart, document.getLineEndOffset(line)));
        int[] found = CssUnits.lengthAt(text, offset - lineStart, toRem);
        return found == null ? null : new TextRange(lineStart + found[0], lineStart + found[1]);
    }

    private record Change(TextRange range, String text) {
    }
}
