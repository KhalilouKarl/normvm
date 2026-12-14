#!/usr/bin/env python3
"""Public CI Architectural Invariants Checker (v2 Pack & Zero-Skip Integrity).

Checks core repository invariants across NormVM public artifacts:
  1. scripts/normvm_task.py --self-test passes (no interstitial auto-skip injection)
  2. Zero skip_norms entries inside Wave 1/2 packs under packs/*/*.pack.json
  3. site/federal/{index,batches}.json and site/laender/{index,batches}.json count parity
  4. .github/workflows/blind-verify.yml fails closed on infra blocks (never exit 0 on rc==2)
  5. lean/NormVM/TatbestandV2.lean compiles pure-core with zero forbidden tokens
  6. examples/agg_v2_showcase.pack.json exists and passes verify_pack.py --lite

Usage:
  python3 scripts/verify_architectural_invariants.py [--require-full-lean]
"""
from __future__ import annotations

import argparse
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from audit_tatbestand_semantic import SEMANTIC_GATE_COUNT  # noqa: E402

SEMANTIC_GATE_COUNT_FILES = (
    "AGENTS.md",
    "scripts/audit_tatbestand_semantic.py",
    "scripts/verify_pack.py",
    "normvm",
    ".github/workflows/ci-judge.yml",
    ".github/workflows/blind-verify.yml",
)

SEMANTIC_GATE_COUNT_RX = re.compile(
    r"\b(?P<c1>\d+)\s*[- ]?(?:gate\s+(?:deterministic\s+)?semantic|gate\s+lite\s+gate|semantic\s+(?:faithfulness\s+)?gates?)\b"
    r"|\bGates?\s+1[–-](?P<c2>\d+)\b"
    r"|\ball\s+(?P<c3>\d+)\s+gates?\b",
    re.I,
)

FORBIDDEN_LEAN_TOKENS = (
    ("sorry", re.compile(r"\bsorry\b")),
    ("admit", re.compile(r"\badmit\b")),
    ("Float", re.compile(r"\bFloat\b")),
    ("native_decide", re.compile(r"\bnative_decide\b")),
    ("axiom", re.compile(r"(?m)^\s*axiom\b")),
    ("unsafe", re.compile(r"\bunsafe\b")),
)


def _find_lake() -> str | None:
    found = shutil.which("lake")
    if found:
        return found
    elan_lake = pathlib.Path.home() / ".elan" / "bin" / "lake"
    if elan_lake.is_file():
        return str(elan_lake)
    return None


def _env_with_elan() -> dict[str, str]:
    env = dict(os.environ)
    elan_bin = pathlib.Path.home() / ".elan" / "bin"
    if elan_bin.is_dir():
        env["PATH"] = f"{elan_bin}:{env.get('PATH', '')}"
    return env


def _check_queue_parity(rel_dir: str) -> list[str]:
    errs: list[str] = []
    idx_p = ROOT / rel_dir / "index.json"
    bat_p = ROOT / rel_dir / "batches.json"
    if not idx_p.is_file() or not bat_p.is_file():
        return [f"missing {rel_dir}/index.json or batches.json"]
    idx = json.loads(idx_p.read_text(encoding="utf-8"))
    bats = json.loads(bat_p.read_text(encoding="utf-8")).get("batches") or []
    c = idx.get("corpus") or {}
    if int(c.get("batches_total", -1)) != len(bats):
        errs.append(f"{rel_dir}: corpus.batches_total={c.get('batches_total')} != len(batches)={len(bats)}")
    n_open = sum(1 for b in bats if b.get("status") == "open")
    n_staged = sum(1 for b in bats if b.get("status") == "staged")
    if int(c.get("batches_open", -1)) != n_open:
        errs.append(f"{rel_dir}: corpus.batches_open={c.get('batches_open')} != {n_open}")
    if int(c.get("batches_staged", -1)) != n_staged:
        errs.append(f"{rel_dir}: corpus.batches_staged={c.get('batches_staged')} != {n_staged}")
    return errs


def check_semantic_gate_count_drift(root: pathlib.Path = ROOT, expected: int = SEMANTIC_GATE_COUNT) -> list[str]:
    """Assert all six docs/scripts/workflows report the exact SEMANTIC_GATE_COUNT."""
    errs: list[str] = []
    for rel in SEMANTIC_GATE_COUNT_FILES:
        fpath = root / rel
        if not fpath.is_file():
            errs.append(f"gate-count drift check: missing file {rel}")
            continue
        lines = fpath.read_text(encoding="utf-8").splitlines()
        matched = 0
        for lineno, line in enumerate(lines, 1):
            for m in SEMANTIC_GATE_COUNT_RX.finditer(line):
                val_s = m.group("c1") or m.group("c2") or m.group("c3")
                if val_s is None:
                    continue
                matched += 1
                val = int(val_s)
                if val != expected:
                    errs.append(
                        f"{rel}:{lineno}: stale semantic gate count {val} != SEMANTIC_GATE_COUNT ({expected}) in {m.group(0)!r}"
                    )
        if matched == 0:
            errs.append(f"{rel}: no semantic gate count reference found (expected {expected})")
    return errs


