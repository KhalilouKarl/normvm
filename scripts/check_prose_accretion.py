#!/usr/bin/env python3
"""CI Prose-Accretion Guard for NormVM instructional files.

Blocks pull requests and direct pushes to `main` that increase non-excluded
instructional lines in any tracked contributor/agent instruction file unless
the same change adds or updates:
  - a companion regression test under `tests/`,
  - a targeted deterministic linter/verifier script under `scripts/`, or
  - a passing blinded ablation record in `evals/results/*.json`.

Explicitly exempts `SECURITY.md` vulnerability disclosure procedures, statutory
`§ 5 UrhG` XML blocks, and mandatory `§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB`
compliance notices from instructional line counts.
"""
from __future__ import annotations

import argparse
import ast
import fnmatch
import json
import pathlib
import re
import subprocess
import sys
import tempfile
from typing import Any

ZERO_SHA = "0" * 40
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
VERIFIER_SCRIPT_PREFIXES = (
    "lint_",
    "check_",
    "verify_",
    "audit_",
    "validate_",
    "blind_verify_",
)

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


def is_python_test_path(rel_path: str) -> bool:
    p = rel_path.replace("\\", "/")
    pure = pathlib.PurePosixPath(p)
    parts = pure.parts
    if len(parts) < 2 or parts[0] != "tests":
        return False
    return fnmatch.fnmatch(pure.name, "test_*.py")


def is_rust_test_path(rel_path: str) -> bool:
    p = rel_path.replace("\\", "/")
    pure = pathlib.PurePosixPath(p)
    parts = pure.parts
    if len(parts) < 4 or parts[0] != "crates":
        return False
    return "tests" in parts[2:-1] and pure.name.endswith(".rs") and pure.name != ".rs"


def is_regression_test_path(rel_path: str) -> bool:
    return is_python_test_path(rel_path) or is_rust_test_path(rel_path)


def read_candidate_file(repo_dir: pathlib.Path, head_ref: str | None, rel_path: str) -> str:
    if head_ref:
        return read_file_at_ref(repo_dir, head_ref, rel_path)
    fp = repo_dir / rel_path
    if not fp.is_file() or fp.is_symlink():
        return ""
    try:
        return fp.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        return ""


def _is_unittest_testcase_base(
    base: ast.expr,
    unittest_aliases: set[str],
    testcase_aliases: set[str],
) -> bool:
    if isinstance(base, ast.Name):
        return base.id in testcase_aliases
    if isinstance(base, ast.Attribute) and base.attr in {"TestCase", "IsolatedAsyncioTestCase"}:
        if isinstance(base.value, ast.Name) and base.value.id in unittest_aliases:
            return True
        if (
            isinstance(base.value, ast.Attribute)
            and base.value.attr == "case"
            and isinstance(base.value.value, ast.Name)
            and base.value.value.id in unittest_aliases
        ):
            return True
    return False


def validate_python_test_source(source: str) -> bool:
    """Statically validate that Python test source parses and defines at least one test."""
    if not source or not source.strip():
        return False
    try:
        tree = ast.parse(source)
    except (SyntaxError, ValueError):
        return False

    unittest_aliases: set[str] = set()
    testcase_aliases: set[str] = set()

    for node in tree.body:
        if isinstance(node, ast.Import):
            for alias in node.names:
                if alias.name == "unittest":
                    unittest_aliases.add(alias.asname or "unittest")
                elif alias.name == "unittest.case":
                    # `import unittest.case` binds `unittest` unless aliased
                    if alias.asname is None:
                        unittest_aliases.add("unittest")
        elif isinstance(node, ast.ImportFrom):
            if node.module in {"unittest", "unittest.case"}:
                for alias in node.names:
                    if alias.name in {"TestCase", "IsolatedAsyncioTestCase"}:
                        testcase_aliases.add(alias.asname or alias.name)
        elif isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name.startswith("test_"):
                return True
        elif isinstance(node, ast.ClassDef):
            if any(
                _is_unittest_testcase_base(base, unittest_aliases, testcase_aliases)
                for base in node.bases
            ):
                testcase_aliases.add(node.name)
                for item in node.body:
                    if isinstance(item, (ast.FunctionDef, ast.AsyncFunctionDef)) and item.name.startswith("test_"):
                        return True
    return False


