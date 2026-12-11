#!/usr/bin/env python3
"""Verify that static HTML files under site/ enforce CSP connect-src 'none'.

Pure Python 3 standard library verifier using html.parser to audit HTML pages
for a <meta http-equiv="Content-Security-Policy" content="..."> tag that
strictly sets `connect-src 'none'`.
"""
from __future__ import annotations

import argparse
import sys
from html.parser import HTMLParser
from pathlib import Path


class _CspMetaParser(HTMLParser):
    """Collect Content-Security-Policy meta tag content attributes."""

    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.csp_contents: list[str] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        if tag.lower() != "meta":
            return
        attr_map: dict[str, str] = {}
        for key, value in attrs:
            if key is None:
                continue
            attr_map[key.lower()] = (value or "").strip()
        if attr_map.get("http-equiv", "").lower() == "content-security-policy":
            self.csp_contents.append(attr_map.get("content", ""))


def _parse_connect_src_directives(policy: str) -> list[list[str]]:
    """Return token lists for every connect-src directive in a CSP string."""
    directives: list[list[str]] = []
    for raw_directive in policy.split(";"):
        tokens = raw_directive.strip().split()
        if not tokens:
            continue
        if tokens[0].lower() == "connect-src":
            directives.append([tok.lower() for tok in tokens[1:]])
    return directives


def check_html_csp(html_text: str) -> tuple[bool, str]:
    """Validate that an HTML document enforces `connect-src 'none'` via CSP meta."""
    parser = _CspMetaParser()
    parser.feed(html_text)
    parser.close()

    if not parser.csp_contents:
        return False, "missing <meta http-equiv=\"Content-Security-Policy\"> tag"

    valid_policy_found = False
    reasons: list[str] = []

    for content in parser.csp_contents:
        if not content:
            reasons.append("empty Content-Security-Policy meta content")
            continue
        connect_directives = _parse_connect_src_directives(content)
        if not connect_directives:
            reasons.append("CSP meta tag omits connect-src directive")
            continue
        if all(tokens == ["'none'"] for tokens in connect_directives):
            valid_policy_found = True
        else:
            rendered = "; ".join("connect-src " + " ".join(t) for t in connect_directives)
            reasons.append(f"permissive or malformed connect-src directive ({rendered})")

    if valid_policy_found and all(bool(c) for c in parser.csp_contents):
        return True, "ok"

    return False, "; ".join(reasons) if reasons else "CSP connect-src 'none' check failed"


def collect_html_files(targets: list[Path]) -> list[Path]:
    """Expand directories and files into a sorted list of HTML paths."""
    files: list[Path] = []
    for target in targets:
        if not target.exists():
            raise FileNotFoundError(f"path not found: {target}")
        if target.is_dir():
            found = sorted(
                p for p in target.rglob("*") if p.is_file() and p.suffix.lower() in {".html", ".htm"}
            )
            if not found:
                raise ValueError(f"no HTML files found under directory: {target}")
            files.extend(found)
        else:
            files.append(target)
    return files


def run_self_test() -> int:
    """Run built-in positive and negative CSP verification tests."""
    positive_cases: list[tuple[str, str]] = [
        (
            "site_page_csp",
            '<!doctype html><html><head>'
            '<meta http-equiv="Content-Security-Policy" '
            'content="default-src \'none\'; script-src \'self\' \'unsafe-inline\'; '
            'style-src \'self\' \'unsafe-inline\'; img-src \'self\' data:; connect-src \'none\';">'
            "</head><body>ok</body></html>",
        ),
        (
            "explorer_wasm_csp",
            '<!DOCTYPE html><html><head>'
            '<meta http-equiv="Content-Security-Policy" '
            'content="default-src \'none\'; script-src \'unsafe-inline\' \'wasm-unsafe-eval\'; '
            'style-src \'unsafe-inline\'; img-src data:; connect-src \'none\';">'
            "</head><body>ok</body></html>",
        ),
        (
            "case_insensitive_csp",
            '<html><head>'
            '<META HTTP-EQUIV="content-security-policy" CONTENT="CONNECT-SRC \'NONE\'">'
            "</head></html>",
        ),
    ]

    negative_cases: list[tuple[str, str]] = [
        (
            "missing_csp_meta",
            "<!doctype html><html><head><meta charset='utf-8'><title>No CSP</title></head></html>",
        ),
        (
            "empty_csp_content",
            '<html><head><meta http-equiv="Content-Security-Policy" content=""></head></html>',
        ),
        (
            "missing_connect_src",
            '<html><head><meta http-equiv="Content-Security-Policy" '
            'content="default-src \'none\'; script-src \'self\';"></head></html>',
        ),
        (
            "permissive_connect_self",
            '<html><head><meta http-equiv="Content-Security-Policy" '
            'content="default-src \'none\'; connect-src \'self\';"></head></html>',
        ),
        (
            "permissive_connect_wildcard",
            '<html><head><meta http-equiv="Content-Security-Policy" '
            'content="default-src \'none\'; connect-src *;"></head></html>',
        ),
        (
            "connect_none_plus_origin",
            '<html><head><meta http-equiv="Content-Security-Policy" '
            'content="default-src \'none\'; connect-src \'none\' https://example.com;"></head></html>',
        ),
        (
            "commented_out_csp",
            '<html><head><!-- <meta http-equiv="Content-Security-Policy" '
            'content="connect-src \'none\';"> --></head></html>',
        ),
    ]

    failures: list[str] = []
    for name, html_doc in positive_cases:
        ok, reason = check_html_csp(html_doc)
        if not ok:
            failures.append(f"positive case '{name}' unexpectedly failed: {reason}")

    for name, html_doc in negative_cases:
        ok, reason = check_html_csp(html_doc)
        if ok:
            failures.append(f"negative case '{name}' unexpectedly passed")

    if failures:
        for item in failures:
            print(f"SITE_CSP_SELF_TEST_FAIL: {item}", file=sys.stderr)
        return 1

    print(
        f"SITE_CSP_SELF_TEST_PASS positive={len(positive_cases)} negative={len(negative_cases)}"
    )
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Verify HTML files enforce Content-Security-Policy with connect-src 'none'."
    )
    parser.add_argument(
        "targets",
        nargs="*",
        type=Path,
        help="HTML files or directories to scan (default: site)",
    )
    parser.add_argument(
        "--self-test",
        action="store_true",
        help="Run built-in positive and negative self-tests",
    )
    args = parser.parse_args(argv)

    if args.self_test:
        return run_self_test()

    targets = args.targets if args.targets else [Path("site")]
    try:
        html_files = collect_html_files(targets)
    except (FileNotFoundError, ValueError) as exc:
        print(f"SITE_CSP_ERROR: {exc}", file=sys.stderr)
        return 2

    failures = 0
    for html_file in html_files:
        text = html_file.read_text(encoding="utf-8")
        ok, reason = check_html_csp(text)
        if ok:
            print(f"SITE_CSP_PASS file={html_file}")
        else:
            print(f"SITE_CSP_FAIL file={html_file} reason={reason}", file=sys.stderr)
            failures += 1

    if failures:
        print(
            f"SITE_CSP_SUMMARY_FAIL checked={len(html_files)} failed={failures}",
            file=sys.stderr,
        )
        return 1

    print(f"SITE_CSP_SUMMARY_PASS checked={len(html_files)} failed=0")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
