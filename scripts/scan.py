"""Scan Lean sources for constructs that can bypass the kernel. Comments and strings are ignored.
Usage: python3 scripts/scan.py DIR_OR_FILE..."""
import collections, os, re, sys

BAD = re.compile(r"\b(sorry|admit|native_decide|sorryAx|ofReduceBool|ofReduceNat|trustCompiler|skipKernelTC|"
                 r"bv_decide|implemented_by|unsafe|unsafeCast|extern|addDeclWithoutChecking)\b|\+native\b|\bnative\s*:=\s*true|^\s*(?:private\s+|protected\s+)?axiom\b", re.M)

def strip(s):
    out, i, depth = [], 0, 0
    while i < len(s):
        two = s[i:i + 2]
        if two == "/-": depth += 1; i += 2
        elif two == "-/" and depth: depth -= 1; i += 2
        elif depth: out.append("\n" if s[i] == "\n" else ""); i += 1
        elif two == "--":
            while i < len(s) and s[i] != "\n": i += 1
        elif s[i:i + 3] == "'\"'": i += 3
        elif s[i:i + 4] == "'\\\"'": i += 4
        elif s[i] == '"':
            i += 1
            while i < len(s) and s[i] != '"':
                if s[i] == "\n": out.append("\n")
                i += 2 if s[i] == "\\" else 1
            i += 1
        else: out.append(s[i]); i += 1
    return "".join(out)

files = []
for a in sys.argv[1:]:
    if os.path.isfile(a): files.append(a)
    for d, dirs, fs in os.walk(a):
        dirs[:] = [x for x in dirs if x != ".lake"]
        files += [os.path.join(d, f) for f in fs if f.endswith(".lean")]
hits = collections.Counter()
for f in sorted(files):
    s = strip(open(f, encoding="utf-8").read())
    for m in BAD.finditer(s):
        hits[m.group(0).strip()] += 1
        print(f"{f}:{s.count(chr(10), 0, m.start()) + 1}: {m.group(0).strip()}")
print(f"{len(files)} files, hits: {dict(hits)}")
sys.exit(bool(hits))
