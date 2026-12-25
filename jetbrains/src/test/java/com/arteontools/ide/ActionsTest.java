package com.arteontools.ide;

import com.intellij.openapi.options.ConfigurationException;
import com.intellij.testFramework.fixtures.BasePlatformTestCase;

/** Runs the registered actions in a real editor. */
public class ActionsTest extends BasePlatformTestCase {
    private static final String TO_REM = "com.arteontools.pxToRem";
    private static final String TO_PX = "com.arteontools.remToPx";

    public void testConvertsTheValueAtTheCaret() {
        check(TO_REM, "a { margin: 1<caret>6px 32px; }", "a { margin: 1rem 32px; }");
        check(TO_PX, "a { margin: 1rem 2.5rem<caret>; }", "a { margin: 1rem 40px; }");
    }

    public void testConvertsTheSelection() {
        check(TO_REM, "a { <selection>margin: 16px 32px;\n padding: 8px</selection>; top: 16px }",
                "a { margin: 1rem 2rem;\n padding: 0.5rem; top: 16px }");
    }

    public void testConvertsAtManyCarets() {
        check(TO_REM, "1<caret>6px\n<caret>3<caret>2px\n4<caret>8px\n<caret>none", "1rem\n2rem\n3rem\nnone");
    }

    public void testDoesNothingWithoutAValue() {
        check(TO_REM, "<caret>", "");
        check(TO_REM, "a { color: r<caret>ed }", "a { color: red }");
        check(TO_PX, "a { top: 1<caret>6px }", "a { top: 16px }");
    }

    public void testUndoIsOneStep() {
        myFixture.configureByText("a.css", "<selection>16px 32px</selection>");
        myFixture.performEditorAction(TO_REM);
        myFixture.checkResult("1rem 2rem");
        myFixture.performEditorAction("$Undo");
        assertEquals("16px 32px", myFixture.getEditor().getDocument().getText());
    }

    public void testUsesTheProjectRootSize() throws ConfigurationException {
        ArteonToolsSettings.setRootFontSize(getProject(), " 12,5 ");
        try {
            check(TO_REM, "2<caret>5px", "2rem");
        } finally {
            ArteonToolsSettings.setRootFontSize(getProject(), "16");
        }
    }

    public void testRefusesAWrongRootSize() {
        for (String wrong : new String[]{"", "abc", "0", "-16", "1001", "16px", "1e3", "0.5", "١٦"}) {
            try {
                ArteonToolsSettings.setRootFontSize(getProject(), wrong);
                fail("Accepted " + wrong);
            } catch (ConfigurationException expected) {
                assertEquals("16", ArteonToolsSettings.rootFontSize(getProject()).toPlainString());
            }
        }
    }

    public void testContrastActionKeepsTheText() {
        check("com.arteontools.checkContrast", "<selection>#fff #000</selection>", "#fff #000");
        check("com.arteontools.checkContrast", "<caret>#fff #000", "#fff #000");
    }

    public void testInsertsAtTheCaret() {
        myFixture.configureByText("a.html", "<p><caret></p>");
        InsertWidgetAction.insert(getProject(), myFixture.getEditor(), "<b>x</b>");
        myFixture.checkResult("<p><b>x</b></p>");
    }

    public void testDialogBuildsTheCode() {
        WidgetDialog dialog = new WidgetDialog(getProject(), true);
        try {
            assertTrue(dialog.embedCode().startsWith("<div class=\"arteon-tools-widget\" lang=\"en\""));
            assertTrue(dialog.embedCode().endsWith("embed.js\" defer></script>"));
            assertFalse(dialog.embedCode().contains("arteon-tools-widget-credit"));
        } finally {
            dialog.close(0);
        }
    }

    private void check(String action, String before, String after) {
        myFixture.configureByText("a.css", before);
        myFixture.performEditorAction(action);
        assertEquals(after, myFixture.getEditor().getDocument().getText());
    }
}
