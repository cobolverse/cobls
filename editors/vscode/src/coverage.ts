// COBOL code coverage in VS Code's own coverage view: green and red
// gutters, branch counts and per-file percentages. It reads what cobcov
// (https://github.com/cobolverse/cobcov) writes, its JSON report (with branch
// names such as "WHEN 2" or "AT END") or any lcov file, and reloads when the
// file changes. "COBOL: Run with Coverage" runs cobcov and shows the result.
import * as cp from "child_process";
import * as fs from "fs";
import * as path from "path";
import * as vscode from "vscode";

export interface CoveredFile {
  path: string;
  lines: Map<number, number>;                       // 1-based line -> count
  branches: Map<number, { label: string; hits: number }[]>;
  declarations: { name: string; line: number; hits: number }[];
}

export interface CoverageSummary {
  source: string;
  files: number;
  lines: number;
  linesHit: number;
  branches: number;
  branchesHit: number;
  declarations: number;
  declarationsHit: number;
}

function file(p: string, files: Map<string, CoveredFile>): CoveredFile {
  let f = files.get(p);
  if (!f) {
    f = { path: p, lines: new Map(), branches: new Map(), declarations: [] };
    files.set(p, f);
  }
  return f;
}

/** lcov tracefile -> files. Relative SF paths are taken from `base`. */
export function parseLcov(text: string, base: string): CoveredFile[] {
  const files = new Map<string, CoveredFile>();
  let cur: CoveredFile | undefined;
  const fnLine = new Map<string, number>();
  for (const raw of text.split(/\r?\n/)) {
    const i = raw.indexOf(":");
    const key = i < 0 ? raw.trim() : raw.slice(0, i);
    const val = i < 0 ? "" : raw.slice(i + 1);
    if (key === "SF") {
      cur = file(path.resolve(base, val.trim()), files);
      fnLine.clear();
    } else if (!cur) {
      continue;
    } else if (key === "DA") {
      const [ln, n] = val.split(",");
      cur.lines.set(Number(ln), (cur.lines.get(Number(ln)) || 0) + Number(n));
    } else if (key === "BRDA") {
      const [ln, block, branch, taken] = val.split(",");
      const list = cur.branches.get(Number(ln)) || [];
      const label = Number(block) > 0 ? `decision ${Number(block) + 1}, branch ${Number(branch) + 1}`
        : `branch ${Number(branch) + 1}`;
      list.push({ label, hits: taken === "-" ? 0 : Number(taken) });
      cur.branches.set(Number(ln), list);
    } else if (key === "FN") {
      const c = val.indexOf(",");
      fnLine.set(val.slice(c + 1), Number(val.slice(0, c)));
    } else if (key === "FNDA") {
      const c = val.indexOf(",");
      const name = val.slice(c + 1);
      const line = fnLine.get(name);
      if (line !== undefined) {
        cur.declarations.push({ name, line, hits: Number(val.slice(0, c)) });
      }
    } else if (key === "end_of_record") {
      cur = undefined;
    }
  }
  return [...files.values()];
}

/** cobcov's JSON report (`cobcov report -f json`) -> files. */
export function parseCobcovJson(doc: any, base: string): CoveredFile[] {
  const out: CoveredFile[] = [];
  for (const f of doc.files || []) {
    const cf: CoveredFile = {
      path: path.resolve(base, f.path), lines: new Map(), branches: new Map(), declarations: [],
    };
    for (const [ln, counts] of Object.entries<number[]>(f.lines || {})) {
      cf.lines.set(Number(ln), Math.max(0, ...counts));
    }
    for (const [ln, groups] of Object.entries<any[]>(f.branches || {})) {
      const list: { label: string; hits: number }[] = [];
      for (const g of groups) {
        g.labels.forEach((label: string, k: number) => list.push({ label, hits: g.hits[k] || 0 }));
      }
      cf.branches.set(Number(ln), list);
    }
    for (const [name, p] of Object.entries<any>(f.paragraphs || {})) {
      cf.declarations.push({ name, line: p.line, hits: p.hits });
    }
    out.push(cf);
  }
  return out;
}

