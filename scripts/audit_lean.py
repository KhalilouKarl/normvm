#!/usr/bin/env python3
"""Lean 4 soundness source audit for NormVM.

Recursively scans all `.lean` files under `lean/` (skipping `lean/.lake/`),
strips Lean 4 line (`--`) and nested block (`/- ... -/`) comments while
respecting string and character literals, and rejects any word-bounded
occurrences of prohibited proof/soundness escape tokens:
  sorry, admit, Float, native_decide, axiom, sorryAx,
  unsafe, implemented_by, extern, ofReduceBool, ofReduceNat.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
import tempfile
from pathlib import Path
from typing import Any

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

PATTERNS: dict[str, re.Pattern[str]] = {
    token: re.compile(rf"\b{re.escape(token)}\b") for token in BANNED_TOKENS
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


def discover_lean_files(root: Path) -> list[Path]:
    """Recursively find all `.lean` files under `root`, excluding `.lake/`."""
    if not root.exists():
        return []
    files: list[Path] = []
    for path in sorted(root.rglob("*.lean")):
        rel_parts = path.relative_to(root).parts
        if ".lake" in rel_parts:
            continue
        files.append(path)
    return files


def audit_directory(root: Path) -> tuple[list[Path], int, list[dict[str, Any]]]:
    """Audit all `.lean` files under `root` (skipping `.lake/`)."""
    lean_files = discover_lean_files(root)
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


def run_self_test() -> int:
    """Verify comment stripping, pattern matching, and recursive discovery."""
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

    # Directory-level discovery checks: top-level files, nested files, and .lake exclusion
    with tempfile.TemporaryDirectory() as tmp:
        lean_root = Path(tmp) / "lean"
        (lean_root / "NormVM" / "Sub").mkdir(parents=True)
        (lean_root / ".lake" / "build").mkdir(parents=True)

        # Clean baseline + ignored .lake file containing banned tokens
        (lean_root / "NormVM.lean").write_text("import NormVM.Sub.Ok\n", encoding="utf-8")
        (lean_root / "Main.lean").write_text("def main : IO Unit := pure ()\n", encoding="utf-8")
        (lean_root / "NormVM" / "Sub" / "Ok.lean").write_text("def ok : Nat := 1\n", encoding="utf-8")
        (lean_root / ".lake" / "build" / "Ignored.lean").write_text(
            "private axiom ignored : False\ndef s := sorry\n", encoding="utf-8"
        )

        files, _, violations = audit_directory(lean_root)
        assert len(files) == 3, f"Expected 3 audited files (excluding .lake), got {files}"
        assert not violations, f"Expected 0 violations when only .lake has banned tokens, got {violations}"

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

    print(
        json.dumps(
            {
                "status": "LEAN_AUDIT_SELFTEST_PASS",
                "adversarial_snippets_checked": len(adversarial_snippets),
                "directory_cases_checked": 4,
                "banned_tokens": list(BANNED_TOKENS),
            }
        )
    )
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Audit Lean 4 sources recursively for soundness escapes."
    )
    parser.add_argument(
        "--root",
        type=Path,
        default=Path("lean"),
        help="Root directory containing Lean 4 sources (default: lean)",
    )
    parser.add_argument(
        "--self-test",
        action="store_true",
        help="Run built-in clean and adversarial self-tests",
    )
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    lean_files, total_lines, violations = audit_directory(args.root)
    if not lean_files:
        print(f"ERROR: no .lean files found under {args.root}", file=sys.stderr)
        return 1

    if violations:
        lines = [
            f"  {v['file']}:{v['line']}:{v['column']}: forbidden token '{v['token']}'"
            for v in violations
        ]
        print(
            "ERROR: Lean 4 soundness audit failed:\n" + "\n".join(lines),
            file=sys.stderr,
        )
        return 1

    zero_summary = " ".join(f"{tok}=0" for tok in BANNED_TOKENS)
    print(f"LEAN_AUDIT_PASS files={len(lean_files)} lines={total_lines} {zero_summary}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
