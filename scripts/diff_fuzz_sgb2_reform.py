#!/usr/bin/env python3
"""10,000-vector Lean 4 vs Rust bit-exact differential fuzz & golden fixture gate for Sgb2Reform2026."""
from __future__ import annotations

import json
import os
import pathlib
import random
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LEAN_CLI = ROOT / "lean" / ".lake" / "build" / "bin" / "normvm-lean-cli"
RUST_CLI = ROOT / "crates" / "target" / "release" / "normvm-cli"
FIXTURE_PATH = ROOT / "fixtures" / "sgb2_reform_2026.json"


def _fmt_row(patched: bool, inp: dict) -> str:
    tag = "SGB2_PATCHED" if patched else "SGB2"
    return " ".join(
        [
            tag,
            str(int(inp["child_age_months"])),
            "1" if inp["beeg_15_elternzeit_active"] else "0",
            str(int(inp["childcare_secured_ep"])),
            str(int(inp["wichtiger_grund_ep"])),
            str(int(inp["exceptional_hardship_31a3_ep"])),
            str(int(inp["employer_part_time_available_ep"])),
            str(int(inp["duty_breach_type"])),
            "1" if inp["cured_or_committed_31a1_s2"] else "0",
            "1" if inp["personal_hearing_requested_31a2"] else "0",
            str(int(inp["regelsatz_cents"])),
            str(int(inp["kdu_cents"])),
        ]
    )


def _fmt_expected(exp: dict) -> str:
    return " ".join(
        [
            str(int(exp["zumutbarkeit_verdict"])),
            "1" if exp["elternzeit_collision"] else "0",
            str(int(exp["sanction_pct"])),
            str(int(exp["sanction_cents"])),
            str(int(exp["payable_regelsatz_cents"])),
            str(int(exp["bridge_grant_euro_100_cents"])),
            str(int(exp["kdu_payable_cents"])),
            "1" if exp["kdu_direct_to_landlord"] else "0",
            "1" if exp["vwvfg_35a_automation_allowed"] else "0",
            "1" if exp["vwvfg_24_fact_elicitation_required"] else "0",
            str(int(exp["missing_facts_mask"])),
        ]
    )


def main() -> int:
    if not LEAN_CLI.is_file():
        print(f"ERROR: missing Lean CLI binary at {LEAN_CLI}", file=sys.stderr)
        return 1
    if not RUST_CLI.is_file():
        print(f"ERROR: missing Rust CLI binary at {RUST_CLI}", file=sys.stderr)
        return 1

    fixtures = json.loads(FIXTURE_PATH.read_text(encoding="utf-8"))["fixtures"]
    batch_lines: list[str] = []
    expected_golden: list[tuple[str, str]] = []
    for fx in fixtures:
        batch_lines.append(_fmt_row(bool(fx["patched"]), fx["input"]))
        expected_golden.append((fx["id"], _fmt_expected(fx["expected"])))

    rng = random.Random(20260701)
    fuzz_count = 10_000
    for i in range(fuzz_count):
        patched = i >= (fuzz_count // 2)
        age = rng.choice([0, 6, 13, 14, 15, 18, 24, 35, 36, 48, rng.randint(0, 72)])
        inp = {
            "child_age_months": age,
            "beeg_15_elternzeit_active": rng.choice([False, True]),
            "childcare_secured_ep": rng.randint(0, 3),
            "wichtiger_grund_ep": rng.randint(0, 3),
            "exceptional_hardship_31a3_ep": rng.randint(0, 3),
            "employer_part_time_available_ep": rng.randint(0, 3),
            "duty_breach_type": rng.randint(0, 2),
            "cured_or_committed_31a1_s2": rng.choice([False, True]),
            "personal_hearing_requested_31a2": rng.choice([False, True]),
            "regelsatz_cents": rng.choice([0, 35100, 45100, 50600, 56300, rng.randint(0, 80000)]),
            "kdu_cents": rng.choice([0, 1, 45000, 75000, rng.randint(0, 150000)]),
        }
        batch_lines.append(_fmt_row(patched, inp))

    payload = "\n".join(batch_lines) + "\n"
    lean_proc = subprocess.run(
        [str(LEAN_CLI), "--batch-sgb2-reform"],
        input=payload,
        text=True,
        capture_output=True,
        check=True,
    )
    rust_proc = subprocess.run(
        [str(RUST_CLI), "--batch-sgb2-reform"],
        input=payload,
        text=True,
        capture_output=True,
        check=True,
    )
    lean_lines = [ln.strip() for ln in lean_proc.stdout.splitlines() if ln.strip()]
    rust_lines = [ln.strip() for ln in rust_proc.stdout.splitlines() if ln.strip()]
    assert len(lean_lines) == len(batch_lines) == len(rust_lines), (
        f"Line count mismatch: lean={len(lean_lines)}, rust={len(rust_lines)}, sent={len(batch_lines)}"
    )

    for idx, (fid, exp_str) in enumerate(expected_golden):
        assert lean_lines[idx] == exp_str, f"Golden {fid} Lean mismatch: got {lean_lines[idx]!r}, want {exp_str!r}"
        assert rust_lines[idx] == exp_str, f"Golden {fid} Rust mismatch: got {rust_lines[idx]!r}, want {exp_str!r}"

    mismatches = 0
    for i in range(len(expected_golden), len(batch_lines)):
        if lean_lines[i] != rust_lines[i]:
            mismatches += 1
            if mismatches <= 5:
                print(
                    f"FUZZ MISMATCH row {i} input={batch_lines[i]!r}: lean={lean_lines[i]!r} rust={rust_lines[i]!r}",
                    file=sys.stderr,
                )
    assert mismatches == 0, f"Found {mismatches} Lean-vs-Rust differential mismatches"
    print(
        json.dumps(
            {
                "status": "SGB2_REFORM_2026_DIFF_FUZZ_PASS",
                "golden_fixtures_passed": f"{len(expected_golden)}/{len(expected_golden)}",
                "differential_fuzz_passed": f"{fuzz_count}/{fuzz_count}",
                "unpatched_fuzz": fuzz_count // 2,
                "patched_fuzz": fuzz_count - (fuzz_count // 2),
                "mismatches": 0,
            },
            indent=2,
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
