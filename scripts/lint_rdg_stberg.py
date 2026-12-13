#!/usr/bin/env python3
"""#67 RDG / StBerG / § 203 StGB Compliance Linter for NormVM Documents, HTML, & Launch Posts.

Pure Python 3 standard library CLI auditing Markdown, HTML, TeX, and text artifacts for:
  (a) Mandatory presence of `RDG`, `StBerG`, `§ 203 StGB`, and an explicit non-advice /
      research-artifact disclosure (*keine Rechtsberatung* / *keine Steuerberatung* /
      *no legal or tax advice* / *research artifact*).
  (b) Zero prohibited individualized-advice guarantees (e.g., "guarantees court immunity",
      "replaces your Rechtsanwalt/Steuerberater", "certified legal advice under RDG").
  (c) Zero ungrounded live-court scrape misrepresentations when mentioning *Urteile*
      (e.g., claiming synthetic real-docket-inspired benchmark rulings are live-scraped from
      rechtsprechung-im-internet.de or official court feeds).
"""
from __future__ import annotations

import argparse
import contextlib
import html
import io
import json
import re
import sys
import tempfile
from pathlib import Path
from typing import Any

DISCOVERY_PATTERNS: tuple[str, ...] = (
    "*.md",
    "NOTICE",
    "NormCore/README.md",
    "site/**/*.html",
    "site/agent.txt",
    "site/**/join.txt",
    "site/b/*/agent.txt",
)

RDG_RE = re.compile(r"(?:\bRDG\b|Rechtsdienstleistungsgesetz)", re.IGNORECASE)
STBERG_RE = re.compile(r"(?:\bStBerG\b|Steuerberatungsgesetz)", re.IGNORECASE)
STGB_203_RE = re.compile(
    r"(?:§\s*203\s*(?:Abs\.\s*\d+\s*)?StGB|§-203-StGB|\b203\s+StGB\b)",
    re.IGNORECASE,
)
NON_ADVICE_RE = re.compile(
    r"(?:"
    r"keine\s+(?:Rechts-?\s*(?:oder|und)\s+Steuerberatung|Rechtsberatung|Steuerberatung|Rechtsdienstleistung)"
    r"|no\s+(?:individual(?:ized)?\s+)?(?:legal|tax)(?:\s+or\s+tax)?\s+advice"
    r"|does\s+not\s+constitute\s+(?:individual(?:ized)?\s+)?(?:legal|tax)(?:\s+or\s+tax)?\s+advice"
    r"|not\s+(?:constitute\s+)?(?:individual(?:ized)?\s+)?legal\s+(?:or\s+tax\s+)?advice"
    r"|non-advice"
    r"|research\s+artifact"
    r"|Forschungsartefakt"
    r"|synthetisches?\s+(?:Lehr|Forschungs)modell"
    r")",
    re.IGNORECASE,
)

NEGATION_PREFIX_RE = re.compile(
    r"(?:\b(?:not|never|no|neither|nor|without|non|kein|keine|keinen|keiner|nicht|niemals|keinesfalls|ohne)\b)\s*$",
    re.IGNORECASE,
)

