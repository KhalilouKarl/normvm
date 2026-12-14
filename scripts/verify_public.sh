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

echo "==> [1/18] Running zero-float workspace Clippy, wasm32 checks, workspace tests, normvm-py tests, and building release normvm-cli"
bash scripts/verify_rust_wasm.sh --workspace-tests
cargo build --release --manifest-path crates/Cargo.toml -p normvm-cli

echo "==> [2/18] Running Rust CLI golden fixtures"
CLI_BIN="${CARGO_TARGET_DIR:-./crates/target}/release/normvm-cli"
"$CLI_BIN" --fixtures fixtures/week_01.json
"$CLI_BIN" --fixtures-c1 fixtures/cluster_1.json
"$CLI_BIN" --fixtures-c2 fixtures/cluster_2.json

echo "==> [3/18] Auditing Lean 4 kernel sources (soundness & escape-hatch check)"
python3 scripts/audit_lean.py --self-test
python3 scripts/audit_lean.py

echo "==> [4/18] Building Lean 4 kernel, running theorem verifiers, and verifying kernel axioms"
(cd lean && lake build && lake build NormVM.TatbestandV2)
./lean/.lake/build/bin/normvm-lean-cli --verify-core-v2
./lean/.lake/build/bin/normvm-lean-cli --verify-c1
./lean/.lake/build/bin/normvm-lean-cli --verify-c2
./lean/.lake/build/bin/normvm-lean-cli --verify-sgb2
python3 scripts/verify_lean_axioms.py --self-test
python3 scripts/verify_lean_axioms.py

echo "==> [5/18] Running RDG / StBerG / § 203 StGB compliance linter"
python3 scripts/lint_rdg_stberg.py --self-test
python3 scripts/lint_rdg_stberg.py --discover

echo "==> [6/18] Running prose-accretion, Gate 1 guard, ablation harness, and blind oracle self-tests"
python3 scripts/check_prose_accretion.py --self-test
python3 scripts/ci_gate1_guard.py --self-test
python3 evals/ablation_harness.py --self-test
python3 evals/ablation_harness.py --verify-baseline
python3 scripts/run_blind_oracle.py --self-test

echo "==> [7/18] Running Python regression tests (tests/)"
if ! python3 -c "import jsonschema, z3" >/dev/null 2>&1; then
  echo "ERROR: Python packages 'jsonschema' and 'z3-solver' are required for local verification." >&2
  echo "Install pinned packages with: python3 -m pip install jsonschema==4.23.0 z3-solver==4.13.4.0" >&2
  exit 1
fi
set +e
UNITTEST_OUT="$(python3 -m unittest discover -s tests -v 2>&1)"
UNITTEST_RC=$?
set -e
printf '%s\n' "$UNITTEST_OUT"
if [ "$UNITTEST_RC" -ne 0 ]; then
  exit "$UNITTEST_RC"
fi
if ! printf '%s\n' "$UNITTEST_OUT" | grep -Eq '^Ran [1-9][0-9]* tests? in '; then
  echo "ERROR: expected non-zero passing Python unit tests in tests/" >&2
  exit 1
fi

echo "==> [8/18] Checking bounty briefs, join instructions, and XML references"
python3 scripts/sync_bounty_briefs.py --check

echo "==> [9/18] Validating manifests, bounty packs, statute packs, and corpus/queue JSON Schemas"
python3 scripts/validate_schemas.py

echo "==> [10/18] Verifying public progress atlas, doc metrics, repo paths, and CSP"
python3 scripts/verify_progress_atlas_public.py --self-test
python3 scripts/verify_progress_atlas_public.py
python3 scripts/verify_site_csp.py --self-test
python3 scripts/verify_site_csp.py site

echo "==> [11/18] Auditing HTML semantic landmarks, skip links, focusable scroll regions & air-gapped CSP"
python3 scripts/audit_html_a11y_csp.py --self-test
python3 scripts/audit_html_a11y_csp.py

echo "==> [12/18] Verifying explorer canonical reflow CSS parity and 320px reflow"
python3 scripts/verify_explorer_reflow.py

echo "==> [13/18] Auditing GitHub Actions SHA pinning"
python3 scripts/audit_actions_sha_pinning.py --self-test
python3 scripts/audit_actions_sha_pinning.py

echo "==> [14/18] Auditing Lean cluster witnesses"
python3 scripts/audit_lean.py --root clusters --check-witnesses

echo "==> [15/18] Running offline Z3 doctrinal bug canary battery"
python3 scripts/canary_blind_verifier.py --offline-z3

echo "==> [16/18] Running 3-way Rust/Lean/Python v2 differential fuzzer (12 specs)"
python3 scripts/fuzz_tatbestand_v2.py --specs 12

echo "==> [17/18] Verifying fail-closed architectural invariants with Lean 4"
python3 scripts/verify_architectural_invariants.py --require-full-lean

echo "==> [18/18] Running Python Playwright site quality gate against LOOP_STATE.md"
python3 scripts/verify_site_quality.py --self-test
python3 scripts/verify_site_quality.py

echo "PUBLIC_VERIFICATION_PASS"