export function readCoverage(file: string): CoveredFile[] {
  const text = fs.readFileSync(file, "utf8");
  const base = path.dirname(file);
  if (/\.json$/i.test(file)) {
    const doc = JSON.parse(text);
    if (doc.format !== "cobcov-report") {
      throw new Error(`${file} is not a cobcov report (cobcov report -f json)`);
    }
    return parseCobcovJson(doc, base);
  }
  return parseLcov(text, base);
}

function lineRange(lines: string[] | undefined, line: number): vscode.Range {
  const text = lines?.[line - 1] ?? "";
  const start = Math.max(0, text.search(/\S/));
  return new vscode.Range(line - 1, start, line - 1, Math.max(start, text.length));
}

function details(f: CoveredFile): vscode.FileCoverageDetail[] {
  let lines: string[] | undefined;
  try {
    lines = fs.readFileSync(f.path, "utf8").split(/\r?\n/);
  } catch {
    lines = undefined;
  }
  const out: vscode.FileCoverageDetail[] = [];
  const seen = new Set<number>();
  for (const [ln, n] of [...f.lines].sort((a, b) => a[0] - b[0])) {
    const r = lineRange(lines, ln);
    const br = (f.branches.get(ln) || []).map((b) => new vscode.BranchCoverage(b.hits, r, b.label));
    out.push(new vscode.StatementCoverage(n, r, br));
    seen.add(ln);
  }
  // a branch on a line with no counted statement (lcov from other tools)
  for (const [ln, bs] of f.branches) {
    if (!seen.has(ln)) {
      const r = lineRange(lines, ln);
      out.push(new vscode.StatementCoverage(bs.some((b) => b.hits > 0), r,
        bs.map((b) => new vscode.BranchCoverage(b.hits, r, b.label))));
    }
  }
  for (const d of f.declarations) {
    out.push(new vscode.DeclarationCoverage(d.name, d.hits, lineRange(lines, d.line)));
  }
  return out;
}

export class CobolCoverage {
  private readonly controller: vscode.TestController;
  private readonly profile: vscode.TestRunProfile;
  private readonly detail = new Map<vscode.FileCoverage, vscode.FileCoverageDetail[]>();
  private readonly log: vscode.OutputChannel;
  private reloadTimer: NodeJS.Timeout | undefined;

  constructor(private readonly context: vscode.ExtensionContext) {
    this.controller = vscode.tests.createTestController("cobls.coverage", "COBOL coverage (cobcov)");
    this.profile = this.controller.createRunProfile(
      "Run with Coverage (cobcov)", vscode.TestRunProfileKind.Coverage,
      async (request, token) => { await this.runCobcov(request, token); }, true);
    this.profile.loadDetailedCoverage = async (_run, fc) => this.detail.get(fc) || [];
    this.log = vscode.window.createOutputChannel("cobcov");
    context.subscriptions.push(this.controller, this.log);
  }

  /** Show a coverage file in the coverage view. */
  publish(file: string, run?: vscode.TestRun): CoverageSummary {
    const files = readCoverage(file);
    const owned = !run;
    const r = run || this.controller.createTestRun(
      new vscode.TestRunRequest(undefined, undefined, this.profile),
      `COBOL coverage: ${path.basename(file)}`, false);
    this.detail.clear();
    const s: CoverageSummary = {
      source: file, files: 0, lines: 0, linesHit: 0, branches: 0, branchesHit: 0,
      declarations: 0, declarationsHit: 0,
    };
    for (const f of files) {
      const d = details(f);
      const fc = vscode.FileCoverage.fromDetails(vscode.Uri.file(f.path), d);
      this.detail.set(fc, d);
      r.addCoverage(fc);
      s.files++;
      s.lines += f.lines.size;
      s.linesHit += [...f.lines.values()].filter((n) => n > 0).length;
      for (const bs of f.branches.values()) {
        s.branches += bs.length;
        s.branchesHit += bs.filter((b) => b.hits > 0).length;
      }
      s.declarations += f.declarations.length;
      s.declarationsHit += f.declarations.filter((d) => d.hits > 0).length;
    }
    if (owned) {
      r.end();
    }
    return s;
  }

  private config() {
    return vscode.workspace.getConfiguration("cobls.coverage");
  }

