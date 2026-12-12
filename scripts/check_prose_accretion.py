#!/usr/bin/env python3
"""CI Prose-Accretion Guard for NormVM instructional files.

Blocks pull requests that increase non-excluded instructional lines across the
32 tracked contributor/agent instruction files unless the same PR adds or updates:
  - a regression test,
  - a deterministic linter/verifier check, or
  - a passing blinded ablation record in `evals/results/*.json`.

Explicitly exempts `SECURITY.md` vulnerability disclosure procedures, statutory
`§ 5 UrhG` XML blocks, and mandatory `§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB`
compliance notices from instructional line counts.
"""
from __future__ import annotations

import argparse
import fnmatch
import json
import pathlib
import re
import subprocess
import sys
import tempfile
from typing import Any

EXEMPT_FILES = {"SECURITY.md"}
CORE_TRACKED_FILES = (
    "AGENTS.md",
    "CONTRIBUTING.md",
    "NormCore/README.md",
    "site/agent.txt",
    "site/join.txt",
    "site/de/join.txt",
    "SECURITY.md",
)
AGENT_TXT_GLOB = "site/b/*/agent.txt"

XML_START_RE = re.compile(r"^\s*```(?:xml-slice|quote)\s*$")
FENCE_END_RE = re.compile(r"^\s*```\s*$")
REF_COMMENT_RE = re.compile(r"^\s*<!--\s*@ref\(")
STATUTORY_XML_LINE_RE = re.compile(r"^\s*<[A-Za-z][A-Za-z0-9_-]*\b.*>.*</[A-Za-z][A-Za-z0-9_-]*>\s*$")
STATUTORY_HEADING_RE = re.compile(r"^##\s+Verbatim Official Statutory Text\s*\(§\s*5\s*UrhG\)", re.IGNORECASE)
LEGAL_NOTICE_HEADING_RE = re.compile(
    r"^(?:##\s+(?:Mandatory\s+(?:Legal|Compliance)\s+Notice|Pflichthinweis)|>\s*\*\*Mandatory\s+(?:Scope|Research)\b)",
    re.IGNORECASE,
)


def is_tracked_instruction_file(rel_path: str) -> bool:
    norm = rel_path.replace("\\", "/")
    if norm in CORE_TRACKED_FILES:
        return True
    return fnmatch.fnmatch(norm, AGENT_TXT_GLOB)


def count_instructional_lines(rel_path: str, text: str) -> dict[str, int]:
    """Count non-excluded instructional lines in a tracked file."""
    norm = rel_path.replace("\\", "/")
    lines = text.splitlines()
    if norm in EXEMPT_FILES:
        return {"total": len(lines), "counted": 0, "excluded": len(lines)}

    counted = 0
    excluded = 0
    in_xml_fence = False
    in_statutory_section = False
    in_legal_notice = False

    for line in lines:
        stripped = line.strip()

        if in_xml_fence:
            excluded += 1
            if FENCE_END_RE.match(line):
                in_xml_fence = False
            continue

        if XML_START_RE.match(line):
            in_xml_fence = True
            excluded += 1
            continue

        if not stripped:
            excluded += 1
            in_statutory_section = False
            if in_legal_notice and not stripped:
                # Blank line ends blockquote legal notice; markdown heading notices run until next heading
                pass
            continue

        if REF_COMMENT_RE.match(line):
            excluded += 1
            continue

        if STATUTORY_HEADING_RE.match(stripped):
            in_statutory_section = True
            excluded += 1
            continue

        if in_statutory_section or STATUTORY_XML_LINE_RE.match(stripped):
            excluded += 1
            continue

        if LEGAL_NOTICE_HEADING_RE.match(stripped):
            in_legal_notice = True
            excluded += 1
            continue

        if in_legal_notice:
            if stripped.startswith("#"):
                in_legal_notice = False
            else:
                excluded += 1
                continue

        counted += 1

    return {"total": len(lines), "counted": counted, "excluded": excluded}


