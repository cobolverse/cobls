# cobls

**[cobolverse.github.io/cobls](https://cobolverse.github.io/cobls/)**: point at a field and see where its bytes are.

A COBOL language server built on [cobfront](https://github.com/cobolverse/cobfront).
Hover over any data item and it tells you where that item sits in its record,
byte by byte. Go-to-definition follows names into copybooks, `REPLACING`
included.

```cobol
10 :P:-MONTH-CNT PIC 9(4) COMP.
```
**Offset 52, 2 bytes** · bytes 53–54 of CUST-REC (120 bytes)

Inside CUST-HIST, which occurs 12 times every 6 bytes: in occurrence *n* this
item is at offset 52 + 6·(*n*−1).

Binary: 4 digits, unsigned. Big-endian two's complement binary. `|b|b|`

*(That is the real hover for `CUST-MONTH-CNT` in
[tests/corpus/layout.cbl](tests/corpus/layout.cbl), which gets the field from
[CUSTREC.cpy](tests/corpus/CUSTREC.cpy) through `COPY CUSTREC REPLACING ==:P:== BY ==CUST==`.)*

## What it does

- **Hover on a data item:** offset and size within its record, the bytes it
  covers, what `REDEFINES` it overlays, where each occurrence of a table lands,
  how the value is stored (zoned, packed, big- or little-endian binary, float,
  national), and a byte map such as `|d d|d d|d s|` for COMP-3.
  A group shows a table of its children with offsets.
- **Usages:** DISPLAY, BINARY/COMP/COMP-4, COMP-5, COMP-X, COMP-3/PACKED-DECIMAL,
  COMP-6, COMP-1/COMP-2/FLOAT-*, BINARY-CHAR/SHORT/LONG/DOUBLE, INDEX, POINTER,
  NATIONAL, `SIGN SEPARATE`, inherited group usage, `OCCURS` (also
  `DEPENDING ON`, laid out at its maximum), `REDEFINES`, level 66 `RENAMES`,
  88 and 78.
- **Hover elsewhere:** paragraphs and sections (how often they are named),
  files (ASSIGN and record sizes), index names, `COPY` statements (the file
  it found and the `REPLACING` pairs).
- **Go to definition, find references, highlight:** data names with `OF`/`IN`
  qualification, paragraphs and sections, files, index names. On a `COPY`
  statement it opens the copybook.
- **Diagnostics:** everything cobfront reports, such as a missing copybook or
  an undefined name, placed on the offending word. Problems inside a copybook
  show on the `COPY` line.
- **Outline:** records with level, picture, offset and size; sections,
  paragraphs, files.
- **Copybooks on their own:** open a `.cpy` and hovers work. If one of your
  open programs copies it, cobls uses that program's view (so the offsets are
  real ones). If not, it wraps the copybook in a scratch program, and tags like
  `:P:` are left as written.
- Fixed and free format, tabs, open-but-unsaved copybooks.

## Are the offsets right?

They are checked against GnuCOBOL. `tools/layout_probe.py` turns a program
into one that prints `ADDRESS OF item - ADDRESS OF record` and `LENGTH OF item`
for every item, runs it with `cobc`, and compares the result with cobls.
`tools/check.sh` runs that over the test corpus under `-std=default`, `ibm` and
`mf`, over cobfront's own test programs, and over fresh
[crustsmith](https://github.com/cobolverse/crustsmith) programs, and also checks
that every name in those programs resolves to its definition.

Last local run (GnuCOBOL 3.1.2): every item agreed, more than 2,000 items
across the corpus, cobfront's tests and 100 crustsmith programs. The CI runs
the same script on each push.

## Settings

| Setting | Default | What it does |
|---|---|---|
| `cobls.copybookPaths` | `["copybooks", "copy", "cpy"]` | Where to look for copybooks after the program's own directory, relative to the workspace. `$COBCPY` is searched too. |
| `cobls.binarySize` | `1-2-4-8` | Bytes for a BINARY/COMP item of *n* digits. `1-2-4-8` is GnuCOBOL's default, `2-4-8` is IBM (`-std=ibm`), `1--8` is the fewest bytes that fit (`-std=mf`). |
| `cobls.extensions` | `none` | Extra syntax for cobfront: `none`, `ferrobol`, `cobol2rust` or `all`. |
| `cobls.path` | | The server binary, if not the bundled one or `cobls` on PATH. |
| `cobls.cobrewind.path` | | [cobrewind](https://github.com/cobolverse/cobrewind)'s `cobrewind.py` (or a command), for time-travel debugging. Empty: `cobrewind` on PATH. |
| `cobls.cobrewind.cobol2rust` | | `cobol2rust.py`, which cobrewind uses to record a run. |
| `cobls.cobrewind.python` | `python3` | Python for running `cobrewind.py`. |
| `cobls.coverage.cobcov` | | [cobcov](https://github.com/cobolverse/cobcov)'s `cobcov.py` (or a command), for code coverage. Empty: `cobcov` on PATH. |
| `cobls.coverage.python` | `python3` | Python for running `cobcov.py`. |
| `cobls.coverage.runArgs` | `["cutlass", "."]` | What *COBOL: Run with Coverage* runs, as cobcov arguments, in the workspace folder. For one program: `["run", "prog.cbl"]`. |
| `cobls.coverage.files` | `["**/.cobcov/report.json", "**/lcov.info"]` | Coverage files shown whenever they are written. |

Other editors take the same three settings as `initializationOptions`
(`copybookPaths`, `binarySize`, `extensions`).

**cobpkg projects.** When the workspace (or, for `cobls check` and `cobls
layout`, the file's directory or a parent) has a `cobpkg.toml`, cobls also
searches its `.cobpkg/include`, so `COPY JSON OF COBSTD` hovers and jumps to
the copybook of the version in `cobpkg.lock`. Run `cobpkg fetch` once to
create the tree. See [cobpkg](https://github.com/cobolverse/cobpkg).

## Time-travel debugging (cobrewind)

The extension also registers the `cobrewind` debugger. Press F5 in a COBOL
file (or add a launch configuration of type `cobrewind`): cobrewind builds
the program with `cobol2rust --trace`, runs it once, and lets you move
through the recorded run in both directions.

- The reverse buttons in the debug toolbar: step back, run backward to the
  previous breakpoint.
- *Break on Value Change* on a field in the Variables view, then run
  backward: you stop on the statement that last changed it, with its old
  value showing.
- Each 01 record has a `<bytes>` entry: its storage as GnuCOBOL lays it
  out, field by field.
- In the Debug Console, `who WS-TOTAL` lists every change to a field before
  the current statement (step, line, old -> new); `help` lists the rest.

It needs cobrewind, cobol2rust and rustc; see cobrewind's README. Only
programs that cobol2rust's classic backend compiles can be recorded.

## Code coverage (cobcov)

Coverage shows in VS Code's own coverage view: green and red gutters on
lines, how often each line ran, which branches were never taken (with
cobcov's names for them: `then`/`else`, `WHEN 2`, `loop body`, `AT END`),
paragraphs as declarations, and percentages per file in the explorer and
the Test Coverage panel.

- **COBOL: Run with Coverage (cobcov)** runs
  [cobcov](https://github.com/cobolverse/cobcov) (by default
  `cobcov cutlass .`: every cutlass test suite in the folder) and shows the
  result. It is also the coverage run profile in the Testing view.
- **COBOL: Show Coverage from a File** loads an lcov file or a cobcov JSON
  report from anywhere (CI artifacts too).
- A coverage file matching `cobls.coverage.files` reloads by itself when it
  is written, so `cobcov report -f json -o .cobcov/report.json` in a
  terminal updates the editor.

Run with Coverage needs cobcov, cobol2rust and rustc (and cutlass for test
suites); loading a file needs nothing.

## Install

```sh
cargo install --git https://github.com/cobolverse/cobls
```

The VS Code extension is in [editors/vscode](editors/vscode). Each CI run
uploads a `.vsix` with the Linux server inside; install it with
*Extensions: Install from VSIX…*. To build it yourself:

```sh
cd editors/vscode && npm ci && npm run compile
mkdir -p server && cp ../../target/release/cobls server/
npx vsce package --no-dependencies
```

Neovim and other LSP clients: run `cobls` (or `cobls --stdio`) for files of
type `cobol`.

## Command line

```sh
cobls layout PROG.cbl [-I DIR] [--binary-size 2-4-8]   # offset, size, item
cobls sweep PROG.cbl...                                 # resolve every name, render every hover
```

```
     0    120      01 CUST-REC group
     0      6        05 CUST-ID PIC 9(6) DISPLAY
     6     30        05 CUST-NAME PIC X(30) DISPLAY
    36      5        05 CUST-BAL PIC S9(7)V99 COMP-3
    48      6 x12    05 CUST-HIST group
    52      2          10 CUST-MONTH-CNT PIC 9(4) BINARY
```

## Not done yet

- `SYNCHRONIZED` is noted in the hover but its slack bytes are not added.
- POINTER and INDEX sizes assume a 64-bit GnuCOBOL.
- Floating-point edited pictures (`+9.9E+99`): GnuCOBOL 3.1.2 stores one
  byte less than the picture; cobls shows the picture's size and says so.
- No completion, rename, semantic highlighting or formatting.
- Only GnuCOBOL's rules are modelled. IBM Enterprise COBOL agrees on most
  layouts under `2-4-8`, but that has not been checked against a real compiler.

## License

MIT