def is_linter_or_check_path(rel_path: str) -> bool:
    p = rel_path.replace("\\", "/")
    if not p.startswith("scripts/"):
        return False
    pure = pathlib.PurePosixPath(p)
    if pure.parent != pathlib.PurePosixPath("scripts"):
        return False
    name = pure.name
    if not (name.endswith(".py") or name.endswith(".sh")):
        return False
    return name.startswith(VERIFIER_SCRIPT_PREFIXES)


def is_ablation_record_path(rel_path: str) -> bool:
    p = rel_path.replace("\\", "/")
    return p.startswith("evals/results/") and p.endswith(".json")


def _git_commit_exists(repo_dir: pathlib.Path, ref: str) -> bool:
    if not ref or ref == ZERO_SHA:
        return False
    proc = subprocess.run(
        ["git", "rev-parse", "--verify", f"{ref}^{{commit}}"],
        cwd=str(repo_dir),
        text=True,
        capture_output=True,
    )
    return proc.returncode == 0


def resolve_base_ref(repo_dir: pathlib.Path, base_ref: str, head_ref: str | None) -> str | None:
    """Resolve base ref safely, handling zero SHAs and initial commits on push events."""
    if _git_commit_exists(repo_dir, base_ref):
        return base_ref
    fallback_target = f"{head_ref or 'HEAD'}~1"
    proc = subprocess.run(
        ["git", "rev-parse", "--verify", f"{fallback_target}^{{commit}}"],
        cwd=str(repo_dir),
        text=True,
        capture_output=True,
    )
    if proc.returncode == 0:
        return proc.stdout.strip()
    return None


