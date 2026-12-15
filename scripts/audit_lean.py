#!/usr/bin/env python3
"""Lean 4 soundness and witness source audit for NormVM.

Recursively scans all `.lean` files under one or more root directories
(default: `lean/` and `clusters/`, skipping any `.lake/` directories),
strips Lean 4 line (`--`) and nested block (`/- ... -/`) comments while
respecting string and character literals, and rejects any word-bounded
occurrences of prohibited proof/soundness escape tokens:
  sorry, admit, Float, native_decide, axiom, sorryAx,
  unsafe, implemented_by, extern, ofReduceBool, ofReduceNat.

With `--check-witnesses`, also verifies that every discovered `core.lean`
contains non-comment, non-string-literal witness identifiers for `holds`,
`negated`, and `boundary`.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
import tempfile
from collections.abc import Sequence
from pathlib import Path
from typing import Any

DEFAULT_ROOTS: tuple[Path, ...] = (Path("lean"), Path("clusters"))

BANNED_TOKENS: tuple[str, ...] = (
    "sorry",
    "admit",
    "Float",
    "native_decide",
    "axiom",
    "sorryAx",
    "unsafe",
    "implemented_by",
    "extern",
    "ofReduceBool",
    "ofReduceNat",
)

REQUIRED_WITNESSES: tuple[str, ...] = (
    "holds",
    "negated",
    "boundary",
)

PATTERNS: dict[str, re.Pattern[str]] = {
    token: re.compile(rf"\b{re.escape(token)}\b") for token in BANNED_TOKENS
}

WITNESS_PATTERNS: dict[str, re.Pattern[str]] = {
    witness: re.compile(rf"\b[A-Za-z0-9_']*{re.escape(witness)}[A-Za-z0-9_']*\b", re.IGNORECASE)
    for witness in REQUIRED_WITNESSES
}


def strip_lean_comments(text: str) -> str:
    """Strip Lean 4 line (`--`) and nested block (`/- ... -/`) comments.

    Preserves newline characters so line numbers remain accurate for reporting.
    Respects string literals (`"..."`) and character literals (`'c'`) outside
    comments so `--` or `/-` inside literals cannot mask subsequent code.
    """
    out: list[str] = []
    n = len(text)
    i = 0
    block_depth = 0
    in_string = False

    while i < n:
        ch = text[i]

        if block_depth > 0:
            if ch == "/" and i + 1 < n and text[i + 1] == "-":
                block_depth += 1
                out.append("  ")
                i += 2
            elif ch == "-" and i + 1 < n and text[i + 1] == "/":
                block_depth -= 1
                out.append("  ")
                i += 2
            elif ch == "\n":
                out.append("\n")
                i += 1
            else:
                out.append(" ")
                i += 1
            continue

        if in_string:
            if ch == "\\" and i + 1 < n:
                out.append(ch)
                out.append(text[i + 1])
                i += 2
            elif ch == '"':
                in_string = False
                out.append(ch)
                i += 1
            else:
                out.append(ch)
                i += 1
            continue

        # Outside comments and strings
        if ch == '"':
            in_string = True
            out.append(ch)
            i += 1
        elif ch == "'" and (i == 0 or not (text[i - 1].isalnum() or text[i - 1] == "_")):
            # Character literal such as '"' or '\'' or '/'
            if i + 3 < n and text[i + 1] == "\\" and text[i + 3] == "'":
                out.append(text[i : i + 4])
                i += 4
            elif i + 2 < n and text[i + 1] not in ("\n", "\\") and text[i + 2] == "'":
                out.append(text[i : i + 3])
                i += 3
            else:
                out.append(ch)
                i += 1
        elif ch == "-" and i + 1 < n and text[i + 1] == "-":
            # Line comment until newline (preserve newline)
            i += 2
            while i < n and text[i] != "\n":
                i += 1
        elif ch == "/" and i + 1 < n and text[i + 1] == "-":
            block_depth = 1
            out.append("  ")
            i += 2
        else:
            out.append(ch)
            i += 1

    return "".join(out)


def audit_text(text: str) -> list[dict[str, Any]]:
    """Audit a single Lean 4 source string and return all violations."""
    stripped = strip_lean_comments(text)
    findings: list[dict[str, Any]] = []
    for lineno, line in enumerate(stripped.splitlines(), start=1):
        for label, rx in PATTERNS.items():
            for match in rx.finditer(line):
                findings.append(
                    {
                        "token": label,
                        "line": lineno,
                        "column": match.start() + 1,
                    }
                )
    return findings


def _strip_lean_string_literals(text: str) -> str:
    """Replace Lean double-quoted string literal contents with spaces.

    Assumes comments have already been stripped via `strip_lean_comments`.
    Preserves newlines and respects escaped characters and character literals.
    """
    out: list[str] = []
    n = len(text)
    i = 0
    in_string = False

    while i < n:
        ch = text[i]
        if in_string:
            if ch == "\\" and i + 1 < n:
                out.append("  ")
                i += 2
            elif ch == '"':
                in_string = False
                out.append(" ")
                i += 1
            elif ch == "\n":
                out.append("\n")
                i += 1
            else:
                out.append(" ")
                i += 1
            continue

        if ch == '"':
            in_string = True
            out.append(" ")
            i += 1
        elif ch == "'" and (i == 0 or not (text[i - 1].isalnum() or text[i - 1] == "_")):
            if i + 3 < n and text[i + 1] == "\\" and text[i + 3] == "'":
                out.append(text[i : i + 4])
                i += 4
            elif i + 2 < n and text[i + 1] not in ("\n", "\\") and text[i + 2] == "'":
                out.append(text[i : i + 3])
                i += 3
            else:
                out.append(ch)
                i += 1
        else:
            out.append(ch)
            i += 1

    return "".join(out)


def check_witnesses_text(text: str) -> list[str]:
    """Return any required witness names missing from non-comment Lean code."""
    stripped = _strip_lean_string_literals(strip_lean_comments(text))
    missing: list[str] = []
    for witness, rx in WITNESS_PATTERNS.items():
        if not rx.search(stripped):
            missing.append(witness)
    return missing


def discover_lean_files(root: Path) -> list[Path]:
    """Recursively find all `.lean` files under `root`, excluding `.lake/`."""
    if not root.exists():
        return []
    if root.is_file():
        return [root] if root.suffix == ".lean" else []
    files: list[Path] = []
    for path in sorted(root.rglob("*.lean")):
        rel_parts = path.relative_to(root).parts
        if ".lake" in rel_parts:
            continue
        files.append(path)
    return files


def discover_lean_files_multi(roots: Sequence[Path]) -> list[Path]:
    """Discover `.lean` files across one or more roots, deduplicated in order."""
    seen: set[Path] = set()
    files: list[Path] = []
    for root in roots:
        for path in discover_lean_files(root):
            resolved = path.resolve()
            if resolved in seen:
                continue
            seen.add(resolved)
            files.append(path)
    return files


def audit_directories(roots: Sequence[Path]) -> tuple[list[Path], int, list[dict[str, Any]]]:
    """Audit all `.lean` files across `roots` (skipping `.lake/`)."""
    lean_files = discover_lean_files_multi(roots)
    total_lines = 0
    violations: list[dict[str, Any]] = []
    for path in lean_files:
        text = path.read_text(encoding="utf-8")
        total_lines += len(text.splitlines())
        for finding in audit_text(text):
            violations.append(
                {
                    "file": path.as_posix(),
                    **finding,
                }
            )
    return lean_files, total_lines, violations


def audit_directory(root: Path) -> tuple[list[Path], int, list[dict[str, Any]]]:
    """Audit all `.lean` files under `root` (skipping `.lake/`)."""
    return audit_directories([root])


def audit_witnesses(lean_files: Sequence[Path]) -> tuple[list[Path], list[dict[str, Any]]]:
    """Verify non-comment `holds`, `negated`, and `boundary` witnesses in each `core.lean`."""
    checked: list[Path] = []
    violations: list[dict[str, Any]] = []
    for path in lean_files:
        if path.name != "core.lean":
            continue
        checked.append(path)
        text = path.read_text(encoding="utf-8")
        for missing in check_witnesses_text(text):
            violations.append(
                {
                    "file": path.as_posix(),
                    "missing_witness": missing,
                }
            )
    return checked, violations


def run_self_test() -> int:
    """Verify comment stripping, pattern matching, multi-root discovery, and witness checks."""
    clean_source = """-- Comments may mention sorry, admit, Float, native_decide, axiom, sorryAx
