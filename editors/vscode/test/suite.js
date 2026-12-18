// Runs inside VS Code: open the sample program, ask for hovers, definitions
// and diagnostics through the editor's own commands, and check the answers.
const assert = require("assert");
const path = require("path");
const vscode = require("vscode");

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function until(what, f, ms = 30000) {
  const end = Date.now() + ms;
  for (;;) {
    const v = await f();
    if (v) return v;
    if (Date.now() > end) throw new Error("timed out waiting for " + what);
    await sleep(250);
  }
}

function at(doc, word, nth = 0) {
  const text = doc.getText();
  let i = -1;
  for (let k = 0; k <= nth; k++) i = text.indexOf(word, i + 1);
  assert.ok(i >= 0, word + " not in " + doc.fileName);
  return doc.positionAt(i + 1);
}

function hoverText(hovers) {
  return hovers
    .flatMap((h) => h.contents)
    .map((c) => (typeof c === "string" ? c : c.value))
    .join("\n");
}

exports.run = async function () {
  const root = vscode.workspace.workspaceFolders[0].uri.fsPath;
  const doc = await vscode.workspace.openTextDocument(path.join(root, "layout.cbl"));
  await vscode.window.showTextDocument(doc);
  assert.strictEqual(doc.languageId, "cobol");

  // Hover on a field that comes from CUSTREC.cpy through COPY ... REPLACING.
  const hover = await until("hover", async () => {
    const h = await vscode.commands.executeCommand(
      "vscode.executeHoverProvider", doc.uri, at(doc, "CUST-MONTH-CNT"));
    const t = h && hoverText(h);
    return t && t.includes("Offset") ? t : null;
  });
  assert.ok(hover.includes("**Offset 52, 2 bytes**"), hover);
  assert.ok(hover.includes("CUST-HIST, which occurs 12 times"), hover);
  console.log("hover ok:", hover.split("\n").find((l) => l.includes("Offset")));

  // Go to definition of the same name lands in the copybook.
  const defs = await vscode.commands.executeCommand(
    "vscode.executeDefinitionProvider", doc.uri, at(doc, "CUST-MONTH-CNT"));
  const target = defs[0].uri || defs[0].targetUri;
  assert.ok(target.fsPath.endsWith("CUSTREC.cpy"), target.fsPath);
  console.log("definition ok:", path.basename(target.fsPath));

  // A clean program has no diagnostics; a broken one has two.
  assert.deepStrictEqual(vscode.languages.getDiagnostics(doc.uri), []);
  const broken = await vscode.workspace.openTextDocument(path.join(root, "broken.cbl"));
  await vscode.window.showTextDocument(broken);
  const diags = await until("diagnostics", () => {
    const d = vscode.languages.getDiagnostics(broken.uri);
    return d.length >= 2 ? d : null;
  });
  console.log("diagnostics ok:", diags.map((d) => d.message).join(" | "));

  // Changing the binary-size setting moves offsets in the open program.
  const bins = await vscode.workspace.openTextDocument(path.join(root, "binsizes.cbl"));
  await vscode.window.showTextDocument(bins);
  const sizeOf = async (word) => {
    const h = await vscode.commands.executeCommand(
      "vscode.executeHoverProvider", bins.uri, at(bins, word));
    const m = /\*\*Offset \d+, (\d+) bytes?\*\*/.exec(hoverText(h || []));
    return m ? Number(m[1]) : null;
  };
  // PIC 9 COMP takes 1 byte under 1-2-4-8 and 2 bytes under 2-4-8.
  const before = await until("binsizes hover", () => sizeOf(" U1 "));
  assert.strictEqual(before, 1);
  await vscode.workspace.getConfiguration("cobls")
    .update("binarySize", "2-4-8", vscode.ConfigurationTarget.Global);
  const after = await until("size to change", async () => {
    const v = await sizeOf(" U1 ");
    return v === 2 ? v : null;
  });
  console.log("binarySize setting ok: U1 size", before, "->", after);

  const symbols = await vscode.commands.executeCommand(
    "vscode.executeDocumentSymbolProvider", doc.uri);
  assert.ok(symbols && symbols.length > 0, "no symbols");
  console.log("symbols ok:", symbols.map((s) => s.name).join(", "));
};
