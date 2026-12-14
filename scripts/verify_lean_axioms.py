#!/usr/bin/env python3
"""Verify Lean 4 kernel theorem axioms via `#print axioms`.

Pure Python 3.12 standard library verifier shared between scripts/verify_public.sh
and .github/workflows/ci.yml.

Usage:
  python3 scripts/verify_lean_axioms.py
  python3 scripts/verify_lean_axioms.py --lean-dir lean
  python3 scripts/verify_lean_axioms.py --self-test
"""
from __future__ import annotations

import argparse
import pathlib
import re
import subprocess
import sys
from collections.abc import Sequence

ROOT = pathlib.Path(__file__).resolve().parent.parent

ALLOWED_AXIOMS: frozenset[str] = frozenset({"propext", "Classical.choice", "Quot.sound"})

THEOREMS: tuple[str, ...] = (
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
    "NormVM.TatbestandV2.kleene_sound_not",
    "NormVM.TatbestandV2.kleene_sound_and",
    "NormVM.TatbestandV2.kleene_sound_or",
    "NormVM.TatbestandV2.kleene_sound_eval",
    "NormVM.TatbestandV2.kleene_coreTrue_sound",
    "NormVM.TatbestandV2.kleene_coreFalse_sound",
    "NormVM.TatbestandV2.superval_irrelevance_sound",
    "NormVM.TatbestandV2.superval_list_irrelevance_sound",
    "NormVM.TatbestandV2.atypik_ventil_sound",
    "NormVM.TatbestandV2.verdictEnvelopeToKleene_atypik_penumbra",
    "NormVM.TatbestandV2.verdictEnvelopeToKleene_sound",
)

NO_AX_RE = re.compile(r"^'([^']+)' does not depend on any axioms$")
DEP_AX_RE = re.compile(r"^'([^']+)' depends on axioms: \[([^\]]*)\]$")


def parse_print_axioms_output(stdout: str) -> tuple[dict[str, set[str]], list[str]]:
    """Parse Lean `#print axioms` output into {theorem: axioms} and parse errors."""
    seen: dict[str, set[str]] = {}
    errors: list[str] = []
    for raw_line in stdout.splitlines():
        line = raw_line.strip()
        if not line:
            continue
        m_no = NO_AX_RE.match(line)
        if m_no:
            seen[m_no.group(1)] = set()
            continue
        m_dep = DEP_AX_RE.match(line)
        if m_dep:
            axs = {a.strip() for a in m_dep.group(2).split(",") if a.strip()}
            seen[m_dep.group(1)] = axs
            continue
        errors.append(f"unexpected #print axioms output: {line}")
    return seen, errors


def validate_theorem_axioms(
    stdout: str,
    theorems: Sequence[str] = THEOREMS,
    allowed_axioms: frozenset[str] = ALLOWED_AXIOMS,
) -> list[str]:
    """Validate `#print axioms` output against expected theorems and allowed axioms."""
    seen, errors = parse_print_axioms_output(stdout)
    if errors:
        return errors
    for thm in theorems:
        if thm not in seen:
            errors.append(f"missing #print axioms output for {thm}")
            continue
        disallowed = sorted(seen[thm] - allowed_axioms)
        if disallowed:
            errors.append(f"{thm}: disallowed axioms {disallowed}")
    return errors


def verify_lean_axioms(lean_dir: pathlib.Path, theorems: Sequence[str] = THEOREMS) -> int:
    lean_src = "import NormVM\n" + "\n".join(f"#print axioms {t}" for t in theorems) + "\n"
    proc = subprocess.run(
        ["lake", "env", "lean", "--stdin"],
        cwd=lean_dir,
        input=lean_src,
        text=True,
        capture_output=True,
    )
    if proc.returncode != 0:
        print("ERROR: lake env lean axiom check failed:", file=sys.stderr)
        print(proc.stdout, file=sys.stderr)
        print(proc.stderr, file=sys.stderr)
        return 1

    errors = validate_theorem_axioms(proc.stdout, theorems=theorems)
    if errors:
        print("ERROR: Lean kernel axiom audit failed:\n  " + "\n  ".join(errors), file=sys.stderr)
        return 1

    print(f"LEAN_KERNEL_AXIOMS_PASS theorems={len(theorems)} allowed={sorted(ALLOWED_AXIOMS)}")
    return 0


def run_self_test() -> int:
    sample_theorems = ("NormVM.T1", "NormVM.T2")

    # Pass: no axioms + allowed axioms
    ok_out = (
        "'NormVM.T1' does not depend on any axioms\n"
        "'NormVM.T2' depends on axioms: [propext, Classical.choice, Quot.sound]\n"
    )
    assert validate_theorem_axioms(ok_out, theorems=sample_theorems) == []

    # Fail: disallowed sorryAx
    sorry_out = (
        "'NormVM.T1' depends on axioms: [propext, sorryAx]\n"
        "'NormVM.T2' does not depend on any axioms\n"
    )
    errs = validate_theorem_axioms(sorry_out, theorems=sample_theorems)
    assert any("sorryAx" in e for e in errs), f"Expected sorryAx failure, got {errs}"

    # Fail: missing theorem
    missing_out = "'NormVM.T1' does not depend on any axioms\n"
    errs = validate_theorem_axioms(missing_out, theorems=sample_theorems)
    assert any("missing #print axioms output for NormVM.T2" in e for e in errs), f"Expected missing theorem, got {errs}"

    # Fail: unexpected output
    bad_out = "warning: something unexpected\n"
    errs = validate_theorem_axioms(bad_out, theorems=sample_theorems)
    assert any("unexpected #print axioms output" in e for e in errs), f"Expected parse error, got {errs}"

    print("LEAN_KERNEL_AXIOMS_SELFTEST_PASS")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify Lean 4 kernel theorem axioms.")
    parser.add_argument("--lean-dir", type=pathlib.Path, default=ROOT / "lean", help="Path to Lean lake package directory")
    parser.add_argument("--self-test", action="store_true", help="Run isolated self-tests")
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    return verify_lean_axioms(args.lean_dir.resolve())


if __name__ == "__main__":
    raise SystemExit(main())
