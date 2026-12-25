package com.arteontools.ide;

import com.intellij.ide.util.PropertiesComponent;
import com.intellij.openapi.options.Configurable;
import com.intellij.openapi.options.ConfigurationException;
import com.intellij.openapi.project.Project;
import com.intellij.util.ui.FormBuilder;
import org.jetbrains.annotations.NotNull;

import javax.swing.JComponent;
import javax.swing.JPanel;
import javax.swing.JTextField;
import java.awt.BorderLayout;
import java.math.BigDecimal;

/** The settings page with the root font size, kept separately for every project. */
public final class ArteonToolsSettings implements Configurable {
    private static final String ROOT_SIZE_KEY = "arteontools.rootFontSize";
    private static final BigDecimal DEFAULT_ROOT_SIZE = BigDecimal.valueOf(16);
    private static final BigDecimal MAX_ROOT_SIZE = BigDecimal.valueOf(1000);

    private final Project project;
    private final JTextField rootSize = new JTextField(8);

    public ArteonToolsSettings(@NotNull Project project) {
        this.project = project;
    }

    static BigDecimal rootFontSize(Project project) {
        BigDecimal saved = parse(PropertiesComponent.getInstance(project).getValue(ROOT_SIZE_KEY, ""));
        return saved == null ? DEFAULT_ROOT_SIZE : saved;
    }

    static void setRootFontSize(Project project, String text) throws ConfigurationException {
        BigDecimal size = parse(text);
        if (size == null) {
            throw new ConfigurationException("Enter a root font size in pixels, from 1 to 1000, for example 16.");
        }
        PropertiesComponent.getInstance(project).setValue(ROOT_SIZE_KEY, size.toPlainString());
    }

    /** Accepts a decimal point or comma. Returns null for anything that is not a usable size. */
    private static BigDecimal parse(String text) {
        String number = text.strip().replace(',', '.');
        if (!number.matches("\\d{1,4}(\\.\\d{1,4})?")) {
            return null;
        }
        BigDecimal size = new BigDecimal(number);
        return size.compareTo(BigDecimal.ONE) < 0 || size.compareTo(MAX_ROOT_SIZE) > 0 ? null : size;
    }

    @Override
    public String getDisplayName() {
        return "ArteonTools";
    }

    @Override
    public JComponent createComponent() {
        JPanel form = FormBuilder.createFormBuilder()
                .addLabeledComponent("Root font size in pixels:", rootSize)
                .addTooltip("Used to convert px to rem and rem to px in this project. Browsers use 16 by default.")
                .getPanel();
        JPanel page = new JPanel(new BorderLayout());
        page.add(form, BorderLayout.NORTH);
        return page;
    }

    @Override
    public boolean isModified() {
        return !rootSize.getText().strip().equals(rootFontSize(project).toPlainString());
    }

    @Override
    public void apply() throws ConfigurationException {
        setRootFontSize(project, rootSize.getText());
    }

    @Override
    public void reset() {
        rootSize.setText(rootFontSize(project).toPlainString());
    }
}
