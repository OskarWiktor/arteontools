"use strict";

const { classes: Cc, interfaces: Ci, utils: Cu } = Components;
Cu.import("resource://gre/modules/Services.jsm");

const MODULE = "chrome://contrastcheck/content/checker.jsm";
const RESULTS = "chrome://contrastcheck/content/results.xul";
const MENU_ID = "contrastcheck-menuitem";

function openResults(window) {
  const existing = Services.wm.getMostRecentWindow("contrastcheck:results");
  if (existing) existing.close();
  const content = window.gBrowser.selectedBrowser.contentWindow;
  window.openDialog(RESULTS, "", "chrome,dialog=no,resizable,centerscreen,width=720,height=460", content);
}

function addMenu(window) {
  const document = window.document;
  const popup = document.getElementById("menu_ToolsPopup");
  if (!popup || document.getElementById(MENU_ID)) return;
  const strings = Services.strings.createBundle("chrome://contrastcheck/locale/contrastcheck.properties");
  const item = document.createElement("menuitem");
  item.id = MENU_ID;
  item.setAttribute("label", strings.GetStringFromName("menu.label"));
  item.setAttribute("accesskey", strings.GetStringFromName("menu.accesskey"));
  item.addEventListener("command", () => openResults(window));
  popup.appendChild(item);
}

function removeMenu(window) {
  const item = window.document.getElementById(MENU_ID);
  if (item) item.remove();
}

const windowListener = {
  onOpenWindow(xulWindow) {
    const window = xulWindow.QueryInterface(Ci.nsIInterfaceRequestor).getInterface(Ci.nsIDOMWindow);
    window.addEventListener("load", function onLoad() {
      window.removeEventListener("load", onLoad);
      if (window.document.documentElement.getAttribute("windowtype") === "navigator:browser") addMenu(window);
    });
  },
  onCloseWindow() {},
  onWindowTitleChange() {},
};

function forEachBrowserWindow(callback) {
  const windows = Services.wm.getEnumerator("navigator:browser");
  while (windows.hasMoreElements()) callback(windows.getNext());
}

function startup() {
  forEachBrowserWindow((window) => {
    if (window.document.readyState === "complete") addMenu(window);
    else window.addEventListener("load", function onLoad() {
      window.removeEventListener("load", onLoad);
      addMenu(window);
    });
  });
  Services.wm.addListener(windowListener);
}

function shutdown(data, reason) {
  if (reason === APP_SHUTDOWN) return;
  Services.wm.removeListener(windowListener);
  forEachBrowserWindow(removeMenu);
  const results = Services.wm.getMostRecentWindow("contrastcheck:results");
  if (results) results.close();
  Cu.unload(MODULE);
  Services.strings.flushBundles();
}

function install() {}
function uninstall() {}