def git_run(repo_dir: pathlib.Path, args: list[str], check: bool = True) -> str:
    proc = subprocess.run(
        ["git", *args],
        cwd=str(repo_dir),
        text=True,
        capture_output=True,
    )
    if check and proc.returncode != 0:
        raise RuntimeError(f"git {' '.join(args)} failed: {proc.stderr.strip()}")
    return proc.stdout


def list_tracked_files_at_ref(repo_dir: pathlib.Path, ref: str) -> list[str]:
    out = git_run(repo_dir, ["ls-tree", "-r", "--name-only", ref])
    return sorted(p for p in out.splitlines() if p.strip() and is_tracked_instruction_file(p.strip()))


def list_tracked_files_in_worktree(repo_dir: pathlib.Path) -> list[str]:
    found: set[str] = set()
    for p in CORE_TRACKED_FILES:
        fp = repo_dir / p
        if fp.is_file() and not fp.is_symlink():
            found.add(p)
    for fp in sorted(repo_dir.glob(AGENT_TXT_GLOB)):
        if fp.is_file() and not fp.is_symlink():
            found.add(fp.relative_to(repo_dir).as_posix())
    return sorted(found)


def read_file_at_ref(repo_dir: pathlib.Path, ref: str, rel_path: str) -> str:
    proc = subprocess.run(
        ["git", "show", f"{ref}:{rel_path}"],
        cwd=str(repo_dir),
        text=True,
        capture_output=True,
    )
    return proc.stdout if proc.returncode == 0 else ""


def validate_passing_ablation_record(raw_json: str) -> bool:
    try:
        doc = json.loads(raw_json)
    except ValueError:
        return False
    summary = doc.get("summary", {})
    if summary.get("status") != "PASS":
        return False
    if summary.get("all_retained_pass_thresholds") is not True:
        return False
    if int(doc.get("replicates", 0)) < 3:
        return False
    blocks = doc.get("blocks", [])
    if not isinstance(blocks, list) or not blocks:
        return False
    for blk in blocks:
        if blk.get("decision") in {"KEEP", "EXEMPT_KEEP"} and blk.get("passed_thresholds") is not True:
            return False
    return True


def is_regression_test_path(rel_path: str) -> bool:
    p = rel_path.replace("\\", "/")
    name = pathlib.PurePosixPath(p).name
    if p.startswith("tests/") or "/tests/" in p:
        return True
    if name.startswith("test_") and name.endswith(".py"):
        return True
    if name.endswith("_test.py") or name.endswith("_tests.rs"):
        return True
    if p.startswith("fixtures/") and p.endswith(".json"):
        return True
    return False


def is_linter_or_check_path(rel_path: str) -> bool:
    p = rel_path.replace("\\", "/")
    if p == "normvm":
        return True
    if p.startswith("scripts/") and (p.endswith(".py") or p.endswith(".sh")):
        return True
    return False


def is_ablation_record_path(rel_path: str) -> bool:
    p = rel_path.replace("\\", "/")
    return p.startswith("evals/results/") and p.endswith(".json")


def get_changed_files(repo_dir: pathlib.Path, base_ref: str, head_ref: str | None) -> list[str]:
    if head_ref:
        out = git_run(repo_dir, ["diff", "--name-only", f"{base_ref}...{head_ref}"])
        return sorted({line.strip() for line in out.splitlines() if line.strip()})
    # Compare base_ref against current working tree + untracked files
    tracked_diff = git_run(repo_dir, ["diff", "--name-only", base_ref])
    untracked = git_run(repo_dir, ["ls-files", "--others", "--exclude-standard"])
    return sorted({line.strip() for line in (tracked_diff + "\n" + untracked).splitlines() if line.strip()})


