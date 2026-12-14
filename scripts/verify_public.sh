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

echo "==> [1/18] Enforcing zero-float Clippy lints across workspace and checking wasm32 targets"
cargo clippy --manifest-path crates/Cargo.toml --workspace --all-targets -- -D clippy::float_arithmetic -D clippy::float_cmp
cargo check --manifest-path crates/Cargo.toml --target wasm32-unknown-unknown \
  -p normvm-wasm \
  -p normvm-wasm-banger2 \
  -p normvm-wasm-banger3 \
  -p normvm-wasm-banger4 \
  -p normvm-wasm-cluster1 \
  -p normvm-wasm-cluster2 \
  -p normvm-wasm-cluster3

echo "==> [2/18] Running Rust workspace tests (crates/Cargo.toml) and verifying normvm-py tests"
cargo test --release --workspace --manifest-path crates/Cargo.toml
PY_TEST_OUT="$(cargo test --release --manifest-path crates/Cargo.toml -p normvm-py)"
echo "$PY_TEST_OUT"
if ! printf '%s\n' "$PY_TEST_OUT" | grep -Eq 'test result: ok\. [1-9][0-9]* passed;'; then
  echo "ERROR: expected non-zero passing unit tests in normvm-py" >&2
  exit 1
fi
cargo build --release --manifest-path crates/Cargo.toml -p normvm-cli

echo "==> [3/18] Running Rust CLI golden fixtures"
CLI_BIN="${CARGO_TARGET_DIR:-./crates/target}/release/normvm-cli"
"$CLI_BIN" --fixtures fixtures/week_01.json
"$CLI_BIN" --fixtures-c1 fixtures/cluster_1.json
"$CLI_BIN" --fixtures-c2 fixtures/cluster_2.json

echo "==> [4/18] Auditing Lean 4 kernel sources (soundness & escape-hatch check)"
python3 scripts/audit_lean.py --self-test
python3 scripts/audit_lean.py

echo "==> [5/18] Building Lean 4 kernel, running theorem verifiers, and verifying kernel axioms"
(cd lean && lake build && lake build NormVM.TatbestandV2)
./lean/.lake/build/bin/normvm-lean-cli --verify-core-v2
./lean/.lake/build/bin/normvm-lean-cli --verify-c1
./lean/.lake/build/bin/normvm-lean-cli --verify-c2
./lean/.lake/build/bin/normvm-lean-cli --verify-sgb2
python3 - <<'PY'
import re, subprocess, sys

ALLOWED_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
THEOREMS = [
    "NormVM.DeonticCore.strict_defeat_blocks_undefeated",
    "NormVM.DeonticCore.kleeneAnd_negated_absorbs",
    "NormVM.HortyPrecedent.evalHortyQuery_classification",
    "NormVM.entkopplungsklausel_survives_resignation",
    "NormVM.CoreV2Witnesses.cv2_01",
    "NormVM.Cluster1Witnesses.verifyCluster1Witnesses_valid",
    "NormVM.Cluster2Witnesses.verifyCluster2Witnesses_valid",
    "NormVM.Cluster3Witnesses.verifyCluster3Witnesses_valid",
    "NormVM.Cluster4Witnesses.verifyCluster4Witnesses_eq_true",
    "NormVM.Cluster5ProcWitnesses.verifyCluster5ProcWitnesses_eq_true",
    "NormVM.InsolvencyDoctrine2026.verifyV21Sprint2All_valid",
    "NormVM.Statutes.Ustg1980.ustg19_prior_limit_one_cent_cliff",
    "NormVM.Sgb2Reform2026.sgb2_10_under_14m_always_unzumutbar",
    "NormVM.Sgb2Reform2026.sgb2_10_x_beeg_15_collision_zone_14_to_36m",
    "NormVM.Sgb2Reform2026.patched_sgb2_eliminates_elternzeit_collision",
    "NormVM.Sgb2Reform2026.patched_sgb2_missing_part_time_forces_silent",
    "NormVM.Sgb2Reform2026.vwvfg_24_missing_childcare_forces_silent_and_blocks_35a",
    "NormVM.Sgb2Reform2026.sgb2_31a4_kdu_never_reduced",
    "NormVM.Sgb2Reform2026.sgb2_31a7_total_sanction_preserves_one_euro_bridge",
    "NormVM.Sgb2Reform2026.sgb2_31a_non_vacuous",
    "NormVM.Sgb2Reform2026.verifySgb2ReformWitnesses_eq_true",
]

