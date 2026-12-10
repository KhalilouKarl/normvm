#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if ! command -v lake >/dev/null 2>&1 && [ -d "${HOME}/.elan/bin" ]; then
  export PATH="${HOME}/.elan/bin:${PATH}"
fi
if ! command -v cargo >/dev/null 2>&1 && [ -d "/opt/cargo/bin" ]; then
  export PATH="/opt/cargo/bin:${PATH}"
fi

echo "==> [1/6] Running Rust workspace tests (crates/Cargo.toml)"
cargo test --release --workspace --manifest-path crates/Cargo.toml

echo "==> [2/6] Running Rust CLI golden fixtures"
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures fixtures/week_01.json
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures-c1 fixtures/cluster_1.json
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures-c2 fixtures/cluster_2.json

echo "==> [3/6] Auditing Lean 4 kernel sources (0 sorry / 0 Float / 0 native_decide)"
python3 - <<'PY'
import pathlib, re, sys

patterns = {
    "sorry": re.compile(r"\bsorry\b"),
    "Float": re.compile(r"\bFloat\b"),
    "native_decide": re.compile(r"\bnative_decide\b"),
    "axiom": re.compile(r"(?m)^\s*axiom\b"),
    "admit": re.compile(r"\badmit\b"),
}
lean_files = sorted(pathlib.Path("lean/NormVM").rglob("*.lean"))
if not lean_files:
    print("ERROR: no .lean files found in lean/NormVM", file=sys.stderr)
    sys.exit(1)

violations = []
total_lines = 0
for path in lean_files:
    text = path.read_text(encoding="utf-8")
    total_lines += len(text.splitlines())
    for label, rx in patterns.items():
        hits = len(rx.findall(text))
        if hits:
            violations.append(f"{path}: {hits} {label}")

if violations:
    print("ERROR: Lean kernel source audit failed:\n  " + "\n  ".join(violations), file=sys.stderr)
    sys.exit(1)

print(f"LEAN_AUDIT_PASS files={len(lean_files)} lines={total_lines} sorry=0 Float=0 native_decide=0 axiom=0 admit=0")
PY

echo "==> [4/6] Building Lean 4 kernel and running theorem verifiers"
(cd lean && lake build)
./lean/.lake/build/bin/normvm-lean-cli --verify-core-v2
./lean/.lake/build/bin/normvm-lean-cli --verify-c1
./lean/.lake/build/bin/normvm-lean-cli --verify-c2

echo "==> [5/6] Running RDG / StBerG / § 203 StGB compliance linter"
python3 scripts/lint_rdg_stberg.py --self-test
LINT_TARGETS=(
  "README.md"
  "PRESS_KIT.md"
  "NOTICE"
  "AGENTS.md"
  "site/index.html"
)
if [ -f "site/about.html" ]; then
  LINT_TARGETS+=("site/about.html")
fi
if [ -f "site/de/index.html" ]; then
  LINT_TARGETS+=("site/de/index.html")
fi
if [ -f "site/de/about.html" ]; then
  LINT_TARGETS+=("site/de/about.html")
fi
python3 scripts/lint_rdg_stberg.py "${LINT_TARGETS[@]}"

echo "==> [6/6] Verifying explorer canonical reflow CSS parity and 320px reflow"
python3 scripts/verify_explorer_reflow.py

echo "PUBLIC_VERIFICATION_PASS"
