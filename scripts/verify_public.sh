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

echo "==> [1/11] Enforcing zero-float Clippy lints across workspace and checking wasm32 targets"
PYO3_USE_ABI3_FORWARD_COMPATIBILITY=1 cargo clippy --manifest-path crates/Cargo.toml --workspace --all-targets -- -D clippy::float_arithmetic -D clippy::float_cmp
cargo check --manifest-path crates/Cargo.toml --target wasm32-unknown-unknown \
  -p normvm-wasm \
  -p normvm-wasm-banger2 \
  -p normvm-wasm-banger3 \
  -p normvm-wasm-banger4 \
  -p normvm-wasm-cluster1 \
  -p normvm-wasm-cluster2 \
  -p normvm-wasm-cluster3

echo "==> [2/11] Running Rust workspace tests (crates/Cargo.toml) and verifying normvm-py tests"
PYO3_USE_ABI3_FORWARD_COMPATIBILITY=1 cargo test --release --workspace --manifest-path crates/Cargo.toml
PY_TEST_OUT="$(PYO3_USE_ABI3_FORWARD_COMPATIBILITY=1 cargo test --release --manifest-path crates/Cargo.toml -p normvm-py)"
echo "$PY_TEST_OUT"
if ! printf '%s\n' "$PY_TEST_OUT" | grep -Eq 'test result: ok\. [1-9][0-9]* passed;'; then
  echo "ERROR: expected non-zero passing unit tests in normvm-py" >&2
  exit 1
fi

echo "==> [3/11] Running Rust CLI golden fixtures"
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures fixtures/week_01.json
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures-c1 fixtures/cluster_1.json
cargo run --quiet --manifest-path crates/Cargo.toml -p normvm-cli -- --fixtures-c2 fixtures/cluster_2.json

echo "==> [4/11] Auditing Lean 4 kernel sources (soundness & escape-hatch check)"
python3 scripts/audit_lean.py

echo "==> [5/11] Building Lean 4 kernel and running theorem verifiers"
(cd lean && lake build)
./lean/.lake/build/bin/normvm-lean-cli --verify-core-v2
./lean/.lake/build/bin/normvm-lean-cli --verify-c1
./lean/.lake/build/bin/normvm-lean-cli --verify-c2
./lean/.lake/build/bin/normvm-lean-cli --verify-sgb2

echo "==> [6/11] Running RDG / StBerG / § 203 StGB compliance linter"
python3 scripts/lint_rdg_stberg.py --self-test
python3 scripts/lint_rdg_stberg.py --discover

echo "==> [7/11] Checking bounty briefs, join instructions, and XML references"
python3 scripts/sync_bounty_briefs.py --check

echo "==> [8/11] Validating cluster manifests and bounty packs against Draft 2020-12 JSON Schemas"
if ! python3 -c "import jsonschema" >/dev/null 2>&1; then
  echo "ERROR: Python package 'jsonschema' is required for stage [8/11]." >&2
  echo "Install the pinned validator with: python3 -m pip install jsonschema==4.23.0" >&2
  exit 1
fi
python3 scripts/validate_schemas.py

echo "==> [9/11] Verifying public progress atlas, doc metrics, repo paths, and CSP"
python3 scripts/verify_progress_atlas_public.py --self-test
python3 scripts/verify_progress_atlas_public.py
python3 scripts/verify_site_csp.py --self-test
python3 scripts/verify_site_csp.py site

echo "==> [10/11] Auditing HTML semantic landmarks, skip links, focusable scroll regions & air-gapped CSP"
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

echo "==> [11/11] Verifying explorer canonical reflow CSS parity and 320px reflow"
python3 scripts/verify_explorer_reflow.py

echo "PUBLIC_VERIFICATION_PASS"
