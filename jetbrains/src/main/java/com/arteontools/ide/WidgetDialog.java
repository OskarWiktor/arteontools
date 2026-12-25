package com.arteontools.ide;

import com.arteontools.embed.Catalog;
import com.arteontools.embed.EmbedCode;
import com.arteontools.embed.Tool;
import com.arteontools.embed.WidgetOptions;
import com.intellij.ide.BrowserUtil;
import com.intellij.openapi.ide.CopyPasteManager;
import com.intellij.openapi.project.Project;
import com.intellij.openapi.ui.ComboBox;
import com.intellij.openapi.ui.DialogWrapper;
import com.intellij.openapi.ui.ValidationInfo;
import com.intellij.ui.DocumentAdapter;
import com.intellij.ui.JBIntSpinner;
import com.intellij.ui.SearchTextField;
import com.intellij.ui.SimpleListCellRenderer;
import com.intellij.ui.components.JBCheckBox;
import com.intellij.ui.components.JBList;
import com.intellij.ui.components.JBScrollPane;
import com.intellij.ui.components.JBTextArea;
import com.intellij.util.ui.FormBuilder;
import com.intellij.util.ui.JBUI;
import org.jetbrains.annotations.NotNull;

import javax.swing.Action;
import javax.swing.DefaultListModel;
import javax.swing.JComponent;
import javax.swing.JPanel;
import javax.swing.ListSelectionModel;
import javax.swing.event.DocumentEvent;
import java.awt.BorderLayout;
import java.awt.datatransfer.StringSelection;
import java.awt.event.ActionEvent;
import java.util.List;
import java.util.Locale;

/** Lets the user pick a tool, its language and its look, and shows the resulting embed code. */
final class WidgetDialog extends DialogWrapper {
    private static final List<Choice> THEMES = List.of(
            new Choice("light", "Light"), new Choice("dark", "Dark"), new Choice("auto", "Follows the visitor's system"));
    private static final List<Choice> COLORS = List.of(
            new Choice("default", "Default green"), new Choice("blue", "Blue"), new Choice("violet", "Violet"),
            new Choice("red", "Red"), new Choice("orange", "Orange"), new Choice("pink", "Pink"),
            new Choice("graphite", "Graphite"));

    private final boolean canInsert;
    private final SearchTextField search = new SearchTextField(false);
    private final DefaultListModel<Tool> model = new DefaultListModel<>();
    private final JBList<Tool> list = new JBList<>(model);
    private final ComboBox<Choice> language = new ComboBox<>(languages());
    private final ComboBox<Choice> theme = new ComboBox<>(THEMES.toArray(Choice[]::new));
    private final ComboBox<Object> color = new ComboBox<>(COLORS.toArray());
    private final JBIntSpinner height = new JBIntSpinner(
            EmbedCode.DEFAULT_HEIGHT, EmbedCode.MIN_HEIGHT, EmbedCode.MAX_HEIGHT, 20);
    private final JBCheckBox squareCorners = new JBCheckBox("Square corners");
    private final JBCheckBox largeText = new JBCheckBox("Larger text");
    private final JBCheckBox border = new JBCheckBox("Thin border");
    private final JBCheckBox script = new JBCheckBox("Add the script that fits the height", true);
    private final JBCheckBox credit = new JBCheckBox("Add a link to the tool page");
    private final JBTextArea code = new JBTextArea(6, 60);

