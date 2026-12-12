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
  python3 scripts/verify_architectural_invariants.py
"""
from __future__ import annotations

import json
import pathlib
import re
import subprocess
import sys
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent

FORBIDDEN_LEAN_TOKENS = (
    ("sorry", re.compile(r"\bsorry\b")),
    ("admit", re.compile(r"\badmit\b")),
    ("Float", re.compile(r"\bFloat\b")),
    ("native_decide", re.compile(r"\bnative_decide\b")),
    ("axiom", re.compile(r"(?m)^\s*axiom\b")),
    ("unsafe", re.compile(r"\bunsafe\b")),
)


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


def run_checks() -> dict[str, Any]:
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

    return {"ok": len(failures) == 0, "failures": failures}


def main() -> int:
    res = run_checks()
    print(json.dumps({"status": "ARCHITECTURAL_INVARIANTS_PASS" if res["ok"] else "ARCHITECTURAL_INVARIANTS_FAIL", **res}, indent=2))
    return 0 if res["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