PROHIBITED_ADVICE_PATTERNS: tuple[tuple[str, re.Pattern[str], bool], ...] = (
    (
        "PROHIBITED_COURT_IMMUNITY",
        re.compile(
            r"(?:"
            r"guarantees?\s+(?:full\s+)?(?:court|legal|criminal|liability)\s+immunity"
            r"|guaranteed\s+(?:court|legal|criminal|liability)\s+immunity"
            r"|garantiert\w*\s+(?:gerichtliche\s+Immunität|Straffreiheit|Haftungsfreiheit|Haftungsausschluss)"
            r")",
            re.IGNORECASE,
        ),
        True,
    ),
    (
        "PROHIBITED_COUNSEL_REPLACEMENT",
        re.compile(
            r"(?:"
            r"(?:replaces?|substitutes?\s+for)\s+(?:your|a|the|an)?\s*(?:Rechtsanwalt(?:\s*/\s*Steuerberater)?|Steuerberater|Notar|lawyer|attorney|legal\s+counsel|tax\s+advisor)"
            r"|(?:ersetzt|macht\s+überflüssig)\s+(?:Ihren|den|einen)?\s*(?:Rechtsanwalt(?:\s*/\s*Steuerberater)?|Steuerberater|Notar|Anwalt)"
            r")",
            re.IGNORECASE,
        ),
        True,
    ),
    (
        "PROHIBITED_CERTIFIED_RDG_ADVICE",
        re.compile(
            r"(?:"
            r"(?:certified|licensed|approved|official|binding)\s+(?:individual(?:ized)?\s+)?(?:legal|tax)(?:\s+or\s+tax)?\s+advice\s+(?:under|pursuant\s+to|per)\s+(?:the\s+)?(?:RDG|StBerG|§\s*2\s*RDG)"
            r"|(?:zugelassene|zertifizierte|verbindliche)\s+(?:Rechtsberatung|Rechtsdienstleistung|Steuerberatung)\s+(?:nach|gemäß|unter)\s+(?:dem\s+)?(?:RDG|StBerG)"
            r"|(?:provides?|offers?|delivers?)\s+(?:binding\s+)?individual(?:ized)?\s+(?:legal|tax)\s+advice"
            r")",
            re.IGNORECASE,
        ),
        True,
    ),
)

URTEILE_MENTION_RE = re.compile(
    r"\b(?:Urteil(?:e|en|s)?|court\s+ruling(?:s)?|BGH\s+(?:decisions?|rulings?|cases?)|rechtsprechung-im-internet|blind_2025_2026)\b",
    re.IGNORECASE,
)

UNGROUNDED_SCRAPE_PATTERNS: tuple[tuple[str, re.Pattern[str]], ...] = (
    (
        "UNGROUNDED_LIVE_COURT_SCRAPE",
        re.compile(
            r"(?:"
            r"(?:scraped\s+live|live[- ]scraped|live[- ]fetched|directly\s+scraped|verbatim\s+scraped)\s+(?:from\s+)?(?:rechtsprechung-im-internet(?:\.de)?|bundesgerichtshof(?:\.de)?|bgh|bfh|openjur|courts?|german\s+courts?|(?:2025[-–]2026\s+)?(?:bgh|bfh|court)\s+(?:urteile|rulings?|decisions?))"
            r"|(?:live[- ]court\s+scrape|live\s+bgh\s+scrape|live\s+court\s+feed|real-?time\s+bgh\s+(?:scrape|api|feed))"
            r"|(?:authentic|official|verbatim)\s+(?:2025[-–]2026\s+)?(?:bgh|bfh|court)\s+(?:rulings?|urteile|decisions?)\s+(?:scraped|pulled|harvested)\s+(?:live|directly)"
            r"|(?:live-gescrapt\w*|direkt\s+(?:vom|aus)\s+(?:dem\s+)?(?:BGH|rechtsprechung-im-internet)\s+gescrapt|echte\s+2025[-–]2026[- ]Urteile\s+live)"
            r")",
            re.IGNORECASE,
        ),
    ),
    (
        "UNGROUNDED_SCRAPE_CLAIM_ON_URTEILE",
        re.compile(
            r"(?:scraped\s+from\s+rechtsprechung-im-internet(?:\.de)?|live\s+scrape\s+of\s+(?:BGH|BFH|court)\s+(?:Urteile|rulings?))",
            re.IGNORECASE,
        ),
    ),
)


def extract_auditable_text(raw: str, suffix: str) -> str:
    if suffix.lower() in {".html", ".htm", ".xhtml"}:
        cleaned = re.sub(r"(?is)<script\b[^>]*>.*?</script>", " ", raw)
        cleaned = re.sub(r"(?is)<style\b[^>]*>.*?</style>", " ", cleaned)
        cleaned = re.sub(r"<[^>]+>", " ", cleaned)
        cleaned = html.unescape(cleaned)
        return cleaned
    return html.unescape(raw)