def run_checks(require_full_lean: bool = False) -> dict[str, Any]:
    failures: list[str] = []

    # 1. normvm_task.py --self-test
    tp = subprocess.run([sys.executable, str(ROOT / "scripts" / "normvm_task.py"), "--self-test"], cwd=ROOT, text=True, capture_output=True)
    if tp.returncode != 0 or "NORMVM_TASK_SELFTEST_PASS" not in tp.stdout:
        failures.append(f"normvm_task --self-test failed: {tp.stdout}\n{tp.stderr}")

    # 2. Zero Wave 1/2 skip_norms across packs/
    packs_dir = ROOT / "packs"
    if packs_dir.is_dir():
        for p in sorted(packs_dir.rglob("*.pack.json")):
            doc = json.loads(p.read_text(encoding="utf-8"))
            skips = doc.get("skip_norms") or []
            if not skips:
                continue
            wave = doc.get("wave")
            if wave is None and isinstance(doc.get("batch_id"), str):
                mw = re.search(r"_w([1-4])_", doc["batch_id"])
                if mw:
                    wave = int(mw.group(1))
            if wave not in (3, 4):
                failures.append(f"{p.relative_to(ROOT)}: wave={wave} contains {len(skips)} forbidden skip_norms")
            for idx_s, sk in enumerate(skips):
                if len(str(sk.get("note", "")).strip()) < 20:
                    failures.append(f"{p.relative_to(ROOT)}: skip_norms[{idx_s}] note < 20 chars")

    # 3. Queue index/batches parity (federal & laender)
    failures.extend(_check_queue_parity("site/federal"))
    if (ROOT / "site" / "laender" / "index.json").is_file():
        failures.extend(_check_queue_parity("site/laender"))

    # 4. Blind verifier fail-closed check (no exit 0 on returncode == 2)
    bv_path = ROOT / ".github" / "workflows" / "blind-verify.yml"
    bv_txt = bv_path.read_text(encoding="utf-8") if bv_path.is_file() else ""
    rc2_block = re.search(r"if vp\.returncode == 2:(.*?)(?:if vp\.returncode != 0:|failures\.append)", bv_txt, re.S)
    if not rc2_block:
        failures.append("blind-verify.yml: missing vp.returncode == 2 handler")
    else:
        blk = rc2_block.group(1)
        if "sys.exit(0)" in blk or "sys.exit(1)" not in blk or "verifier-infra-blocked" not in blk:
            failures.append("blind-verify.yml: rc == 2 handler must label verifier-infra-blocked and sys.exit(1), never sys.exit(0)")

    # 5. TatbestandV2.lean purity check
    lean_v2 = ROOT / "lean" / "NormVM" / "TatbestandV2.lean"
    if not lean_v2.is_file():
        failures.append("missing lean/NormVM/TatbestandV2.lean")
    else:
        ltxt = lean_v2.read_text(encoding="utf-8")
        for tok, rx in FORBIDDEN_LEAN_TOKENS:
            if rx.search(ltxt):
                failures.append(f"TatbestandV2.lean: forbidden token '{tok}'")

    # 6. Flagship AGG pack.v2 showcase --lite verification
    showcase = ROOT / "examples" / "agg_v2_showcase.pack.json"
    if not showcase.is_file():
        failures.append("missing examples/agg_v2_showcase.pack.json")
    else:
        vp = subprocess.run(
            [sys.executable, str(ROOT / "scripts" / "verify_pack.py"), "--lite", str(showcase)],
            cwd=ROOT, text=True, capture_output=True,
        )
        if vp.returncode != 0:
            failures.append(f"agg_v2_showcase.pack.json --lite failed: {vp.stdout}\n{vp.stderr}")

    # 7. Doctrinal bug canary Z3 check (8/8 sensitivity + specificity)
    canary_p = ROOT / "scripts" / "canary_blind_verifier.py"
    if not canary_p.is_file():
        failures.append("missing scripts/canary_blind_verifier.py")
    else:
        cp = subprocess.run(
            [sys.executable, str(canary_p), "--offline-z3"],
            cwd=ROOT, text=True, capture_output=True,
        )
        if cp.returncode != 0 or "CANARY_BLIND_VERIFIER_Z3_PASS" not in cp.stdout:
            failures.append(f"canary_blind_verifier --offline-z3 failed: {cp.stdout}\n{cp.stderr}")

    # 8. 12-spec v2 differential fuzzer (fail-closed on missing normvm-cli; 3-way Lean when --require-full-lean)
    fuzz_p = ROOT / "scripts" / "fuzz_tatbestand_v2.py"
    cli_bin = ROOT / "crates" / "target" / "release" / "normvm-cli"
    lake_bin = _find_lake()
    sub_env = _env_with_elan()
    if not fuzz_p.is_file():
        failures.append("missing scripts/fuzz_tatbestand_v2.py")
    elif not cli_bin.is_file():
        failures.append(
            f"missing release binary {cli_bin.relative_to(ROOT)} required for check 8 "
            "(build with: cargo build --release --manifest-path crates/Cargo.toml -p normvm-cli)"
        )
    elif require_full_lean and lake_bin is None:
        failures.append("missing 'lake' binary required by --require-full-lean for check 8 (3-way Lean differential fuzzer)")
    else:
        fuzz_cmd = [sys.executable, str(fuzz_p), "--specs", "12"]
        if not require_full_lean:
            fuzz_cmd.append("--fast")
        fp = subprocess.run(
            fuzz_cmd,
            cwd=ROOT, env=sub_env, text=True, capture_output=True,
        )
        if fp.returncode != 0 or "FUZZ_TATBESTAND_V2_PASS" not in fp.stdout:
            mode = "full-lean" if require_full_lean else "--fast"
            failures.append(f"fuzz_tatbestand_v2 ({mode}) failed: {fp.stdout}\n{fp.stderr}")
        elif require_full_lean:
            try:
                frep = json.loads(fp.stdout.strip().splitlines()[-1])
                if int(frep.get("lean_rfl_checks", 0)) <= 0:
                    failures.append(f"fuzz_tatbestand_v2 --require-full-lean reported lean_rfl_checks={frep.get('lean_rfl_checks')}")
            except (ValueError, IndexError, TypeError) as exc:
                failures.append(f"fuzz_tatbestand_v2 output could not be parsed for lean_rfl_checks: {exc}")

    # 9. Lean NormVM.TatbestandV2 coverage & showcase full Rust+Lean check (RT-03)
    if showcase.is_file():
        with tempfile.NamedTemporaryFile(suffix=".lean", delete=True) as tf:
            ep = subprocess.run(
                [sys.executable, str(ROOT / "scripts" / "compile_tatbestand.py"), "--emit-pack-lean", str(showcase), tf.name],
                cwd=ROOT, text=True, capture_output=True,
            )
            if ep.returncode != 0:
                failures.append(f"compile_tatbestand --emit-pack-lean failed: {ep.stdout}\n{ep.stderr}")
            else:
                emitted_lean = pathlib.Path(tf.name).read_text(encoding="utf-8")
                for needle in ("import NormVM.TatbestandV2", "evalVerdictEnvelopeV2", "remedy_", ":= rfl"):
                    if needle not in emitted_lean:
                        failures.append(f"agg_v2_showcase emitted Lean missing '{needle}'")
        if require_full_lean and lake_bin is None:
            failures.append("missing 'lake' binary required by --require-full-lean for check 9 (full verify_pack.py)")
        elif cli_bin.is_file() and lake_bin is not None:
            vp_full = subprocess.run(
                [sys.executable, str(ROOT / "scripts" / "verify_pack.py"), str(showcase)],
                cwd=ROOT, env=sub_env, text=True, capture_output=True,
            )
            if vp_full.returncode != 0 or "PACK_VERIFY_PASS" not in vp_full.stdout:
                failures.append(f"agg_v2_showcase full verify_pack failed: {vp_full.stdout}\n{vp_full.stderr}")

    # 10. Semantic gate count drift check across docs, scripts, CLI, and CI workflows
    failures.extend(check_semantic_gate_count_drift(ROOT, SEMANTIC_GATE_COUNT))

    return {"ok": len(failures) == 0, "require_full_lean": require_full_lean, "failures": failures}


def run_queue_only_checks() -> dict[str, Any]:
    failures: list[str] = []
    failures.extend(_check_queue_parity("site/federal"))
    if (ROOT / "site" / "laender" / "index.json").is_file():
        failures.extend(_check_queue_parity("site/laender"))
    return {"ok": len(failures) == 0, "mode": "queue-only", "failures": failures}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument(
        "--queue-only",
        action="store_true",
        help="Run only fast queue parity checks for site/federal and site/laender.",
    )
    ap.add_argument(
        "--require-full-lean",
        action="store_true",
        help="Require Lean 4 ('lake'), run 3-way fuzz_tatbestand_v2.py without --fast, and require full verify_pack.py in check 9.",
    )
    args = ap.parse_args(argv)
    res = run_queue_only_checks() if args.queue_only else run_checks(require_full_lean=args.require_full_lean)
    print(json.dumps({"status": "ARCHITECTURAL_INVARIANTS_PASS" if res["ok"] else "ARCHITECTURAL_INVARIANTS_FAIL", **res}, indent=2))
    return 0 if res["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