def evaluate_prose_accretion(
    repo_dir: pathlib.Path,
    base_ref: str,
    head_ref: str | None = None,
) -> dict[str, Any]:
    base_files = set(list_tracked_files_at_ref(repo_dir, base_ref))
    head_files = set(list_tracked_files_at_ref(repo_dir, head_ref) if head_ref else list_tracked_files_in_worktree(repo_dir))
    all_files = sorted(base_files | head_files)

    base_total = 0
    head_total = 0
    file_deltas: list[dict[str, Any]] = []

    for rel in all_files:
        base_txt = read_file_at_ref(repo_dir, base_ref, rel) if rel in base_files else ""
        if head_ref:
            head_txt = read_file_at_ref(repo_dir, head_ref, rel) if rel in head_files else ""
        else:
            fp = repo_dir / rel
            head_txt = fp.read_text(encoding="utf-8") if fp.is_file() and not fp.is_symlink() else ""

        b_counts = count_instructional_lines(rel, base_txt)
        h_counts = count_instructional_lines(rel, head_txt)
        base_total += b_counts["counted"]
        head_total += h_counts["counted"]
        delta = h_counts["counted"] - b_counts["counted"]
        if delta != 0:
            file_deltas.append(
                {
                    "file": rel,
                    "base_counted": b_counts["counted"],
                    "head_counted": h_counts["counted"],
                    "delta": delta,
                }
            )

    net_delta = head_total - base_total
    changed_files = get_changed_files(repo_dir, base_ref, head_ref)

    backing_tests = [p for p in changed_files if is_regression_test_path(p)]
    backing_linters = [p for p in changed_files if is_linter_or_check_path(p)]
    backing_ablations: list[str] = []
    for p in changed_files:
        if is_ablation_record_path(p):
            raw = read_file_at_ref(repo_dir, head_ref, p) if head_ref else (
                (repo_dir / p).read_text(encoding="utf-8") if (repo_dir / p).is_file() else ""
            )
            if validate_passing_ablation_record(raw):
                backing_ablations.append(p)

    has_backing = bool(backing_tests or backing_linters or backing_ablations)
    passed = (net_delta <= 0) or has_backing

    reason = (
        f"net non-excluded instructional lines delta={net_delta} (<= 0)"
        if net_delta <= 0
        else (
            f"net instructional lines increased by +{net_delta}, backed by "
            f"tests={len(backing_tests)} linters={len(backing_linters)} ablations={len(backing_ablations)}"
            if has_backing
            else f"BLOCKED: unbacked instructional prose increase (+{net_delta} non-excluded lines) without a companion test, linter check, or passing ablation record"
        )
    )

    return {
        "status": "PASS" if passed else "FAIL",
        "tracked_files_count": len(all_files),
        "base_ref": base_ref,
        "head_ref": head_ref or "WORKTREE",
        "base_instructional_lines": base_total,
        "head_instructional_lines": head_total,
        "net_delta": net_delta,
        "file_deltas": file_deltas,
        "backing": {
            "tests": backing_tests,
            "linters": backing_linters,
            "passing_ablations": backing_ablations,
        },
        "reason": reason,
    }


