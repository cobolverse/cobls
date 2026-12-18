#!/usr/bin/env python3
"""Check cobls's storage layout against GnuCOBOL.

    layout_probe.py COBLS PROG.cbl [-I DIR]... [--std STD] [--binary-size SIZE]

Asks `cobls layout --tsv` for every data item's offset and size, then builds
a copy of the program whose PROCEDURE DIVISION measures the same items with
cobc (ADDRESS OF item minus ADDRESS OF its record, and LENGTH OF item), runs
it and compares. Prints one line per mismatch; exit 1 if there are any,
2 if the probe could not be built (cobc rejected the program, say).
Only the first program in the file is probed; LINKAGE items have no storage.
"""
import os, re, subprocess, sys, tempfile

def main():
    args = sys.argv[1:]
    cobls, prog = args[0], args[1]
    incs, std, binsize = [], None, None
    i = 2
    while i < len(args):
        if args[i] == "-I":
            incs.append(args[i + 1]); i += 2
        elif args[i] == "--std":
            std = args[i + 1]; i += 2
        elif args[i] == "--binary-size":
            binsize = args[i + 1]; i += 2
        else:
            sys.exit("unknown argument " + args[i])
    cmd = [cobls, "layout", "--tsv", prog]
    for d in incs:
        cmd += ["-I", d]
    if binsize:
        cmd += ["--binary-size", binsize]
    rows = []
    out = subprocess.run(cmd, capture_output=True, text=True)
    first = None
    for line in out.stdout.splitlines():
        p, section, level, name, off, size, occ, unknown, dims, quirk = line.split("\t")
        first = first or p
        if p != first or section == "LINKAGE" or unknown == "1" or section == "SCREEN":
            continue
        rows.append((section, int(level), name, int(off), int(size), int(dims), quirk))
    if not rows:
        print(f"{prog}: nothing to probe")
        return 0

    src = open(prog, encoding="latin-1").read()
    free = bool(re.search(r">>\s*SOURCE\s+(FORMAT\s+)?(IS\s+)?FREE", src, re.I)) or bool(
        re.search(r"(?im)^\S", src) and not re.search(r"(?im)^.{6}[ *]", src))
    lines = src.split("\n")
    def code(l):
        return l if free else (l[7:72] if len(l) > 7 and l[6] not in "*/" else "")
    pd = next((n for n, l in enumerate(lines) if re.match(r"\s*PROCEDURE\s+DIVISION\b", code(l), re.I)), None)
    if pd is None:
        print(f"{prog}: no PROCEDURE DIVISION"); return 2
    # stop at END PROGRAM of the first program, if a second follows
    ind = "" if free else "       "
    ws_items = [
        "01 COBLS-BASEP USAGE POINTER.",
        "01 COBLS-BASEN REDEFINES COBLS-BASEP PIC 9(18) COMP-5.",
        "01 COBLS-XP USAGE POINTER.",
        "01 COBLS-XN REDEFINES COBLS-XP PIC 9(18) COMP-5.",
        "01 COBLS-DIFF PIC 9(9).",
        "01 COBLS-LEN PIC 9(9).",
    ]
    data = lines[:pd]
    ws = next((n for n, l in enumerate(data) if re.match(r"\s*WORKING-STORAGE\s+SECTION", code(l), re.I)), None)
    if ws is not None:
        data[ws + 1:ws + 1] = [ind + x for x in ws_items]
    else:
        at = next((n for n, l in enumerate(data) if re.match(r"\s*(LOCAL-STORAGE|LINKAGE|SCREEN)\s+SECTION", code(l), re.I)), len(data))
        block = [ind + "WORKING-STORAGE SECTION."] + [ind + x for x in ws_items]
        if not any(re.match(r"\s*DATA\s+DIVISION", code(l), re.I) for l in data):
            block = [ind + "DATA DIVISION."] + block
        data[at:at] = block
    proc = [] if free else ["       >>SOURCE FORMAT FREE"]
    proc.append("PROCEDURE DIVISION.")
    recs = {}
    for section, level, name, off, size, dims, quirk in rows:
        parts = name.split(" OF ")
        # the record is the outermost data name (an FD name is not data)
        chain = parts if section != "FILE" else parts[:-1]
        rec = chain[-1]
        subs = "" if dims == 0 else "(" + ", ".join(["1"] * dims) + ")"
        qual = " OF ".join(chain)
        proc += [
            f"    SET COBLS-BASEP TO ADDRESS OF {rec}",
            f"    SET COBLS-XP TO ADDRESS OF {qual}{subs}",
            "    COMPUTE COBLS-DIFF = COBLS-XN - COBLS-BASEN",
            f"    MOVE LENGTH OF {qual}{subs} TO COBLS-LEN",
            f'    DISPLAY "{name}|" COBLS-DIFF "|" COBLS-LEN',
        ]
    proc.append("    STOP RUN.")
    probe = "\n".join(data + proc) + "\n"
    with tempfile.TemporaryDirectory() as tmp:
        base = os.path.splitext(os.path.basename(prog))[0]
        pf = os.path.join(tmp, base + "-probe.cbl")
        open(pf, "w", encoding="latin-1").write(probe)
        exe = os.path.join(tmp, "probe")
        cc = ["cobc", "-x", "-w", "-o", exe, pf, "-I", os.path.dirname(os.path.abspath(prog))]
        if free:
            # cobc 3.1 does not see a >>SOURCE directive that starts in column 1
            cc.insert(1, "-free")
        for d in incs:
            cc += ["-I", d]
        if std:
            cc.append("-std=" + std)
        r = subprocess.run(cc, capture_output=True, text=True)
        if r.returncode != 0:
            print(f"{prog}: cobc rejected the probe:\n{r.stderr[:2000]}")
            return 2
        r = subprocess.run([exe], capture_output=True, text=True, timeout=30)
    got = {}
    for l in r.stdout.splitlines():
        if l.count("|") == 2:
            n, d, s = l.split("|")
            got[n] = (int(d), int(s))
    bad = 0
    for section, level, name, off, size, dims, quirk in rows:
        g = got.get(name)
        if g is None:
            print(f"{prog}: {name}: no output from the probe"); bad += 1
        elif quirk == "odo" and g[0] == off:
            pass  # LENGTH OF gives the current size; cobls gives the largest
        elif quirk == "float-edited" and g == (off, size - 1):
            pass  # GnuCOBOL 3.1 is a byte short on floating-point edited items
        elif g != (off, size):
            print(f"{prog}: {name}: cobls offset {off} size {size}, cobc offset {g[0]} size {g[1]}"); bad += 1
    print(f"{prog}: {len(rows) - bad}/{len(rows)} items agree" + (f" (std={std})" if std else ""))
    return 1 if bad else 0

if __name__ == "__main__":
    sys.exit(main())
