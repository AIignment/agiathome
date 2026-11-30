#!/usr/bin/env bash
set -euo pipefail

python3 - <<'PYEOF'
import pathlib, re, sys

errors = []

forbidden = re.compile(r"\b(sorry|admit|axiom|native_decide)\b")
root = pathlib.Path("lean/ProofMath/Problems")
imports = pathlib.Path("lean/ProofMath.lean").read_text(encoding="utf-8")
files = sorted(root.rglob("*.lean"))
for p in files:
    m = forbidden.search(p.read_text(encoding="utf-8"))
    if m:
        errors.append(f"{p}: forbidden token '{m.group(1)}'")
    module = "ProofMath." + ".".join(p.relative_to("lean/ProofMath").with_suffix("").parts)
    if f"import {module}\n" not in imports + "\n":
        errors.append(f"{p}: not imported by lean/ProofMath.lean (add 'import {module}')")

if errors:
    print("REJECTED:\n  " + "\n  ".join(errors), file=sys.stderr)
    sys.exit(1)
print(f"ACCEPTED (static check): {len(files)} Lean files clean")
PYEOF

if command -v lake >/dev/null 2>&1 && find lean/ProofMath/Problems -name '*.lean' | grep -q .; then
  (cd lean && lake exe cache get && lake build)
fi
