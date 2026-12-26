// The VS Code side of cobls: start the server, hand it the settings.
import * as fs from "fs";
import * as path from "path";
import { ExtensionContext, workspace, window } from "vscode";
import {
  LanguageClient,
  LanguageClientOptions,
  ServerOptions,
  TransportKind,
} from "vscode-languageclient/node";
import { registerCobrewind } from "./cobrewind";
import { registerCoverage } from "./coverage";

let client: LanguageClient | undefined;

function serverPath(context: ExtensionContext): string {
  const configured = workspace.getConfiguration("cobls").get<string>("path");
  if (configured) {
    return configured;
  }
  const exe = process.platform === "win32" ? "cobls.exe" : "cobls";
  const bundled = context.asAbsolutePath(path.join("server", exe));
  return fs.existsSync(bundled) ? bundled : exe;
}

function settings() {
  const c = workspace.getConfiguration("cobls");
  return {
    copybookPaths: c.get<string[]>("copybookPaths", []),
    extensions: c.get<string>("extensions", "none"),
    binarySize: c.get<string>("binarySize", "1-2-4-8"),
  };
}

export async function activate(context: ExtensionContext): Promise<void> {
  registerCobrewind(context);
  registerCoverage(context);
  const command = serverPath(context);
  const serverOptions: ServerOptions = {
    run: { command, args: ["--stdio"], transport: TransportKind.stdio },
    debug: { command, args: ["--stdio"], transport: TransportKind.stdio },
  };
  const clientOptions: LanguageClientOptions = {
    documentSelector: [
      { scheme: "file", language: "cobol" },
      { scheme: "file", language: "COBOL" },
      { scheme: "file", pattern: "**/*.{cbl,cob,cpy,CBL,COB,CPY}" },
    ],
    initializationOptions: settings(),
    synchronize: { configurationSection: "cobls" },
  };
  client = new LanguageClient("cobls", "cobls", serverOptions, clientOptions);
  try {
    await client.start();
  } catch (e) {
    window.showErrorMessage(
      `cobls could not start (${command}). Install it with \`cargo install --git https://github.com/cobolverse/cobls\` or set cobls.path. ${e}`
    );
  }
}

export async function deactivate(): Promise<void> {
  await client?.stop();
}