    WidgetDialog(@NotNull Project project, boolean canInsert) {
        super(project);
        this.canInsert = canInsert;
        setTitle("ArteonTools Widget");
        setOKButtonText(canInsert ? "Insert" : "Copy");
        select(language, "en");
        color.setEditable(true);
        color.setToolTipText("Pick a color or type a hex value such as #1d4ed8");
        list.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);
        list.setCellRenderer(SimpleListCellRenderer.create("", Tool::title));
        list.getEmptyText().setText("No tool matches the search");
        code.setEditable(false);
        code.setLineWrap(true);
        fillList();
        listenForChanges();
        updateCode();
        init();
    }

    String embedCode() {
        Tool tool = list.getSelectedValue();
        if (tool == null) {
            return "";
        }
        WidgetOptions options = new WidgetOptions(
                ((Choice) language.getSelectedItem()).value,
                ((Choice) theme.getSelectedItem()).value,
                chosenColor(),
                squareCorners.isSelected() ? "square" : "rounded",
                largeText.isSelected() ? "large" : "normal",
                border.isSelected(), height.getNumber(), credit.isSelected());
        String html = EmbedCode.html(tool.slug(), options);
        return script.isSelected() ? html + "\n" + EmbedCode.SCRIPT : html;
    }

    @Override
    protected JComponent createCenterPanel() {
        JPanel tools = new JPanel(new BorderLayout(0, JBUI.scale(6)));
        tools.add(search, BorderLayout.NORTH);
        tools.add(new JBScrollPane(list), BorderLayout.CENTER);
        tools.setPreferredSize(JBUI.size(320, 380));

        JPanel options = FormBuilder.createFormBuilder()
                .addLabeledComponent("Language:", language)
                .addLabeledComponent("Theme:", theme)
                .addLabeledComponent("Color:", color)
                .addLabeledComponent("Starting height:", height)
                .addComponent(squareCorners)
                .addComponent(largeText)
                .addComponent(border)
                .addComponent(script)
                .addComponent(credit)
                .addComponentFillVertically(new JPanel(), 0)
                .getPanel();

        JPanel panel = new JPanel(new BorderLayout(JBUI.scale(16), JBUI.scale(10)));
        panel.add(tools, BorderLayout.CENTER);
        panel.add(options, BorderLayout.EAST);
        panel.add(new JBScrollPane(code), BorderLayout.SOUTH);
        return panel;
    }

    @Override
    public JComponent getPreferredFocusedComponent() {
        return search;
    }

    @Override
    protected Action @NotNull [] createLeftSideActions() {
        return new Action[]{new DialogWrapperAction("Open in Browser") {
            @Override
            protected void doAction(ActionEvent event) {
                Tool tool = list.getSelectedValue();
                if (tool != null) {
                    BrowserUtil.browse(tool.pageUrl());
                }
            }
        }};
    }

    @Override
    protected ValidationInfo doValidate() {
        if (list.getSelectedValue() == null) {
            return new ValidationInfo("Choose a tool from the list", list);
        }
        return isColorValid() ? null : new ValidationInfo("Pick a color or type a hex value such as #1d4ed8", color);
    }

    @Override
    protected void doOKAction() {
        if (!canInsert) {
            CopyPasteManager.getInstance().setContents(new StringSelection(embedCode()));
        }
        super.doOKAction();
    }

    private void listenForChanges() {
        search.addDocumentListener(new DocumentAdapter() {
            @Override
            protected void textChanged(@NotNull DocumentEvent event) {
                fillList();
            }
        });
        language.addActionListener(event -> fillList());
        list.addListSelectionListener(event -> updateCode());
        theme.addActionListener(event -> updateCode());
        color.addActionListener(event -> updateCode());
        height.addChangeListener(event -> updateCode());
        for (JBCheckBox box : List.of(squareCorners, largeText, border, script, credit)) {
            box.addActionListener(event -> updateCode());
        }
    }

    /** Shows the tools that match the search and keeps the chosen one when it is still there. */
    private void fillList() {
        Tool previous = list.getSelectedValue();
        String wanted = search.getText().strip().toLowerCase(Locale.ROOT);
        model.clear();
        for (Tool tool : Catalog.tools(((Choice) language.getSelectedItem()).value)) {
            if (tool.title().toLowerCase(Locale.ROOT).contains(wanted) || tool.slug().contains(wanted)) {
                model.addElement(tool);
            }
        }
        for (int i = 0; previous != null && i < model.size(); i++) {
            if (model.get(i).slug().equals(previous.slug())) {
                list.setSelectedIndex(i);
            }
        }
        if (list.isSelectionEmpty() && !model.isEmpty()) {
            list.setSelectedIndex(0);
        }
        updateCode();
    }

    private void updateCode() {
        code.setText(isColorValid() ? embedCode() : "");
        code.setCaretPosition(0);
    }

    private boolean isColorValid() {
        return color.getSelectedItem() instanceof Choice || chosenColor().isEmpty()
                || chosenColor().matches("#?[0-9a-fA-F]{6}");
    }

    private String chosenColor() {
        Object chosen = color.getSelectedItem();
        return chosen instanceof Choice choice ? choice.value : chosen == null ? "" : chosen.toString().strip();
    }

    private static Choice[] languages() {
        return Catalog.languages().stream()
                .map(code -> new Choice(code, Locale.forLanguageTag(code).getDisplayLanguage(Locale.ENGLISH)))
                .sorted((a, b) -> a.label.compareTo(b.label))
                .toArray(Choice[]::new);
    }

    private static void select(ComboBox<Choice> box, String value) {
        for (int i = 0; i < box.getItemCount(); i++) {
            if (box.getItemAt(i).value.equals(value)) {
                box.setSelectedIndex(i);
            }
        }
    }

    private record Choice(String value, String label) {
        @Override
        public String toString() {
            return label;
        }
    }
}