/- Nested block comment:
   unsafe implemented_by extern
   /- inner nested comment: ofReduceBool ofReduceNat -/
   still inside comment: private axiom foo : False
-/
/-- Doc comment mentioning sorry and unsafe -/
def quoteChar : Char := '"'
partial def batchLoop (n : Nat) : IO Unit := do
  if n == 0 then pure () else batchLoop (n - 1)
theorem ok : True := trivial
"""
    clean_findings = audit_text(clean_source)
    assert not clean_findings, f"Expected 0 violations on clean source, got {clean_findings}"

    # String literal containing comment markers must not mask subsequent code
    string_bypass = 'def s := "--" ; private axiom hidden_after_str : False\n'
    str_findings = audit_text(string_bypass)
    assert {f["token"] for f in str_findings} == {"axiom"}, (
        f"Expected axiom detection after string literal, got {str_findings}"
    )

    adversarial_snippets: list[tuple[str, str]] = [
        ("axiom", "private axiom canary_priv_axiom : True\n"),
        ("axiom", "protected axiom canary_prot_axiom : True\n"),
        ("axiom", "@[irreducible] axiom canary_attr_axiom : True\n"),
        ("sorry", "theorem t : False := by sorry\n"),
        ("admit", "theorem t : False := by admit\n"),
        ("Float", "def x : Float := 0.0\n"),
        ("native_decide", "theorem t : true = true := by native_decide\n"),
        ("sorryAx", "def s : True := sorryAx True false\n"),
        ("unsafe", "unsafe def u : Nat := 0\n"),
        ("implemented_by", "@[implemented_by u] def i : Nat := 1\n"),
        ("extern", '@[extern "c_fn"] opaque e : Nat\n'),
        ("ofReduceBool", "def r := Lean.ofReduceBool\n"),
        ("ofReduceNat", "def r := Lean.ofReduceNat\n"),
    ]
    for expected_token, snippet in adversarial_snippets:
        got = audit_text(snippet)
        tokens = {f["token"] for f in got}
        assert expected_token in tokens, (
            f"Expected {expected_token!r} on snippet {snippet!r}, got {got}"
        )

    # Witness checks: clean non-comment witnesses pass; comments/strings alone fail
    clean_witness_core = """-- Doc comment
