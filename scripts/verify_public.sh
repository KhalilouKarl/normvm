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

echo "==> [1/7] Enforcing zero-float Clippy lints on normvm-core"
cargo clippy --manifest-path crates/Cargo.toml -p normvm-core --all-targets -- -D clippy::float_arithmetic -D clippy::float_cmp

echo "==> [2/7] Running Rust workspace tests (crates/Cargo.toml)"
cargo test --release --workspace --manifest-path crates/Cargo.toml

echo "==> [3/7] Running Rust CLI golden fixtures"
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures fixtures/week_01.json
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures-c1 fixtures/cluster_1.json
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures-c2 fixtures/cluster_2.json

echo "==> [4/7] Auditing Lean 4 kernel sources (soundness & escape-hatch check)"
python3 scripts/audit_lean.py

echo "==> [5/7] Building Lean 4 kernel and running theorem verifiers"
(cd lean && lake build)
./lean/.lake/build/bin/normvm-lean-cli --verify-core-v2
./lean/.lake/build/bin/normvm-lean-cli --verify-c1
./lean/.lake/build/bin/normvm-lean-cli --verify-c2

echo "==> [6/7] Running RDG / StBerG / § 203 StGB compliance linter"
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

echo "==> [7/7] Verifying site Content-Security-Policy (connect-src 'none')"
python3 scripts/verify_site_csp.py --self-test
python3 scripts/verify_site_csp.py site

echo "PUBLIC_VERIFICATION_PASS"
