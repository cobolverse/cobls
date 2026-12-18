// Starts a real VS Code with this extension and runs test/suite.js in it.
// The server is ../../target/release/cobls unless COBLS_PATH says otherwise.
const path = require("path");
const fs = require("fs");
const os = require("os");
const { runTests } = require("@vscode/test-electron");

async function main() {
  const ext = path.resolve(__dirname, "..");
  const corpus = path.resolve(ext, "../../tests/corpus");
  const server = process.env.COBLS_PATH || path.resolve(ext, "../../target/release/cobls");
  const user = fs.mkdtempSync(path.join(os.tmpdir(), "cobls-vscode-"));
  fs.mkdirSync(path.join(user, "User"), { recursive: true });
  fs.writeFileSync(
    path.join(user, "User", "settings.json"),
    JSON.stringify({ "cobls.path": server, "cobls.binarySize": "1-2-4-8" })
  );
  await runTests({
    version: process.env.VSCODE_VERSION || "stable",
    extensionDevelopmentPath: ext,
    extensionTestsPath: path.join(__dirname, "suite.js"),
    launchArgs: [corpus, "--disable-extensions", "--user-data-dir", user, "--disable-gpu", "--no-sandbox"],
  });
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