theorem holds_witness : True := trivial
theorem negated_witness : True := trivial
theorem boundary_witness : True := trivial
"""
    assert check_witnesses_text(clean_witness_core) == [], (
        f"Expected clean witnesses to pass, got {check_witnesses_text(clean_witness_core)}"
    )

    comment_only_line = """-- holds negated boundary
theorem ok : True := trivial
"""
    assert set(check_witnesses_text(comment_only_line)) == set(REQUIRED_WITNESSES), (
        f"Expected all witnesses missing for line-comment-only core.lean, got {check_witnesses_text(comment_only_line)}"
    )

    comment_only_block = """/- holds
   /- negated -/
   boundary
-/
theorem ok : True := trivial
"""
    assert set(check_witnesses_text(comment_only_block)) == set(REQUIRED_WITNESSES), (
        f"Expected all witnesses missing for block-comment-only core.lean, got {check_witnesses_text(comment_only_block)}"
    )

    string_only_witness = """def fake : String := "holds negated boundary"
"""
    assert set(check_witnesses_text(string_only_witness)) == set(REQUIRED_WITNESSES), (
        f"Expected all witnesses missing for string-only core.lean, got {check_witnesses_text(string_only_witness)}"
    )

    partial_witness = """theorem holds_witness : True := trivial
