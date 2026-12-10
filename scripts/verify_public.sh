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

echo "==> [3/6] Auditing Lean 4 kernel sources (soundness & escape-hatch check)"
python3 scripts/audit_lean.py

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

echo "==> [6/6] Validating cluster manifests and bounty packs against Draft 2020-12 JSON Schemas"
if ! python3 -c "import jsonschema" >/dev/null 2>&1; then
  echo "ERROR: Python package 'jsonschema' is required for stage [6/6]." >&2
  echo "Install the pinned validator with: python3 -m pip install jsonschema==4.23.0" >&2
  exit 1
fi
python3 scripts/validate_schemas.py

echo "PUBLIC_VERIFICATION_PASS"