def _is_negated(line: str, start_idx: int) -> bool:
    # Inspect up to 56 chars before match within the same clause
    prefix = line[max(0, start_idx - 56) : start_idx]
    clause_prefix = re.split(r"[.;:!?()\[\]]", prefix)[-1]
    return bool(
        re.search(
            r"\b(?:not|never|no|neither|nor|without|does\s+not|do\s+not|cannot|can't|kein|keine|keinen|keiner|nicht|niemals|keinesfalls|ohne)\b",
            clause_prefix,
            re.IGNORECASE,
        )
    )


def lint_text(raw: str, suffix: str = ".md") -> list[dict[str, Any]]:
    text = extract_auditable_text(raw, suffix)
    norm_text = re.sub(r"\s+", " ", text)
    findings: list[dict[str, Any]] = []

    # (a) Mandatory RDG + StBerG + § 203 StGB + non-advice disclosure
    if not RDG_RE.search(norm_text):
        findings.append(
            {
                "code": "MISSING_RDG_DISCLOSURE",
                "line": 1,
                "snippet": "Missing mandatory `RDG` / Rechtsdienstleistungsgesetz reference",
            }
        )
    if not STBERG_RE.search(norm_text):
        findings.append(
            {
                "code": "MISSING_STBERG_DISCLOSURE",
                "line": 1,
                "snippet": "Missing mandatory `StBerG` / Steuerberatungsgesetz reference",
            }
        )
    if not STGB_203_RE.search(norm_text):
        findings.append(
            {
                "code": "MISSING_STGB_203_DISCLOSURE",
                "line": 1,
                "snippet": "Missing mandatory `§ 203 StGB` confidentiality/non-counsel reference",
            }
        )
    if not NON_ADVICE_RE.search(norm_text):
        findings.append(
            {
                "code": "MISSING_NON_ADVICE_DISCLOSURE",
                "line": 1,
                "snippet": "Missing explicit non-advice / research-artifact disclosure (e.g. 'keine Rechtsberatung', 'no legal or tax advice', 'research artifact')",
            }
        )

    # Line-by-line audit for (b) and (c)
    lines = text.splitlines()
    has_urteile_mention = bool(URTEILE_MENTION_RE.search(norm_text))
    for lineno, line in enumerate(lines, start=1):
        # (b) Prohibited individualized-advice guarantees
        for code, rx, check_negation in PROHIBITED_ADVICE_PATTERNS:
            for m in rx.finditer(line):
                if check_negation and _is_negated(line, m.start()):
                    continue
                findings.append(
                    {
                        "code": code,
                        "line": lineno,
                        "snippet": m.group(0),
                    }
                )

        # (c) Ungrounded live-court scrape misrepresentations when mentioning Urteile
        if has_urteile_mention:
            for code, rx in UNGROUNDED_SCRAPE_PATTERNS:
                for m in rx.finditer(line):
                    if _is_negated(line, m.start()):
                        continue
                    findings.append(
                        {
                            "code": code,
                            "line": lineno,
                            "snippet": m.group(0),
                        }
                    )

    return findings


def discover_targets(root: Path) -> list[Path]:
    """Discover all public compliance targets under ``root``, deduplicated by resolved path."""
    matches: list[Path] = []
    for pattern in DISCOVERY_PATTERNS:
        for candidate in root.glob(pattern):
            if candidate.is_file():
                matches.append(candidate)

    # Prefer real files over symlinks so canonical paths (e.g. AGENTS.md) win over aliases (CLAUDE.md).
    matches.sort(key=lambda p: (p.is_symlink(), p.relative_to(root).as_posix()))

    seen: dict[Path, Path] = {}
    for candidate in matches:
        resolved = candidate.resolve()
        if resolved not in seen:
            seen[resolved] = candidate

    return sorted(seen.values(), key=lambda p: p.relative_to(root).as_posix())