lean_src = "import NormVM\n" + "\n".join(f"#print axioms {t}" for t in THEOREMS) + "\n"
proc = subprocess.run(
    ["lake", "env", "lean", "--stdin"],
    cwd="lean",
    input=lean_src,
    text=True,
    capture_output=True,
)
if proc.returncode != 0:
    print("ERROR: lake env lean axiom check failed:", file=sys.stderr)
    print(proc.stdout, file=sys.stderr)
    print(proc.stderr, file=sys.stderr)
    sys.exit(1)

no_ax_re = re.compile(r"^'([^']+)' does not depend on any axioms$")
dep_ax_re = re.compile(r"^'([^']+)' depends on axioms: \[([^\]]*)\]$")
seen = {}
for raw_line in proc.stdout.splitlines():
    line = raw_line.strip()
    if not line:
        continue
    m_no = no_ax_re.match(line)
    if m_no:
        seen[m_no.group(1)] = set()
        continue
    m_dep = dep_ax_re.match(line)
    if m_dep:
        axs = {a.strip() for a in m_dep.group(2).split(",") if a.strip()}
        seen[m_dep.group(1)] = axs
        continue
    print(f"ERROR: unexpected #print axioms output: {line}", file=sys.stderr)
    sys.exit(1)

errors = []
for thm in THEOREMS:
    if thm not in seen:
        errors.append(f"missing #print axioms output for {thm}")
        continue
    disallowed = sorted(seen[thm] - ALLOWED_AXIOMS)
    if disallowed:
        errors.append(f"{thm}: disallowed axioms {disallowed}")

if errors:
    print("ERROR: Lean kernel axiom audit failed:\n  " + "\n  ".join(errors), file=sys.stderr)
    sys.exit(1)

print(f"LEAN_KERNEL_AXIOMS_PASS theorems={len(THEOREMS)} allowed={sorted(ALLOWED_AXIOMS)}")
PY

echo "==> [6/18] Running RDG / StBerG / § 203 StGB compliance linter"
python3 scripts/lint_rdg_stberg.py --self-test
python3 scripts/lint_rdg_stberg.py --discover

echo "==> [7/18] Running prose-accretion guard, ablation harness, and blind oracle self-tests"
python3 scripts/check_prose_accretion.py --self-test
python3 evals/ablation_harness.py --self-test
python3 scripts/run_blind_oracle.py --self-test

echo "==> [8/18] Running Python regression tests (tests/)"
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

echo "==> [9/18] Checking bounty briefs, join instructions, and XML references"
python3 scripts/sync_bounty_briefs.py --check

echo "==> [10/18] Validating manifests, bounty packs, statute packs, and corpus/queue JSON Schemas"
if ! python3 -c "import jsonschema, z3" >/dev/null 2>&1; then
  echo "ERROR: Python packages 'jsonschema' and 'z3-solver' are required for local verification." >&2
  echo "Install pinned packages with: python3 -m pip install jsonschema==4.23.0 z3-solver==4.13.4.0" >&2
  exit 1
fi
python3 scripts/validate_schemas.py

echo "==> [11/18] Verifying public progress atlas, doc metrics, repo paths, and CSP"
python3 scripts/verify_progress_atlas_public.py --self-test
python3 scripts/verify_progress_atlas_public.py
python3 scripts/verify_site_csp.py --self-test
python3 scripts/verify_site_csp.py site