theorem negated_witness : True := trivial
-- boundary
"""
    assert check_witnesses_text(partial_witness) == ["boundary"], (
        f"Expected only 'boundary' missing, got {check_witnesses_text(partial_witness)}"
    )

    # Directory-level discovery checks: top-level files, nested files, .lake exclusion,
    # multi-root (lean/ + clusters/), export.lean, helper.lean, and witness auditing
    with tempfile.TemporaryDirectory() as tmp:
        lean_root = Path(tmp) / "lean"
        clusters_root = Path(tmp) / "clusters"
        cluster_dir = clusters_root / "bkgg" / "s6a_kinderzuschlag"
        (lean_root / "NormVM" / "Sub").mkdir(parents=True)
        (lean_root / ".lake" / "build").mkdir(parents=True)
        (cluster_dir / "helpers").mkdir(parents=True)
        (clusters_root / ".lake" / "build").mkdir(parents=True)

        # Clean baseline + ignored .lake files containing banned tokens
        (lean_root / "NormVM.lean").write_text("import NormVM.Sub.Ok\n", encoding="utf-8")
        (lean_root / "Main.lean").write_text("def main : IO Unit := pure ()\n", encoding="utf-8")
        (lean_root / "NormVM" / "Sub" / "Ok.lean").write_text("def ok : Nat := 1\n", encoding="utf-8")
        (lean_root / ".lake" / "build" / "Ignored.lean").write_text(
            "private axiom ignored : False\ndef s := sorry\n", encoding="utf-8"
        )
        (clusters_root / ".lake" / "build" / "IgnoredCluster.lean").write_text(
            "unsafe def ignored : Nat := 0\n", encoding="utf-8"
        )
        (cluster_dir / "core.lean").write_text(clean_witness_core, encoding="utf-8")
        (cluster_dir / "export.lean").write_text("def exp : Nat := 1\n", encoding="utf-8")
        (cluster_dir / "helper.lean").write_text("def helper : Nat := 2\n", encoding="utf-8")

        files, _, violations = audit_directory(lean_root)
        assert len(files) == 3, f"Expected 3 audited files under lean/ (excluding .lake), got {files}"
        assert not violations, f"Expected 0 violations when only .lake has banned tokens, got {violations}"

        # Multi-root scan across lean/ + clusters/
        multi_files, _, multi_violations = audit_directories([lean_root, clusters_root])
        assert len(multi_files) == 6, (
            f"Expected 6 audited files across lean/ and clusters/, got {multi_files}"
        )
        assert not multi_violations, f"Expected 0 multi-root violations, got {multi_violations}"
        checked_cores, witness_violations = audit_witnesses(multi_files)
        assert len(checked_cores) == 1 and not witness_violations, (
            f"Expected 1 clean core.lean witness check, got {checked_cores}, {witness_violations}"
        )

        # Top-level lean/NormVM.lean
        (lean_root / "NormVM.lean").write_text("theorem bad : True := by sorry\n", encoding="utf-8")
        _, _, violations = audit_directory(lean_root)
        assert any(v["file"].endswith("NormVM.lean") and v["token"] == "sorry" for v in violations), (
            f"Expected violation in top-level NormVM.lean, got {violations}"
        )
        (lean_root / "NormVM.lean").write_text("import NormVM.Sub.Ok\n", encoding="utf-8")

        # Top-level lean/Main.lean
        (lean_root / "Main.lean").write_text("unsafe def bad : Nat := 0\n", encoding="utf-8")
        _, _, violations = audit_directory(lean_root)
        assert any(v["file"].endswith("Main.lean") and v["token"] == "unsafe" for v in violations), (
            f"Expected violation in top-level Main.lean, got {violations}"
        )
        (lean_root / "Main.lean").write_text("def main : IO Unit := pure ()\n", encoding="utf-8")

        # Nested lean/NormVM/Sub/CanaryNested.lean
        nested = lean_root / "NormVM" / "Sub" / "CanaryNested.lean"
        nested.write_text("theorem bad : True := by sorry\n", encoding="utf-8")
        _, _, violations = audit_directory(lean_root)
        assert any(v["file"].endswith("CanaryNested.lean") and v["token"] == "sorry" for v in violations), (
            f"Expected violation in nested file, got {violations}"
        )
        nested.unlink()

        # Cluster export.lean violation caught in multi-root scan
        (cluster_dir / "export.lean").write_text(
            "theorem canary_export_sorry : True := by sorry\n", encoding="utf-8"
        )
        _, _, multi_violations = audit_directories([lean_root, clusters_root])
        assert any(
            v["file"].endswith("export.lean") and v["token"] == "sorry" for v in multi_violations
        ), f"Expected violation in cluster export.lean, got {multi_violations}"
        (cluster_dir / "export.lean").write_text("def exp : Nat := 1\n", encoding="utf-8")

        # Cluster helper.lean and nested helper violation caught in multi-root scan
        (cluster_dir / "helper.lean").write_text(
            "def canary_sorry_ax : True := sorryAx True false\n", encoding="utf-8"
        )
        nested_helper = cluster_dir / "helpers" / "nested_helper.lean"
        nested_helper.write_text("unsafe def canary_unsafe : Nat := 0\n", encoding="utf-8")
        _, _, multi_violations = audit_directories([lean_root, clusters_root])
        assert any(
            v["file"].endswith("helper.lean") and v["token"] == "sorryAx" for v in multi_violations
        ), f"Expected violation in cluster helper.lean, got {multi_violations}"
        assert any(
            v["file"].endswith("nested_helper.lean") and v["token"] == "unsafe"
            for v in multi_violations
        ), f"Expected violation in nested cluster helper, got {multi_violations}"
        (cluster_dir / "helper.lean").write_text("def helper : Nat := 2\n", encoding="utf-8")
        nested_helper.unlink()

        # Comment-only witnesses in cluster core.lean rejected by audit_witnesses
        (cluster_dir / "core.lean").write_text(comment_only_line, encoding="utf-8")
        cluster_files = discover_lean_files(clusters_root)
        _, witness_violations = audit_witnesses(cluster_files)
        assert {v["missing_witness"] for v in witness_violations} == set(REQUIRED_WITNESSES), (
            f"Expected comment-only witnesses in core.lean to fail, got {witness_violations}"
        )

    print(
        json.dumps(
            {
                "status": "LEAN_AUDIT_SELFTEST_PASS",
                "adversarial_snippets_checked": len(adversarial_snippets),
                "witness_cases_checked": 5,
                "directory_cases_checked": 8,
                "banned_tokens": list(BANNED_TOKENS),
                "required_witnesses": list(REQUIRED_WITNESSES),
            }
        )
    )
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Audit Lean 4 sources recursively for soundness escapes and witnesses."
    )
    parser.add_argument(
        "--root",
        dest="roots",
        action="extend",
        nargs="+",
        type=Path,
        default=None,
        help="Root directory or file(s) containing Lean 4 sources (default: lean clusters)",
    )
    parser.add_argument(
        "--check-witnesses",
        action="store_true",
        help="Verify each discovered core.lean has non-comment holds, negated, and boundary witnesses",
    )
    parser.add_argument(
        "--self-test",
        action="store_true",
        help="Run built-in clean and adversarial self-tests",
    )
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    roots = args.roots if args.roots is not None else list(DEFAULT_ROOTS)
    lean_files, total_lines, violations = audit_directories(roots)
    if not lean_files:
        roots_desc = ", ".join(r.as_posix() for r in roots)
        print(f"ERROR: no .lean files found under {roots_desc}", file=sys.stderr)
        return 1

    witness_violations: list[dict[str, Any]] = []
    checked_cores: list[Path] = []
    if args.check_witnesses:
        checked_cores, witness_violations = audit_witnesses(lean_files)
        if not checked_cores:
            roots_desc = ", ".join(r.as_posix() for r in roots)
            print(
                f"ERROR: --check-witnesses requested but no core.lean found under {roots_desc}",
                file=sys.stderr,
            )
            return 1

    if violations or witness_violations:
        lines = [
            f"  {v['file']}:{v['line']}:{v['column']}: forbidden token '{v['token']}'"
            for v in violations
        ]
        lines.extend(
            f"  {v['file']}: missing non-comment witness '{v['missing_witness']}'"
            for v in witness_violations
        )
        print(
            "ERROR: Lean 4 soundness audit failed:\n" + "\n".join(lines),
            file=sys.stderr,
        )
        return 1

    zero_summary = " ".join(f"{tok}=0" for tok in BANNED_TOKENS)
    witness_summary = f" witnesses={len(checked_cores)}" if args.check_witnesses else ""
    print(
        f"LEAN_AUDIT_PASS files={len(lean_files)} lines={total_lines}{witness_summary} {zero_summary}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
