window.__obx = {
  note(name) {
    if (!name) {
      const a = app.workspace.getActiveFile();
      return a ? a.path : "";
    }
    const files = app.vault.getMarkdownFiles();
    const exact = files.find((f) => f.path === name);
    if (exact) return exact.path;
    const byName = files.filter(
      (f) => f.basename === name || f.path.endsWith("/" + name + ".md")
    );
    return byName.length ? byName[0].path : "";
  },
  open(path) {
    const f = app.vault.getAbstractFileByPath(path);
    if (!f) return Promise.resolve("no-file");
    return app.workspace
      .getLeaf(false)
      .openFile(f)
      .then(() => "ok")
      .catch(() => "no-file");
  },
  cmd(id) {
    app.commands.executeCommandById(id);
    return "ok";
  },
  modal() {
    return document.querySelectorAll(".modal-container").length;
  },
  patch(out) {
    const d = require("electron").remote.dialog;
    if (!window.__origSSD) window.__origSSD = d.showSaveDialog;
    // No resolver en el mismo tick: el plugin monta la vista de impresión justo
    // después del diálogo, y sin este margen imprime la ventana de la app.
    d.showSaveDialog = () =>
      new Promise((resolve) =>
        setTimeout(() => resolve({ canceled: false, filePath: out }), 1500)
      );
    return "patched";
  },
  restore() {
    const d = require("electron").remote.dialog;
    if (window.__origSSD) d.showSaveDialog = window.__origSSD;
    return "restored";
  },
  expo() {
    const containers = [...document.querySelectorAll(".modal-container")];
    const c = containers
      .reverse()
      .find((x) => !x.classList.contains("mod-confirmation"));
    if (!c) return "no-modal";
    const b =
      c.querySelector("button.mod-cta") ||
      [...c.querySelectorAll("button")].find((x) =>
        /^export(ar)?( a pdf)?$/i.test(x.textContent.trim())
      );
    if (!b) return "no-btn";
    b.click();
    return "clicked";
  },
  close() {
    document.dispatchEvent(
      new KeyboardEvent("keydown", { key: "Escape", keyCode: 27, bubbles: true })
    );
    return "ok";
  },
};
"ready";