def get_changed_files(repo_dir: pathlib.Path, base_ref: str, head_ref: str | None) -> list[str]:
    if head_ref:
        proc = subprocess.run(
            ["git", "diff", "--name-only", f"{base_ref}...{head_ref}"],
            cwd=str(repo_dir),
            text=True,
            capture_output=True,
        )
        if proc.returncode == 0:
            out = proc.stdout
        else:
            out = git_run(repo_dir, ["diff", "--name-only", base_ref, head_ref])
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
    resolved_base = resolve_base_ref(repo_dir, base_ref, head_ref)
    if resolved_base is None:
        head_files = list_tracked_files_at_ref(repo_dir, head_ref) if head_ref else list_tracked_files_in_worktree(repo_dir)
        return {
            "status": "PASS",
            "tracked_files_count": len(head_files),
            "base_ref": base_ref,
            "resolved_base_ref": None,
            "head_ref": head_ref or "WORKTREE",
            "base_instructional_lines": 0,
            "head_instructional_lines": 0,
            "net_delta": 0,
            "file_deltas": [],
            "increased_files": [],
            "backing": {
                "tests": [],
                "linters": [],
                "passing_ablations": [],
            },
            "reason": "initial commit with no parent base ref; skipping accretion diff",
        }

    base_files = set(list_tracked_files_at_ref(repo_dir, resolved_base))
    head_files = set(list_tracked_files_at_ref(repo_dir, head_ref) if head_ref else list_tracked_files_in_worktree(repo_dir))
    all_files = sorted(base_files | head_files)

    base_total = 0
    head_total = 0
    file_deltas: list[dict[str, Any]] = []

    for rel in all_files:
        base_txt = read_file_at_ref(repo_dir, resolved_base, rel) if rel in base_files else ""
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
    increased_files = [d for d in file_deltas if d["delta"] > 0]
    positive_delta_total = sum(d["delta"] for d in increased_files)
    changed_files = get_changed_files(repo_dir, resolved_base, head_ref)

    backing_tests: list[str] = []
    for p in changed_files:
        if not is_regression_test_path(p):
            continue
        if is_python_test_path(p):
            raw = read_candidate_file(repo_dir, head_ref, p)
            if validate_python_test_source(raw):
                backing_tests.append(p)
        else:
            backing_tests.append(p)
    backing_linters = [p for p in changed_files if is_linter_or_check_path(p)]
    backing_ablations: list[str] = []
    for p in changed_files:
        if is_ablation_record_path(p):
            raw = read_candidate_file(repo_dir, head_ref, p)
            if validate_passing_ablation_record(raw):
                backing_ablations.append(p)

    has_backing = bool(backing_tests or backing_linters or backing_ablations)
    passed = (not increased_files) or has_backing

    increased_summary = ", ".join(f"{d['file']}(+{d['delta']})" for d in increased_files)
    reason = (
        f"no tracked file increased instructional lines (net_delta={net_delta})"
        if not increased_files
        else (
            f"instructional lines increased by +{positive_delta_total} across [{increased_summary}], backed by "
            f"tests={len(backing_tests)} linters={len(backing_linters)} ablations={len(backing_ablations)}"
            if has_backing
            else (
                f"BLOCKED: unbacked instructional prose increase (+{positive_delta_total} non-excluded lines "
                f"in [{increased_summary}]) without a companion test, verifier/linter script, or passing ablation record"
            )
        )
    )

    return {
        "status": "PASS" if passed else "FAIL",
        "tracked_files_count": len(all_files),
        "base_ref": base_ref,
        "resolved_base_ref": resolved_base,
        "head_ref": head_ref or "WORKTREE",
        "base_instructional_lines": base_total,
        "head_instructional_lines": head_total,
        "net_delta": net_delta,
        "file_deltas": file_deltas,
        "increased_files": increased_files,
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
        (repo / "CONTRIBUTING.md").write_text("# Contributing\n- Duplicated rule 1.\n- Duplicated rule 2.\n", encoding="utf-8")
        (repo / "site").mkdir()
        (repo / "site" / "agent.txt").write_text("# Agent Brief\n1. Run ./normvm claim\n", encoding="utf-8")
        git_run(repo, ["add", "."])
        git_run(repo, ["commit", "-q", "-m", "base"])
        base_sha = git_run(repo, ["rev-parse", "HEAD"]).strip()

        # Case 1: Unbacked prose addition to AGENTS.md -> MUST FAIL
        (repo / "AGENTS.md").write_text("# AGENTS\n- Rule 1.\n- Unbacked new prose rule.\n", encoding="utf-8")
        res1 = evaluate_prose_accretion(repo, base_sha)
        assert res1["status"] == "FAIL" and res1["net_delta"] == 1, f"Case 1 failed: {res1}"

        # Case 2: Same prose addition + companion test -> MUST PASS
        (repo / "tests").mkdir()
        (repo / "tests" / "test_rule.py").write_text(
            "import unittest\n\n\n"
            "class TestRule(unittest.TestCase):\n"
            "    def test_rule_holds(self) -> None:\n"
            "        self.assertTrue(True)\n",
            encoding="utf-8",
        )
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
        (repo / "CONTRIBUTING.md").write_text("# Contributing\n- Duplicated rule 1.\n", encoding="utf-8")
        res5 = evaluate_prose_accretion(repo, base_sha)
        assert res5["status"] == "PASS" and res5["net_delta"] == -1, f"Case 5 failed: {res5}"

        # Reset working tree for new cases 6-9
        git_run(repo, ["checkout", "--", "."])

        # Case 6: site/agent.txt tracking (unbacked addition fails; targeted verifier script grants backing)
        (repo / "site" / "agent.txt").write_text(
            "# Agent Brief\n1. Run ./normvm claim\n2. Unbacked extra instruction.\n",
            encoding="utf-8",
        )
        res6a = evaluate_prose_accretion(repo, base_sha)
        assert res6a["status"] == "FAIL" and any(d["file"] == "site/agent.txt" for d in res6a["increased_files"]), (
            f"Case 6a failed: {res6a}"
        )
        (repo / "scripts").mkdir()
        (repo / "scripts" / "verify_agent_brief.py").write_text("# verifier\n", encoding="utf-8")
        res6b = evaluate_prose_accretion(repo, base_sha)
        assert res6b["status"] == "PASS" and res6b["backing"]["linters"] == ["scripts/verify_agent_brief.py"], (
            f"Case 6b failed: {res6b}"
        )
        (repo / "scripts" / "verify_agent_brief.py").unlink()
        git_run(repo, ["checkout", "--", "site/agent.txt"])

        # Case 7: Cross-file deletion does not offset an unbacked addition -> MUST FAIL
        (repo / "AGENTS.md").write_text("# AGENTS\n- Rule 1.\n- Sneaky addition.\n", encoding="utf-8")
        (repo / "CONTRIBUTING.md").write_text("# Contributing\n", encoding="utf-8")
        res7 = evaluate_prose_accretion(repo, base_sha)
        assert res7["status"] == "FAIL" and res7["net_delta"] == -1 and len(res7["increased_files"]) == 1, (
            f"Case 7 failed: {res7}"
        )

        # Case 8: Unrelated helper script and fixture edits do NOT grant backing -> MUST FAIL
        (repo / "scripts" / "helper_util.py").write_text("# unrelated helper\n", encoding="utf-8")
        (repo / "fixtures").mkdir()
        (repo / "fixtures" / "sample.json").write_text("{}\n", encoding="utf-8")
        res8 = evaluate_prose_accretion(repo, base_sha)
        assert (
            res8["status"] == "FAIL"
            and not res8["backing"]["tests"]
            and not res8["backing"]["linters"]
        ), f"Case 8 failed: {res8}"
        (repo / "scripts" / "helper_util.py").unlink()
        (repo / "fixtures" / "sample.json").unlink()
        git_run(repo, ["checkout", "--", "."])

        # Case 9: Direct-push commit range evaluation (explicit before..head, zero-SHA fallback, initial commit)
        res9_init = evaluate_prose_accretion(repo, ZERO_SHA, base_sha)
        assert res9_init["status"] == "PASS" and res9_init["resolved_base_ref"] is None, (
            f"Case 9 (initial commit) failed: {res9_init}"
        )
        (repo / "site" / "agent.txt").write_text(
            "# Agent Brief\n1. Run ./normvm claim\n2. Direct push unbacked line.\n",
            encoding="utf-8",
        )
        git_run(repo, ["add", "site/agent.txt"])
        git_run(repo, ["commit", "-q", "-m", "direct push unbacked prose"])
        push_sha = git_run(repo, ["rev-parse", "HEAD"]).strip()
        res9_push = evaluate_prose_accretion(repo, base_sha, push_sha)
        assert res9_push["status"] == "FAIL" and any(d["file"] == "site/agent.txt" for d in res9_push["increased_files"]), (
            f"Case 9 (direct push) failed: {res9_push}"
        )
        res9_zero = evaluate_prose_accretion(repo, ZERO_SHA, push_sha)
        assert res9_zero["status"] == "FAIL" and res9_zero["resolved_base_ref"] == base_sha, (
            f"Case 9 (zero-SHA fallback) failed: {res9_zero}"
        )

        # Reset to base_sha for negative test-backing cases 10-12
        git_run(repo, ["reset", "--hard", "-q", base_sha])
        (repo / "AGENTS.md").write_text("# AGENTS\n- Rule 1.\n- Unbacked new prose rule.\n", encoding="utf-8")

        # Case 10: Non-Python file tests/empty.txt does NOT grant prose backing -> MUST FAIL
        (repo / "tests" / "empty.txt").write_text("", encoding="utf-8")
        res10 = evaluate_prose_accretion(repo, base_sha)
        assert res10["status"] == "FAIL" and not res10["backing"]["tests"], f"Case 10 failed: {res10}"
        (repo / "tests" / "empty.txt").unlink()

        # Case 11: Non-test module tests/helper.py does NOT grant prose backing -> MUST FAIL
        (repo / "tests" / "helper.py").write_text(
            "def test_not_discovered() -> None:\n    assert True\n",
            encoding="utf-8",
        )
        res11 = evaluate_prose_accretion(repo, base_sha)
        assert res11["status"] == "FAIL" and not res11["backing"]["tests"], f"Case 11 failed: {res11}"
        (repo / "tests" / "helper.py").unlink()

        # Case 12: Syntax-broken or test-less tests/test_*.py does NOT grant prose backing -> MUST FAIL
        (repo / "tests" / "test_broken.py").write_text("def test_broken(:\n    pass\n", encoding="utf-8")
        res12a = evaluate_prose_accretion(repo, base_sha)
        assert res12a["status"] == "FAIL" and not res12a["backing"]["tests"], f"Case 12a failed: {res12a}"
        (repo / "tests" / "test_broken.py").unlink()

        (repo / "tests" / "test_no_defs.py").write_text("assert True\n", encoding="utf-8")
        res12b = evaluate_prose_accretion(repo, base_sha)
        assert res12b["status"] == "FAIL" and not res12b["backing"]["tests"], f"Case 12b failed: {res12b}"
        (repo / "tests" / "test_no_defs.py").unlink()

    print(
        json.dumps(
            {
                "status": "PROSE_ACCRETION_GUARD_SELFTEST_PASS",
                "cases_verified": 12,
                "unbacked_prose_blocked": True,
                "companion_test_allowed": True,
                "passing_ablation_allowed": True,
                "exempt_security_and_xml_ignored": True,
                "site_agent_txt_tracked": True,
                "cross_file_offset_blocked": True,
                "unrelated_script_and_fixture_rejected": True,
                "direct_push_range_enforced": True,
                "invalid_test_files_rejected": True,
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
