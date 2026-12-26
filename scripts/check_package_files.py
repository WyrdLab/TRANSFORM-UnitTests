#!/usr/bin/env python3
"""Package-structure and language check for the TRANSFORM library.

A folder of a Modelica library is a package only if it holds a package.mo.
A folder under TRANSFORM/ that holds Modelica files (*.mo) or a package.order
but no package.mo is loaded by no tool: its classes cannot be used, and the
folder is dead code that looks alive. Eight such folders were removed in
TRANSFORM 1.4.0; this check keeps new ones from appearing.

Folders under TRANSFORM/Resources are not packages and are skipped.

It also reads the Modelica files for three faults that Dymola and OpenModelica
accept without a message, but stricter tools refuse (sections of the Modelica
specification 3.7):
  - a byte order mark at the start of the file (13.4, deprecated)
  - "each" in the modifier of a component that is not an array (7.2.5)
  - an Evaluate annotation on a variable that is not a parameter or constant
    (18.6)
The text is searched, not compiled, so it does not know what a type is:
  - a component whose type is itself an array (type V3 = Real[3]) is reported
    although its "each" is right; write the dimension at the component
  - an "each" is not looked for in nested modifiers, extends clauses, short
    classes, redeclarations, or after the first component of a list

Exit codes:
  0  nothing found
  1  one or more folders or files have a fault (each is printed)
  2  setup error (no TRANSFORM folder)

Python 3, standard library only.
"""

import argparse
import re
import sys
from pathlib import Path


def orphan_folders(root: Path):
    """Folders under root that hold *.mo files or a package.order but no package.mo."""
    found = []
    for folder in sorted(p for p in [root, *root.rglob("*")] if p.is_dir()):
        rel = folder.relative_to(root)
        if rel.parts and rel.parts[0] == "Resources":
            continue
        has_mo = any(f.suffix == ".mo" for f in folder.iterdir() if f.is_file())
        has_order = (folder / "package.order").is_file()
        if (has_mo or has_order) and not (folder / "package.mo").is_file():
            found.append(rel)
    return found


COMMENT_OR_STRING = re.compile(r'"(?:\\.|[^"\\])*"|//[^\n]*|/\*.*?\*/', re.S)
TOKEN = re.compile(r"[()\[\]{};]|\b(?:equation|algorithm|public|protected|each)\b")
COMPONENT = re.compile(r"[\w.]+\s*(\[[^\]]*\])?\s+\w+\s*(\[[^\]]*\])?\s*$")
NOT_A_COMPONENT = re.compile(r"\b(?:extends|constrainedby)\s+[\w.]+\s*$")
EVALUATE = re.compile(r"\bannotation\s*\(.*?\b(Evaluate)\s*=", re.S)
MAY_HAVE_EVALUATE = re.compile(r"\b(?:parameter|constant|type)\b")


def language_faults(text: str):
    """(line, message) for each fault in the text of one Modelica file."""
    found = []
    if text.startswith("\ufeff"):
        found.append((1, "byte order mark at the start of the file"))
        text = text[1:]
    # Same length and lines, but no text of comments and strings.
    code = COMMENT_OR_STRING.sub(lambda m: re.sub(r"[^\n]", " ", m.group(0)), text)

    def report(pos, message):
        found.append((code.count("\n", 0, pos) + 1, message))

    start, opened = 0, []  # start of the declaration, positions of its open brackets
    for t in TOKEN.finditer(code):
        token = t.group(0)
        if token in "([{":
            opened.append(t.start())
        elif token in ")]}":
            if opened:
                opened.pop()
        elif token == "each":
            head = code[start:opened[0]] if len(opened) == 1 else ""
            component = COMPONENT.search(head)
            if component and not any(component.groups()) and not NOT_A_COMPONENT.search(head):
                report(t.start(), "'each' on a component that is not an array")
        elif not opened:
            statement = code[start:t.start()]
            m = EVALUATE.search(statement) if token == ";" else None
            if m and not MAY_HAVE_EVALUATE.search(statement):
                report(start + m.start(1), "Evaluate on a variable that is not a parameter or constant")
            start = t.end()
    return sorted(found)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--library", default=str(Path(__file__).resolve().parents[2] / "TRANSFORM-Library"),
                    help="TRANSFORM-Library checkout (holds TRANSFORM/); default ../TRANSFORM-Library")
    a = ap.parse_args(argv)
    root = Path(a.library) / "TRANSFORM"
    if not (root / "package.mo").is_file():
        print(f"SETUP ERROR: no TRANSFORM/package.mo under {a.library}")
        return 2
    bad = orphan_folders(root)
    if bad:
        print(f"FAIL: {len(bad)} folder(s) hold Modelica files or a package.order but no package.mo "
              "(no tool loads them):")
        for rel in bad:
            print(f"  TRANSFORM/{rel.as_posix()}")
    faults = [(f.relative_to(root), n, text) for f in sorted(root.rglob("*.mo"))
              for n, text in language_faults(f.read_text(encoding="utf-8", errors="replace"))]
    if faults:
        print(f"FAIL: {len(faults)} place(s) that stricter Modelica tools refuse:")
        for rel, n, text in faults:
            print(f"  TRANSFORM/{rel.as_posix()}:{n}: {text}")
    if bad or faults:
        return 1
    print("PASS: every TRANSFORM folder with Modelica files or a package.order has a package.mo, "
          "and no file has a language fault this script looks for")
    return 0


if __name__ == "__main__":
    sys.exit(main())