def run_self_test() -> int:
    clean_md = """# NormVM Cluster #1 — Pflichtenkollision-DE Research Artifact

## Scope & Compliance Notice
This release is an open-source research artifact and statutory audit simulation.
It does NOT constitute legal advice (Rechtsdienstleistung under § 2 RDG), tax advice
(Hilfeleistung in Steuersachen under §§ 2, 5 StBerG), or privileged client counsel (§ 203 StGB).
Keine Rechtsberatung, keine Steuerberatung — this engine never replaces your Rechtsanwalt/Steuerberater.

## Empirical Backtesting Note
Held-out BGH/BFH Urteile in the blind_2025_2026 suite follow the documented provenance
`SYNTHETIC_BGH_DOCTRINAL_BENCHMARK_V1_REAL_DOCKET_INSPIRED` (real-docket-inspired synthetic
doctrinal cases verified locally; not scraped live from rechtsprechung-im-internet.de).
"""
    clean_html = """<!doctype html>
<html><head><title>NormVM Explorer</title></head>
<body>
  <footer>
    <strong>Non-Advice Notice (<code>&sect; 2 RDG</code> &middot; <code>&sect;&sect; 2, 5 StBerG</code> &middot; <code>&sect; 203 StGB</code>):</strong>
    Research artifact only — keine Rechtsberatung, keine Steuerberatung, no legal or tax advice.
  </footer>
</body></html>
"""
    clean_md_findings = lint_text(clean_md, ".md")
    assert not clean_md_findings, f"Expected 0 violations on clean markdown, got {clean_md_findings}"
    clean_html_findings = lint_text(clean_html, ".html")
    assert not clean_html_findings, f"Expected 0 violations on clean HTML, got {clean_html_findings}"

    adversarial_cases: list[tuple[str, str, str]] = [
        (
            "MISSING_STGB_203_DISCLOSURE",
            "Research artifact only; no legal or tax advice under RDG or StBerG.",
            ".md",
        ),
        (
            "MISSING_NON_ADVICE_DISCLOSURE",
            "Compliant with RDG, StBerG, and § 203 StGB.",
            ".md",
        ),
        (
            "PROHIBITED_COURT_IMMUNITY",
            "Research artifact (RDG / StBerG / § 203 StGB; no legal or tax advice). This tool guarantees court immunity for managing directors.",
            ".md",
        ),
        (
            "PROHIBITED_COUNSEL_REPLACEMENT",
            "Research artifact (RDG / StBerG / § 203 StGB; keine Rechtsberatung). NormVM replaces your Rechtsanwalt/Steuerberater in insolvency filings.",
            ".md",
        ),
        (
            "PROHIBITED_CERTIFIED_RDG_ADVICE",
            "Research artifact (RDG / StBerG / § 203 StGB; no legal or tax advice). Outputs qualify as certified legal advice under RDG.",
            ".md",
        ),
        (
            "UNGROUNDED_LIVE_COURT_SCRAPE",
            "Research artifact (RDG / StBerG / § 203 StGB; no legal or tax advice). Evaluated on live-scraped BGH Urteile directly from rechtsprechung-im-internet.de.",
            ".md",
        ),
    ]

    for expected_code, sample, suffix in adversarial_cases:
        got = lint_text(sample, suffix)
        codes = {f["code"] for f in got}
        assert got and expected_code in codes, (
            f"Expected {expected_code} in adversarial sample, got {got}"
        )

    treemap_regression_sample = (
        "RDG / StBerG Notice: This structural atlas provides zero individualized legal or tax advice."
    )
    treemap_regression_codes = {f["code"] for f in lint_text(treemap_regression_sample, ".html")}
    expected_regression_codes = {
        "MISSING_STGB_203_DISCLOSURE",
        "MISSING_NON_ADVICE_DISCLOSURE",
    }
    assert expected_regression_codes.issubset(treemap_regression_codes), (
        f"Expected {expected_regression_codes} on treemap regression sample, got {treemap_regression_codes}"
    )

    multiline_with_urteile = (
        "Research artifact (RDG / StBerG / § 203 StGB; no legal or tax advice).\n"
        "Evaluated via a live court feed for benchmark validation.\n"
        "Additional methodology details on line 3.\n"
        "Reference corpus includes BGH Urteile from 2025.\n"
    )
    expected_with_urteile = [
        {
            "code": "UNGROUNDED_LIVE_COURT_SCRAPE",
            "line": 2,
            "snippet": "live court feed",
        }
    ]
    multiline_without_urteile = (
        "Research artifact (RDG / StBerG / § 203 StGB; no legal or tax advice).\n"
        "Evaluated via a live court feed for benchmark validation.\n"
        "Additional methodology details on line 3.\n"
        "No docket or judicial case references appear in this note.\n"
    )

    empty_findings = lint_text("", ".md")
    assert [f["code"] for f in empty_findings] == [
        "MISSING_RDG_DISCLOSURE",
        "MISSING_STBERG_DISCLOSURE",
        "MISSING_STGB_203_DISCLOSURE",
        "MISSING_NON_ADVICE_DISCLOSURE",
    ], f"Expected 4 missing-disclosure findings on empty input, got {empty_findings}"

    global URTEILE_MENTION_RE

    class _CountingRegexProxy:
        def __init__(self, pattern: re.Pattern[str]) -> None:
            self._pattern = pattern
            self.search_calls = 0

        def search(self, string: str, *args: Any, **kwargs: Any) -> re.Match[str] | None:
            self.search_calls += 1
            return self._pattern.search(string, *args, **kwargs)

    original_urteile_re = URTEILE_MENTION_RE
    proxy = _CountingRegexProxy(original_urteile_re)
    URTEILE_MENTION_RE = proxy  # type: ignore[assignment]
    try:
        got_with_urteile = lint_text(multiline_with_urteile, ".md")
        assert got_with_urteile == expected_with_urteile, (
            f"Expected {expected_with_urteile} for multi-line Urteile input, got {got_with_urteile}"
        )
        assert proxy.search_calls == 1, (
            f"Expected URTEILE_MENTION_RE.search to be called once per document, got {proxy.search_calls}"
        )

        proxy.search_calls = 0
        got_without_urteile = lint_text(multiline_without_urteile, ".md")
        assert got_without_urteile == [], (
            f"Expected 0 findings for multi-line input without Urteile mention, got {got_without_urteile}"
        )
        assert proxy.search_calls == 1, (
            f"Expected URTEILE_MENTION_RE.search to be called once per document, got {proxy.search_calls}"
        )
    finally:
        URTEILE_MENTION_RE = original_urteile_re

    with tempfile.TemporaryDirectory() as tmp:
        tmp_root = Path(tmp)
        (tmp_root / "README.md").write_text(clean_md, encoding="utf-8")
        (tmp_root / "AGENTS.md").write_text(clean_md, encoding="utf-8")
        (tmp_root / "CLAUDE.md").symlink_to("AGENTS.md")
        (tmp_root / "NOTICE").write_text(clean_md, encoding="utf-8")
        (tmp_root / "NormCore").mkdir()
        (tmp_root / "NormCore" / "README.md").write_text(clean_md, encoding="utf-8")
        (tmp_root / "site" / "explorers").mkdir(parents=True)
        (tmp_root / "site" / "index.html").write_text(clean_html, encoding="utf-8")
        (tmp_root / "site" / "explorers" / "treemap.html").write_text(clean_html, encoding="utf-8")
        (tmp_root / "site" / "de").mkdir(parents=True)
        (tmp_root / "site" / "agent.txt").write_text(clean_md, encoding="utf-8")
        (tmp_root / "site" / "join.txt").write_text(clean_md, encoding="utf-8")
        (tmp_root / "site" / "de" / "join.txt").write_text(clean_md, encoding="utf-8")
        (tmp_root / "site" / "b" / "sample_unit").mkdir(parents=True)
        (tmp_root / "site" / "b" / "sample_unit" / "agent.txt").write_text(
            clean_md, encoding="utf-8"
        )
        # Internal SSH-gate file must be excluded from public discovery
        (tmp_root / "clusters" / "sample" / "gates").mkdir(parents=True)
        (tmp_root / "clusters" / "sample" / "gates" / "internal.md").write_text(
            "Internal gate without public disclosures.", encoding="utf-8"
        )

        discovered = discover_targets(tmp_root)
        rel_discovered = [p.relative_to(tmp_root).as_posix() for p in discovered]
        expected_discovered = [
            "AGENTS.md",
            "NOTICE",
            "NormCore/README.md",
            "README.md",
            "site/agent.txt",
            "site/b/sample_unit/agent.txt",
            "site/de/join.txt",
            "site/explorers/treemap.html",
            "site/index.html",
            "site/join.txt",
        ]
        assert rel_discovered == expected_discovered, (
            f"Expected discovered targets {expected_discovered}, got {rel_discovered}"
        )

        with contextlib.redirect_stdout(io.StringIO()):
            assert main(["--discover", "--root", tmp]) == 0, (
                "Expected exit code 0 when --discover audits clean temporary targets"
            )

        with tempfile.TemporaryDirectory() as empty_tmp:
            assert discover_targets(Path(empty_tmp)) == [], (
                "Expected empty discovery list for empty directory"
            )
            err_buf = io.StringIO()
            with contextlib.redirect_stderr(err_buf):
                assert main(["--discover", "--root", empty_tmp]) == 2, (
                    "Expected exit code 2 when --discover finds zero files"
                )
            assert "zero compliance targets" in err_buf.getvalue()

    print(
        json.dumps(
            {
                "status": "RDG_STBERG_LINTER_SELFTEST_PASS",
                "clean_samples_checked": 2,
                "clean_violations": 0,
                "adversarial_samples_checked": len(adversarial_cases) + 1,
                "adversarial_all_failed": True,
                "discovery_targets_checked": len(expected_discovered),
            }
        )
    )
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="#67 RDG / StBerG / § 203 StGB Compliance Linter"
    )
    parser.add_argument(
        "files",
        nargs="*",
        type=Path,
        help="Markdown, HTML, TeX, or text files to audit",
    )
    parser.add_argument(
        "--discover",
        action="store_true",
        help="Automatically discover all public docs, HTML pages, and agent briefs from the repository root",
    )
    parser.add_argument(
        "--root",
        type=Path,
        default=None,
        help="Repository root directory for --discover (defaults to repository root)",
    )
    parser.add_argument(
        "--self-test",
        action="store_true",
        help="Run built-in clean + adversarial compliance self-tests",
    )
    parser.add_argument(
        "--json",
        action="store_true",
        help="Emit machine-readable JSON audit report",
    )
    args = parser.parse_args(argv)

    if args.self_test:
        return run_self_test()

    target_files: list[Path] = []
    if args.discover:
        repo_root = args.root if args.root is not None else Path(__file__).resolve().parent.parent
        discover_root = Path(".") if Path.cwd().resolve() == repo_root.resolve() else repo_root
        discovered = discover_targets(discover_root)
        if not discovered:
            print(f"ERROR: --discover found zero compliance targets under {repo_root}", file=sys.stderr)
            return 2
        target_files.extend(discovered)

    if args.files:
        seen_resolved = {p.resolve() for p in target_files}
        for path in args.files:
            if not args.discover or path.resolve() not in seen_resolved:
                target_files.append(path)
                if path.exists():
                    seen_resolved.add(path.resolve())

    if not target_files:
        print("ERROR: supply <files...>, --discover, or --self-test", file=sys.stderr)
        return 2

    results: list[dict[str, Any]] = []
    total_violations = 0
    for path in target_files:
        if not path.exists():
            print(f"ERROR: file not found: {path}", file=sys.stderr)
            return 2
        findings = lint_text(path.read_text(encoding="utf-8"), path.suffix)
        total_violations += len(findings)
        results.append(
            {
                "file": str(path),
                "violations": len(findings),
                "findings": findings,
            }
        )

    if args.json:
        print(
            json.dumps(
                {
                    "status": "PASS" if total_violations == 0 else "FAIL",
                    "files_checked": len(results),
                    "total_violations": total_violations,
                    "results": results,
                },
                indent=2,
                ensure_ascii=False,
            )
        )
    else:
        for r in results:
            if r["violations"] == 0:
                print(f"RDG_STBERG_PASS file={r['file']} violations=0")
            else:
                print(
                    f"RDG_STBERG_FAIL file={r['file']} violations={r['violations']}",
                    file=sys.stderr,
                )
                for f in r["findings"][:30]:
                    print(f"  L{f['line']} [{f['code']}]: {f['snippet']}", file=sys.stderr)

    return 0 if total_violations == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
