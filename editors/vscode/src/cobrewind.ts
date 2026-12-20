// The cobrewind debugger: VS Code starts `cobrewind dap`, which records the
// program once (cobol2rust --trace) and replays the recording, so the
// reverse buttons, data breakpoints ("Break on Value Change") and the
// Debug Console's `who NAME` all work on COBOL.
// https://github.com/cobolverse/cobrewind
import * as vscode from "vscode";

const TYPE = "cobrewind";

/** The command line that starts cobrewind's debug adapter. */
export function adapterCommand(): { command: string; args: string[] } {
  const c = vscode.workspace.getConfiguration("cobls.cobrewind");
  const configured = (c.get<string>("path") || "").trim();
  const python = (c.get<string>("python") || "").trim() ||
    (process.platform === "win32" ? "python" : "python3");
  if (!configured) {
    return { command: "cobrewind", args: ["dap"] };
  }
  if (configured.toLowerCase().endsWith(".py")) {
    return { command: python, args: [configured, "dap"] };
  }
  return { command: configured, args: ["dap"] };
}

class Factory implements vscode.DebugAdapterDescriptorFactory {
  createDebugAdapterDescriptor(): vscode.ProviderResult<vscode.DebugAdapterDescriptor> {
    const { command, args } = adapterCommand();
    return new vscode.DebugAdapterExecutable(command, args);
  }
}

class Configs implements vscode.DebugConfigurationProvider {
  // F5 with no launch.json: debug the COBOL file in the editor.
  resolveDebugConfiguration(
    _folder: vscode.WorkspaceFolder | undefined,
    config: vscode.DebugConfiguration
  ): vscode.ProviderResult<vscode.DebugConfiguration> {
    if (!config.type && !config.request && !config.name) {
      const doc = vscode.window.activeTextEditor?.document;
      if (!doc || doc.languageId.toLowerCase() !== "cobol") {
        return undefined;
      }
      config.type = TYPE;
      config.request = "launch";
      config.name = "cobrewind: record and debug";
      config.program = doc.fileName;
      config.stopOnEntry = true;
    }
    if (!config.program && !config.trace) {
      const doc = vscode.window.activeTextEditor?.document;
      if (doc && doc.languageId.toLowerCase() === "cobol") {
        config.program = doc.fileName;
      } else {
        vscode.window.showErrorMessage(
          "cobrewind needs \"program\" (a COBOL source) or \"trace\" in the launch configuration.");
        return undefined;
      }
    }
    if (!config.cobol2rust) {
      const c2r = (vscode.workspace.getConfiguration("cobls.cobrewind")
        .get<string>("cobol2rust") || "").trim();
      if (c2r) {
        config.cobol2rust = c2r;
      }
    }
    return config;
  }
}

export function registerCobrewind(context: vscode.ExtensionContext): void {
  context.subscriptions.push(
    vscode.debug.registerDebugAdapterDescriptorFactory(TYPE, new Factory()),
    vscode.debug.registerDebugConfigurationProvider(TYPE, new Configs())
  );
}