def run_self_test() -> int:
    with tempfile.TemporaryDirectory(prefix="normvm_prose_guard_test_") as td:
        repo = pathlib.Path(td)
        git_run(repo, ["init", "-q"])
        git_run(repo, ["config", "user.name", "Test Bot"])
        git_run(repo, ["config", "user.email", "test@normvm.org"])

        (repo / "AGENTS.md").write_text("# AGENTS\n- Rule 1.\n", encoding="utf-8")
        (repo / "SECURITY.md").write_text("# Security\nReport privately.\n", encoding="utf-8")
        (repo / "CONTRIBUTING.md").write_text("# Contributing\n- Duplicated rule.\n", encoding="utf-8")
        git_run(repo, ["add", "."])
        git_run(repo, ["commit", "-q", "-m", "base"])
        base_sha = git_run(repo, ["rev-parse", "HEAD"]).strip()

        # Case 1: Unbacked prose addition to AGENTS.md -> MUST FAIL
        (repo / "AGENTS.md").write_text("# AGENTS\n- Rule 1.\n- Unbacked new prose rule.\n", encoding="utf-8")
        res1 = evaluate_prose_accretion(repo, base_sha)
        assert res1["status"] == "FAIL" and res1["net_delta"] == 1, f"Case 1 failed: {res1}"

        # Case 2: Same prose addition + companion test -> MUST PASS
        (repo / "tests").mkdir()
        (repo / "tests" / "test_rule.py").write_text("assert True\n", encoding="utf-8")
        res2 = evaluate_prose_accretion(repo, base_sha)
        assert res2["status"] == "PASS" and res2["backing"]["tests"], f"Case 2 failed: {res2}"
        (repo / "tests" / "test_rule.py").unlink()

        # Case 3: Same prose addition + passing ablation record -> MUST PASS
        (repo / "evals" / "results").mkdir(parents=True)
        (repo / "evals" / "results" / "run1.json").write_text(
            json.dumps(
                {
                    "replicates": 3,
                    "summary": {"status": "PASS", "all_retained_pass_thresholds": True},
                    "blocks": [{"block_id": "b1", "decision": "KEEP", "passed_thresholds": True}],
                }
            ),
            encoding="utf-8",
        )
        res3 = evaluate_prose_accretion(repo, base_sha)
        assert res3["status"] == "PASS" and res3["backing"]["passing_ablations"], f"Case 3 failed: {res3}"
        (repo / "evals" / "results" / "run1.json").unlink()

        # Case 4: Exempt SECURITY.md and statutory XML block additions -> MUST PASS
        (repo / "AGENTS.md").write_text(
            "# AGENTS\n- Rule 1.\n```xml-slice\n<P>Amtlicher Gesetzestext.</P>\n```\n",
            encoding="utf-8",
        )
        (repo / "SECURITY.md").write_text("# Security\nReport privately.\nPGP key info.\n", encoding="utf-8")
        res4 = evaluate_prose_accretion(repo, base_sha)
        assert res4["status"] == "PASS" and res4["net_delta"] == 0, f"Case 4 failed: {res4}"

        # Case 5: Removing duplicated prose -> net negative delta -> MUST PASS
        (repo / "CONTRIBUTING.md").write_text("# Contributing\n", encoding="utf-8")
        res5 = evaluate_prose_accretion(repo, base_sha)
        assert res5["status"] == "PASS" and res5["net_delta"] == -1, f"Case 5 failed: {res5}"

    print(
        json.dumps(
            {
                "status": "PROSE_ACCRETION_GUARD_SELFTEST_PASS",
                "cases_verified": 5,
                "unbacked_prose_blocked": True,
                "companion_test_allowed": True,
                "passing_ablation_allowed": True,
                "exempt_security_and_xml_ignored": True,
            }
        )
    )
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="NormVM CI Prose-Accretion Guard")
    parser.add_argument("--repo-dir", type=pathlib.Path, default=pathlib.Path(__file__).resolve().parent.parent)
    parser.add_argument("--base", default="HEAD~1", help="Base git ref/SHA to compare against")
    parser.add_argument("--head", default=None, help="Optional head git ref/SHA (defaults to working tree)")
    parser.add_argument("--json", action="store_true", help="Emit JSON report")
    parser.add_argument("--self-test", action="store_true", help="Run isolated self-tests")
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    report = evaluate_prose_accretion(args.repo_dir.resolve(), args.base, args.head)
    if args.json:
        print(json.dumps(report, indent=2, ensure_ascii=False))
    else:
        print(
            f"PROSE_ACCRETION_{report['status']} "
            f"files={report['tracked_files_count']} "
            f"base_lines={report['base_instructional_lines']} "
            f"head_lines={report['head_instructional_lines']} "
            f"delta={report['net_delta']} "
            f"reason={report['reason']}"
        )
    return 0 if report["status"] == "PASS" else 1


if __name__ == "__main__":
    raise SystemExit(main())
