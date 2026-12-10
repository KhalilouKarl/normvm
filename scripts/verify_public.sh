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

echo "==> [1/9] Enforcing zero-float Clippy lints on normvm-core"
cargo clippy --manifest-path crates/Cargo.toml -p normvm-core --all-targets -- -D clippy::float_arithmetic -D clippy::float_cmp

echo "==> [2/9] Running Rust workspace tests (crates/Cargo.toml)"
cargo test --release --workspace --manifest-path crates/Cargo.toml

echo "==> [3/9] Running Rust CLI golden fixtures"
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures fixtures/week_01.json
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures-c1 fixtures/cluster_1.json
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures-c2 fixtures/cluster_2.json

echo "==> [4/9] Auditing Lean 4 kernel sources (soundness & escape-hatch check)"
python3 scripts/audit_lean.py

echo "==> [5/9] Building Lean 4 kernel and running theorem verifiers"
(cd lean && lake build)
./lean/.lake/build/bin/normvm-lean-cli --verify-core-v2
./lean/.lake/build/bin/normvm-lean-cli --verify-c1
./lean/.lake/build/bin/normvm-lean-cli --verify-c2

echo "==> [6/9] Running RDG / StBerG / § 203 StGB compliance linter"
python3 scripts/lint_rdg_stberg.py --self-test
python3 scripts/lint_rdg_stberg.py --discover

echo "==> [7/9] Checking bounty briefs, join instructions, and XML references"
python3 scripts/sync_bounty_briefs.py --check

echo "==> [8/9] Validating cluster manifests and bounty packs against Draft 2020-12 JSON Schemas"
if ! python3 -c "import jsonschema" >/dev/null 2>&1; then
  echo "ERROR: Python package 'jsonschema' is required for stage [8/9]." >&2
  echo "Install the pinned validator with: python3 -m pip install jsonschema==4.23.0" >&2
  exit 1
fi
python3 scripts/validate_schemas.py

echo "==> [9/9] Verifying public progress atlas, doc metrics, repo paths, and CSP"
python3 scripts/verify_progress_atlas_public.py --self-test
python3 scripts/verify_progress_atlas_public.py
python3 scripts/verify_site_csp.py --self-test
python3 scripts/verify_site_csp.py site

echo "PUBLIC_VERIFICATION_PASS"
