#!/usr/bin/env python3
"""Audit static HTML semantic landmarks, skip links, focusable scroll regions & air-gapped CSP.

Pure Python 3.12 standard library verifier shared between scripts/verify_public.sh
and .github/workflows/ci.yml.

Usage:
  python3 scripts/audit_html_a11y_csp.py
  python3 scripts/audit_html_a11y_csp.py --root <repo_root>
  python3 scripts/audit_html_a11y_csp.py --self-test
"""
from __future__ import annotations

import argparse
import pathlib
import re
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent

REQUIRED_PAGES: tuple[str, ...] = (
    "site/index.html",
    "site/about.html",
    "site/explorers/pflichtenkollision_de_explorer.html",
    "site/explorers/corporate_deal_de_explorer.html",
    "site/explorers/all_laws_coverage_treemap.html",
    "site/explorers/sgb2_reform_2026_sidecar.html",
)

OPTIONAL_PAGES: tuple[str, ...] = (
    "site/de/index.html",
    "site/de/about.html",
)

EXPLORER_PAGES: frozenset[str] = frozenset(
    {
        "site/explorers/pflichtenkollision_de_explorer.html",
        "site/explorers/corporate_deal_de_explorer.html",
        "site/explorers/all_laws_coverage_treemap.html",
        "site/explorers/sgb2_reform_2026_sidecar.html",
    }
)

SCROLLABLE_PAGES: frozenset[str] = frozenset(
    {
        "site/index.html",
        "site/de/index.html",
        "site/explorers/pflichtenkollision_de_explorer.html",
        "site/explorers/corporate_deal_de_explorer.html",
        "site/explorers/all_laws_coverage_treemap.html",
        "site/explorers/sgb2_reform_2026_sidecar.html",
    }
)


def audit_html_pages(root: pathlib.Path) -> tuple[list[str], int, int]:
    """Audit required and optional HTML pages under root.

    Returns (violations, pages_checked, explorers_count).
    """
    rel_pages: list[str] = list(REQUIRED_PAGES)
    for optional in OPTIONAL_PAGES:
        if (root / optional).exists():
            rel_pages.append(optional)

    violations: list[str] = []
    for rel in rel_pages:
        path = root / rel
        if not path.exists():
            violations.append(f"{rel}: file missing")
            continue
        html = path.read_text(encoding="utf-8")
        if not re.search(r'<a\b[^>]*class="[^"]*\bskip-link\b[^"]*"[^>]*href="#main-content"', html):
            violations.append(f"{rel}: missing .skip-link targeting #main-content")
        if not re.search(r'<main\b[^>]*id="main-content"[^>]*tabindex="-1"', html):
            violations.append(f"{rel}: missing <main id=\"main-content\" tabindex=\"-1\">")
        if not re.search(r"<h1\b", html):
            violations.append(f"{rel}: missing <h1>")
        if rel in SCROLLABLE_PAGES and not re.search(r'tabindex="0"[^>]*role="region"', html):
            violations.append(f"{rel}: missing focusable scrollable region (tabindex=\"0\" role=\"region\")")
        if rel in EXPLORER_PAGES:
            if "default-src 'none'" not in html or "connect-src 'none'" not in html:
                violations.append(f"{rel}: missing air-gapped CSP (default-src 'none' / connect-src 'none')")
            if ".skip-link" not in html:
                violations.append(f"{rel}: missing inline .skip-link CSS")
            if "<footer" not in html:
                violations.append(f"{rel}: missing <footer> landmark")

    return violations, len(rel_pages), len(EXPLORER_PAGES)


def _valid_html(is_explorer: bool, is_scrollable: bool) -> str:
    csp = (
        '<meta http-equiv="Content-Security-Policy" content="default-src \'none\'; connect-src \'none\'">'
        if is_explorer
        else ""
    )
    style = "<style>.skip-link{position:absolute;}</style>" if is_explorer else ""
    region = '<div tabindex="0" role="region" aria-label="Scrollable"></div>' if is_scrollable else ""
    footer = "<footer>NormVM</footer>" if is_explorer else ""
    return (
        f"<!doctype html><html><head>{csp}{style}</head><body>"
        f'<a class="skip-link" href="#main-content">Skip</a>'
        f'<main id="main-content" tabindex="-1"><h1>Title</h1>{region}</main>'
        f"{footer}</body></html>"
    )


def run_self_test() -> int:
    with tempfile.TemporaryDirectory() as tmp:
        root = pathlib.Path(tmp)
        for rel in (*REQUIRED_PAGES, *OPTIONAL_PAGES):
            p = root / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(_valid_html(rel in EXPLORER_PAGES, rel in SCROLLABLE_PAGES), encoding="utf-8")

        violations, pages_checked, explorers_count = audit_html_pages(root)
        assert not violations, f"Expected valid synthetic site to pass, got: {violations}"
        assert pages_checked == len(REQUIRED_PAGES) + len(OPTIONAL_PAGES)
        assert explorers_count == len(EXPLORER_PAGES)

        # Missing skip-link and main landmark
        (root / "site/index.html").write_text("<html><body><h1>Only H1</h1></body></html>", encoding="utf-8")
        violations, _, _ = audit_html_pages(root)
        assert any("skip-link" in v for v in violations), f"Expected skip-link violation, got {violations}"
        assert any("main-content" in v for v in violations), f"Expected main-content violation, got {violations}"
        assert any("focusable scrollable region" in v for v in violations), f"Expected region violation, got {violations}"

        # Restore index, break explorer CSP / CSS / footer
        (root / "site/index.html").write_text(_valid_html(False, True), encoding="utf-8")
        exp = "site/explorers/pflichtenkollision_de_explorer.html"
        (root / exp).write_text(_valid_html(False, True), encoding="utf-8")
        violations, _, _ = audit_html_pages(root)
        assert any("air-gapped CSP" in v for v in violations), f"Expected CSP violation, got {violations}"
        assert any("inline .skip-link CSS" in v for v in violations), f"Expected inline CSS violation, got {violations}"
        assert any("<footer>" in v for v in violations), f"Expected footer violation, got {violations}"

        # Missing required file
        (root / "site/about.html").unlink()
        violations, _, _ = audit_html_pages(root)
        assert any("site/about.html: file missing" in v for v in violations), f"Expected missing file violation, got {violations}"

    print("HTML_A11Y_CSP_AUDIT_SELFTEST_PASS")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Audit HTML semantic landmarks, skip links, and air-gapped CSP.")
    parser.add_argument("--root", type=pathlib.Path, default=ROOT, help="Repository root directory")
    parser.add_argument("--self-test", action="store_true", help="Run isolated self-tests")
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    violations, pages_checked, explorers_count = audit_html_pages(args.root.resolve())
    if violations:
        print("ERROR: HTML accessibility/CSP audit failed:\n  " + "\n  ".join(violations), file=sys.stderr)
        return 1

    print(f"HTML_A11Y_CSP_AUDIT_PASS pages={pages_checked} explorers={explorers_count}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
