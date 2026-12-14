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

export PYO3_USE_ABI3_FORWARD_COMPATIBILITY=1

echo "==> [1/14] Running zero-float workspace Clippy, wasm32 checks, workspace tests, and normvm-py tests"
bash scripts/verify_rust_wasm.sh --workspace-tests

echo "==> [2/14] Running Rust CLI golden fixtures"
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures fixtures/week_01.json
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures-c1 fixtures/cluster_1.json
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures-c2 fixtures/cluster_2.json

echo "==> [3/14] Auditing Lean 4 kernel sources (soundness & escape-hatch check)"
python3 scripts/audit_lean.py --self-test
python3 scripts/audit_lean.py

echo "==> [4/14] Building Lean 4 kernel, running theorem verifiers, and verifying kernel axioms"
(cd lean && lake build)
./lean/.lake/build/bin/normvm-lean-cli --verify-core-v2
./lean/.lake/build/bin/normvm-lean-cli --verify-c1
./lean/.lake/build/bin/normvm-lean-cli --verify-c2
./lean/.lake/build/bin/normvm-lean-cli --verify-sgb2
python3 scripts/verify_lean_axioms.py --self-test
python3 scripts/verify_lean_axioms.py

echo "==> [5/14] Running RDG / StBerG / § 203 StGB compliance linter"
python3 scripts/lint_rdg_stberg.py --self-test
python3 scripts/lint_rdg_stberg.py --discover

echo "==> [6/14] Running prose-accretion, Gate 1 guard, ablation harness, and blind oracle self-tests"
python3 scripts/check_prose_accretion.py --self-test
python3 scripts/ci_gate1_guard.py --self-test
python3 evals/ablation_harness.py --self-test
python3 scripts/run_blind_oracle.py --self-test

echo "==> [7/14] Checking bounty briefs, join instructions, and XML references"
python3 scripts/sync_bounty_briefs.py --check

echo "==> [8/14] Validating cluster manifests and bounty packs against Draft 2020-12 JSON Schemas"
if ! python3 -c "import jsonschema" >/dev/null 2>&1; then
  echo "ERROR: Python package 'jsonschema' is required for stage [8/14]." >&2
  echo "Install the pinned validator with: python3 -m pip install jsonschema==4.23.0" >&2
  exit 1
fi
python3 scripts/validate_schemas.py

echo "==> [9/14] Verifying public progress atlas, doc metrics, repo paths, and CSP"
python3 scripts/verify_progress_atlas_public.py --self-test
python3 scripts/verify_progress_atlas_public.py
python3 scripts/verify_site_csp.py --self-test
python3 scripts/verify_site_csp.py site

echo "==> [10/14] Auditing HTML semantic landmarks, skip links, focusable scroll regions & air-gapped CSP"
python3 scripts/audit_html_a11y_csp.py --self-test
python3 scripts/audit_html_a11y_csp.py

echo "==> [11/14] Verifying explorer canonical reflow CSS parity and 320px reflow"
python3 scripts/verify_explorer_reflow.py

echo "==> [12/14] Auditing GitHub Actions SHA pinning"
python3 scripts/audit_actions_sha_pinning.py --self-test
python3 scripts/audit_actions_sha_pinning.py

echo "==> [13/14] Auditing Lean cluster witnesses"
python3 scripts/audit_lean.py --root clusters --check-witnesses

echo "==> [14/14] Verifying architectural invariants and CI workflow parity"
python3 scripts/verify_architectural_invariants.py

echo "PUBLIC_VERIFICATION_PASS"