echo "==> [12/18] Auditing HTML semantic landmarks, skip links, focusable scroll regions & air-gapped CSP"
python3 - <<'PY'
import pathlib, re, sys

pages = [
    pathlib.Path("site/index.html"),
    pathlib.Path("site/about.html"),
    pathlib.Path("site/explorers/pflichtenkollision_de_explorer.html"),
    pathlib.Path("site/explorers/corporate_deal_de_explorer.html"),
    pathlib.Path("site/explorers/all_laws_coverage_treemap.html"),
    pathlib.Path("site/explorers/sgb2_reform_2026_sidecar.html"),
]
for optional in (pathlib.Path("site/de/index.html"), pathlib.Path("site/de/about.html")):
    if optional.exists():
        pages.append(optional)

explorers = {
    pathlib.Path("site/explorers/pflichtenkollision_de_explorer.html"),
    pathlib.Path("site/explorers/corporate_deal_de_explorer.html"),
    pathlib.Path("site/explorers/all_laws_coverage_treemap.html"),
    pathlib.Path("site/explorers/sgb2_reform_2026_sidecar.html"),
}

scrollable_pages = {
    pathlib.Path("site/index.html"),
    pathlib.Path("site/de/index.html"),
    pathlib.Path("site/explorers/pflichtenkollision_de_explorer.html"),
    pathlib.Path("site/explorers/corporate_deal_de_explorer.html"),
    pathlib.Path("site/explorers/all_laws_coverage_treemap.html"),
    pathlib.Path("site/explorers/sgb2_reform_2026_sidecar.html"),
}

violations = []
for path in pages:
    if not path.exists():
        violations.append(f"{path}: file missing")
        continue
    html = path.read_text(encoding="utf-8")
    if not re.search(r'<a\b[^>]*class="[^"]*\bskip-link\b[^"]*"[^>]*href="#main-content"', html):
        violations.append(f"{path}: missing .skip-link targeting #main-content")
    if not re.search(r'<main\b[^>]*id="main-content"[^>]*tabindex="-1"', html):
        violations.append(f"{path}: missing <main id=\"main-content\" tabindex=\"-1\">")
    if not re.search(r"<h1\b", html):
        violations.append(f"{path}: missing <h1>")
    if path in scrollable_pages and not re.search(r'tabindex="0"[^>]*role="region"', html):
        violations.append(f"{path}: missing focusable scrollable region (tabindex=\"0\" role=\"region\")")
    if path in explorers:
        if "default-src 'none'" not in html or "connect-src 'none'" not in html:
            violations.append(f"{path}: missing air-gapped CSP (default-src 'none' / connect-src 'none')")
        if ".skip-link" not in html:
            violations.append(f"{path}: missing inline .skip-link CSS")
        if "<footer" not in html:
            violations.append(f"{path}: missing <footer> landmark")

if violations:
    print("ERROR: HTML accessibility/CSP audit failed:\n  " + "\n  ".join(violations), file=sys.stderr)
    sys.exit(1)

print(f"HTML_A11Y_CSP_AUDIT_PASS pages={len(pages)} explorers={len(explorers)}")
PY

echo "==> [13/18] Verifying explorer canonical reflow CSS parity and 320px reflow"
python3 scripts/verify_explorer_reflow.py

echo "==> [14/18] Auditing GitHub Actions SHA pinning"
python3 - <<'PY'
import pathlib, re
sha_re = re.compile(r"@[0-9a-f]{40}(\s|$|#)")
uses_re = re.compile(r"^\s*-?\s*uses:\s*(\S+)")
unpinned = [
    f"{p.name}:{i}: {m.group(1)}"
    for p in sorted(pathlib.Path(".github/workflows").glob("*.yml"))
    for i, l in enumerate(p.read_text(encoding="utf-8").splitlines(), 1)
    if (m := uses_re.match(l)) and not sha_re.search(m.group(1))
]
assert not unpinned, f"Unpinned actions: {unpinned}"
print("ACTIONS_SHA_PIN_AUDIT_PASS")
PY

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
