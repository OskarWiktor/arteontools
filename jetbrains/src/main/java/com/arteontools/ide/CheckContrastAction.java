package com.arteontools.ide;

import com.intellij.codeInsight.hint.HintManager;
import com.intellij.openapi.actionSystem.ActionUpdateThread;
import com.intellij.openapi.actionSystem.AnActionEvent;
import com.intellij.openapi.actionSystem.CommonDataKeys;
import com.intellij.openapi.editor.Editor;
import com.intellij.openapi.project.DumbAwareAction;
import org.jetbrains.annotations.NotNull;

import java.util.List;

/** Shows the contrast ratio of the two hex colours in the selection. */
public final class CheckContrastAction extends DumbAwareAction {
    private static final double TEXT_AA = 4.5;
    private static final double LARGE_TEXT_AA = 3;
    private static final double TEXT_AAA = 7;

    @Override
    public @NotNull ActionUpdateThread getActionUpdateThread() {
        return ActionUpdateThread.BGT;
    }

    @Override
    public void update(@NotNull AnActionEvent event) {
        event.getPresentation().setEnabledAndVisible(event.getData(CommonDataKeys.EDITOR) != null);
    }

    @Override
    public void actionPerformed(@NotNull AnActionEvent event) {
        Editor editor = event.getData(CommonDataKeys.EDITOR);
        if (editor != null) {
            String selected = editor.getSelectionModel().getSelectedText(true);
            HintManager.getInstance().showInformationHint(editor, describe(selected == null ? "" : selected));
        }
    }

    static String describe(String selected) {
        List<String> colors = ColorContrast.colorsIn(selected);
        if (colors.size() != 2) {
            return "Select a fragment with exactly two hex colors, for example #1d4ed8 and #fff.";
        }
        double ratio = ColorContrast.ratio(colors.get(0), colors.get(1));
        return colors.get(0) + " and " + colors.get(1) + ": " + ColorContrast.format(ratio) + ". " + level(ratio);
    }

    private static String level(double ratio) {
        if (ratio >= TEXT_AAA) {
            return "Passes WCAG AA and AAA for any text.";
        }
        if (ratio >= TEXT_AA) {
            return "Passes WCAG AA for any text and AAA for large text.";
        }
        if (ratio >= LARGE_TEXT_AA) {
            return "Passes WCAG AA only for large text and interface elements.";
        }
        return "Fails WCAG AA.";
    }
}
