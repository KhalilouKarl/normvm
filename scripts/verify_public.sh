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
python3 scripts/lint_rdg_stberg.py --discover

echo "==> [6/6] Auditing HTML semantic landmarks, skip links, focusable scroll regions & air-gapped CSP"
python3 - <<'PY'
import pathlib, re, sys

pages = [
    pathlib.Path("site/index.html"),
    pathlib.Path("site/about.html"),
    pathlib.Path("site/explorers/pflichtenkollision_de_explorer.html"),
    pathlib.Path("site/explorers/corporate_deal_de_explorer.html"),
    pathlib.Path("site/explorers/all_laws_coverage_treemap.html"),
]
for optional in (pathlib.Path("site/de/index.html"), pathlib.Path("site/de/about.html")):
    if optional.exists():
        pages.append(optional)

explorers = {
    pathlib.Path("site/explorers/pflichtenkollision_de_explorer.html"),
    pathlib.Path("site/explorers/corporate_deal_de_explorer.html"),
    pathlib.Path("site/explorers/all_laws_coverage_treemap.html"),
}

scrollable_pages = {
    pathlib.Path("site/index.html"),
    pathlib.Path("site/de/index.html"),
    pathlib.Path("site/explorers/pflichtenkollision_de_explorer.html"),
    pathlib.Path("site/explorers/corporate_deal_de_explorer.html"),
    pathlib.Path("site/explorers/all_laws_coverage_treemap.html"),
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

echo "PUBLIC_VERIFICATION_PASS"
