"use strict";

Components.utils.import("resource://gre/modules/Services.jsm");
Components.utils.import("chrome://contrastcheck/content/checker.jsm");

const SITE = "https://arteontools.com/colours/palettes-contrast/color-contrast-checker";

var Results = {
  page: null,
  problems: [],
  marked: null,

  init() {
    this.page = window.arguments[0];
    this.strings = Services.strings.createBundle("chrome://contrastcheck/locale/contrastcheck.properties");
    this.run();
  },

  isPageOpen() {
    return this.page && !Components.utils.isDeadWrapper(this.page) && !this.page.closed;
  },

  setSummary(key, values) {
    const text = values
      ? this.strings.formatStringFromName(key, values, values.length)
      : this.strings.GetStringFromName(key);
    document.getElementById("summary").textContent = text;
  },

  run() {
    this.clearMark();
    const rows = document.getElementById("rows");
    while (rows.firstChild) rows.firstChild.remove();
    this.problems = [];
    document.getElementById("hint").hidden = true;
    if (!this.isPageOpen()) {
      this.setSummary("summary.closed");
      return;
    }
    const report = ContrastChecker.check(this.page);
    this.problems = report.problems;
    this.problems.forEach((problem) => rows.appendChild(this.createRow(problem)));
    document.getElementById("hint").hidden = this.problems.length === 0;
    if (report.checked + report.skipped === 0) this.setSummary("summary.noText");
    else this.setSummary("summary.done", [report.problems.length, report.checked, report.skipped]);
  },

  createRow(problem) {
    const item = document.createElement("treeitem");
    const row = document.createElement("treerow");
    // Rounded down, so that 4.496 is not shown as 4.50 next to "needs 4.5".
    const ratio = (Math.floor(problem.ratio * 100) / 100).toFixed(2) + ":1";
    [ratio, problem.needed + ":1", problem.color, problem.background, problem.text.slice(0, 200)].forEach((label) => {
      const cell = document.createElement("treecell");
      cell.setAttribute("label", label);
      row.appendChild(cell);
    });
    item.appendChild(row);
    return item;
  },

  clearMark() {
    if (!this.marked) return;
    try {
      this.marked.element.style.outline = this.marked.outline;
      this.marked.element.style.outlineOffset = this.marked.offset;
      if (!this.marked.element.getAttribute("style")) this.marked.element.removeAttribute("style");
    } catch (error) {
      // The page was closed or reloaded, so there is nothing to restore.
    }
    this.marked = null;
  },

  /** Scrolls the page to the selected text and draws a frame around it. */
  show() {
    this.clearMark();
    const problem = this.problems[document.getElementById("problems").currentIndex];
    if (!problem || !this.isPageOpen() || Components.utils.isDeadWrapper(problem.element)) return;
    const element = problem.element;
    this.marked = { element, outline: element.style.outline, offset: element.style.outlineOffset };
    element.style.outline = "3px solid #dc2626";
    element.style.outlineOffset = "2px";
    element.scrollIntoView({ block: "center" });
  },

  openSite() {
    const browserWindow = Services.wm.getMostRecentWindow("navigator:browser");
    if (browserWindow) browserWindow.gBrowser.selectedTab = browserWindow.gBrowser.addTab(SITE);
  },
};
