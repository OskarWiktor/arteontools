package com.arteontools.ide;

import com.intellij.openapi.actionSystem.ActionUpdateThread;
import com.intellij.openapi.actionSystem.AnActionEvent;
import com.intellij.openapi.actionSystem.CommonDataKeys;
import com.intellij.openapi.command.WriteCommandAction;
import com.intellij.openapi.editor.Editor;
import com.intellij.openapi.editor.EditorModificationUtil;
import com.intellij.openapi.fileEditor.FileDocumentManager;
import com.intellij.openapi.project.DumbAwareAction;
import com.intellij.openapi.project.Project;
import org.jetbrains.annotations.NotNull;

/** Opens the widget dialog and puts the chosen embed code at the caret. */
public final class InsertWidgetAction extends DumbAwareAction {
    @Override
    public @NotNull ActionUpdateThread getActionUpdateThread() {
        return ActionUpdateThread.BGT;
    }

    @Override
    public void update(@NotNull AnActionEvent event) {
        event.getPresentation().setEnabledAndVisible(event.getProject() != null);
    }

    @Override
    public void actionPerformed(@NotNull AnActionEvent event) {
        Project project = event.getProject();
        if (project == null) {
            return;
        }
        Editor editor = event.getData(CommonDataKeys.EDITOR);
        boolean canInsert = editor != null && !editor.isViewer();
        WidgetDialog dialog = new WidgetDialog(project, canInsert);
        if (dialog.showAndGet() && canInsert) {
            insert(project, editor, dialog.embedCode());
        }
    }

    static void insert(Project project, Editor editor, String code) {
        if (FileDocumentManager.getInstance().requestWriting(editor.getDocument(), project)) {
            WriteCommandAction.runWriteCommandAction(project, "Insert ArteonTools Widget", null,
                    () -> EditorModificationUtil.insertStringAtCaret(editor, code));
        }
    }
}