  private cobcovCommand(): { command: string; args: string[] } {
    const c = this.config();
    const configured = (c.get<string>("cobcov") || "").trim();
    const python = (c.get<string>("python") || "").trim() ||
      (process.platform === "win32" ? "python" : "python3");
    if (!configured) {
      return { command: "cobcov", args: [] };
    }
    if (configured.toLowerCase().endsWith(".py")) {
      return { command: python, args: [configured] };
    }
    return { command: configured, args: [] };
  }

  private exec(args: string[], cwd: string, out: (s: string) => void,
               token?: vscode.CancellationToken): Promise<number> {
    const { command, args: pre } = this.cobcovCommand();
    out(`$ ${[command, ...pre, ...args].join(" ")}\r\n`);
    return new Promise((resolve, reject) => {
      const p = cp.spawn(command, [...pre, ...args], { cwd, env: process.env });
      token?.onCancellationRequested(() => p.kill());
      p.stdout.on("data", (b) => out(b.toString().replace(/\r?\n/g, "\r\n")));
      p.stderr.on("data", (b) => out(b.toString().replace(/\r?\n/g, "\r\n")));
      p.on("error", (e) => reject(new Error(
        `cobcov could not start (${command}): ${e.message}. Set cobls.coverage.cobcov to cobcov.py.`)));
      p.on("close", (code) => resolve(code ?? 1));
    });
  }

  /** Run cobcov (cobls.coverage.runArgs) in the workspace and show the result. */
  async runCobcov(request?: vscode.TestRunRequest, token?: vscode.CancellationToken,
                  folder?: string): Promise<CoverageSummary | undefined> {
    const cwd = folder || vscode.workspace.workspaceFolders?.[0]?.uri.fsPath;
    if (!cwd) {
      vscode.window.showErrorMessage("Open a folder to run COBOL coverage in.");
      return undefined;
    }
    const run = this.controller.createTestRun(
      request || new vscode.TestRunRequest(undefined, undefined, this.profile),
      "COBOL coverage (cobcov)", false);
    const out = (s: string) => {
      run.appendOutput(s);
      this.log.append(s.replace(/\r\n/g, "\n"));
    };
    const report = path.join(cwd, ".cobcov", "report.json");
    try {
      const runArgs = this.config().get<string[]>("runArgs") || ["cutlass", "."];
      await this.exec(["reset"], cwd, out, token);
      const rc = await this.exec(runArgs, cwd, out, token);
      if (rc !== 0) {
        out(`cobcov exited with ${rc}; showing the coverage it recorded\r\n`);
      }
      const rrc = await this.exec(["report", "-f", "json", "-o", report, "-f", "text"], cwd, out, token);
      if (rrc !== 0 || !fs.existsSync(report)) {
        throw new Error(`cobcov report failed (exit ${rrc}); see the cobcov output`);
      }
      return this.publish(report, run);
    } catch (e: any) {
      this.log.show(true);
      vscode.window.showErrorMessage(String(e.message || e));
      return undefined;
    } finally {
      run.end();
    }
  }

  /** Reload when a watched coverage file changes. */
  watch(): void {
    for (const glob of this.config().get<string[]>("files") || []) {
      const w = vscode.workspace.createFileSystemWatcher(glob);
      const reload = (uri: vscode.Uri) => {
        if (this.reloadTimer) {
          clearTimeout(this.reloadTimer);
        }
        this.reloadTimer = setTimeout(() => {
          try {
            this.publish(uri.fsPath);
          } catch (e: any) {
            this.log.appendLine(`could not read ${uri.fsPath}: ${e.message || e}`);
          }
        }, 300);
      };
      w.onDidCreate(reload);
      w.onDidChange(reload);
      this.context.subscriptions.push(w);
    }
  }
}

export function registerCoverage(context: vscode.ExtensionContext): CobolCoverage {
  const cov = new CobolCoverage(context);
  cov.watch();
  context.subscriptions.push(
    vscode.commands.registerCommand("cobls.coverage.load", async (file?: string) => {
      if (!file) {
        const pick = await vscode.window.showOpenDialog({
          canSelectMany: false, openLabel: "Show coverage",
          filters: { "Coverage": ["info", "lcov", "json"] },
        });
        if (!pick) {
          return undefined;
        }
        file = pick[0].fsPath;
      }
      return cov.publish(file);
    }),
    vscode.commands.registerCommand("cobls.coverage.run",
      (folder?: string) => cov.runCobcov(undefined, undefined, folder))
  );
  return cov;
}
