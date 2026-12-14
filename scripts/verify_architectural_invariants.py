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

    # 8. Fast 12-spec v2 differential fuzzer (Rust <-> Python + div0 + K=9 fallback)
    fuzz_p = ROOT / "scripts" / "fuzz_tatbestand_v2.py"
    cli_bin = ROOT / "crates" / "target" / "release" / "normvm-cli"
    if not fuzz_p.is_file():
        failures.append("missing scripts/fuzz_tatbestand_v2.py")
    elif cli_bin.is_file():
        fp = subprocess.run(
            [sys.executable, str(fuzz_p), "--specs", "12", "--fast"],
            cwd=ROOT, text=True, capture_output=True,
        )
        if fp.returncode != 0 or "FUZZ_TATBESTAND_V2_PASS" not in fp.stdout:
            failures.append(f"fuzz_tatbestand_v2 --fast failed: {fp.stdout}\n{fp.stderr}")

    # 9. Lean NormVM.TatbestandV2 coverage & showcase full Rust+Lean check (RT-03)
    if showcase.is_file():
        import shutil
        import tempfile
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
        if cli_bin.is_file() and shutil.which("lake") is not None:
            vp_full = subprocess.run(
                [sys.executable, str(ROOT / "scripts" / "verify_pack.py"), str(showcase)],
                cwd=ROOT, text=True, capture_output=True,
            )
            if vp_full.returncode != 0 or "PACK_VERIFY_PASS" not in vp_full.stdout:
                failures.append(f"agg_v2_showcase full verify_pack failed: {vp_full.stdout}\n{vp_full.stderr}")

    # 10. CI workflow parity & hardening invariants (.github/workflows/ci.yml & ci-judge.yml)
    failures.extend(_check_ci_workflow_parity())

    return {"ok": len(failures) == 0, "failures": failures}


def _check_ci_workflow_parity() -> list[str]:
    errs: list[str] = []

    required_scripts = (
        "scripts/verify_rust_wasm.sh",
        "scripts/audit_html_a11y_csp.py",
        "scripts/verify_lean_axioms.py",
        "scripts/audit_actions_sha_pinning.py",
        "scripts/ci_gate1_guard.py",
    )
    for rel in required_scripts:
        if not (ROOT / rel).is_file():
            errs.append(f"ci-parity: missing shared verification script {rel}")

    # Check .github/workflows/ci.yml
    ci_path = ROOT / ".github" / "workflows" / "ci.yml"
    if not ci_path.is_file():
        errs.append("ci.yml: file missing")
    else:
        ci_txt = ci_path.read_text(encoding="utf-8")
        ci_required = (
            ("targets: wasm32-unknown-unknown", "missing wasm32-unknown-unknown target in Rust toolchain setup"),
            ("scripts/verify_rust_wasm.sh --workspace-tests", "must invoke scripts/verify_rust_wasm.sh --workspace-tests"),
            ('elif [ "${{ github.event_name }}" = "push" ]; then', "missing push-event prose-accretion branch"),
            ('scripts/check_prose_accretion.py --base "${{ github.event.before }}" --head "${{ github.sha }}"', "missing push-event check_prose_accretion.py range check"),
            ("scripts/ci_gate1_guard.py --self-test", "must run scripts/ci_gate1_guard.py --self-test"),
            ("scripts/sync_bounty_briefs.py --check", "must run scripts/sync_bounty_briefs.py --check"),
            ("scripts/audit_html_a11y_csp.py", "must invoke scripts/audit_html_a11y_csp.py"),
            ("scripts/verify_explorer_reflow.py", "must invoke scripts/verify_explorer_reflow.py"),
            ("scripts/verify_architectural_invariants.py", "must invoke scripts/verify_architectural_invariants.py"),
            ("scripts/audit_actions_sha_pinning.py", "must invoke scripts/audit_actions_sha_pinning.py"),
            ("scripts/verify_lean_axioms.py", "must invoke scripts/verify_lean_axioms.py"),
            ("github.event.pull_request.head.repo.full_name == github.repository", "must preserve same-repository branch routing"),
        )
        for needle, reason in ci_required:
            if needle not in ci_txt:
                errs.append(f"ci.yml: {reason}")
        if re.search(r"python3\s+-\s+<<", ci_txt):
            errs.append("ci.yml: must not contain inline multi-line python3 heredoc audit blocks")

    # Check .github/workflows/ci-judge.yml
    judge_path = ROOT / ".github" / "workflows" / "ci-judge.yml"
    if not judge_path.is_file():
        errs.append("ci-judge.yml: file missing")
    else:
        judge_txt = judge_path.read_text(encoding="utf-8")
        judge_required = (
            ("(github.event_name == 'push' && github.ref == 'refs/heads/main')", "gate1-path-dco-guard must run on push to refs/heads/main"),
            ("scripts/ci_gate1_guard.py", "gate1-path-dco-guard must invoke scripts/ci_gate1_guard.py"),
            ("needs.gate1-path-dco-guard.result == 'success' && (github.event_name == 'push'", "gate2-to-5-deterministic must require gate1-path-dco-guard success on push events"),
            ("scripts/audit_lean.py --root clusters --check-witnesses", "Gate 3 must invoke scripts/audit_lean.py --root clusters --check-witnesses"),
            ("scripts/verify_rust_wasm.sh", "Gate 4 & 5 must invoke scripts/verify_rust_wasm.sh"),
            ("scripts/verify_architectural_invariants.py", "gate2-to-5-deterministic must invoke scripts/verify_architectural_invariants.py"),
            ("github.event.pull_request.head.repo.full_name == github.repository", "must preserve same-repository branch routing"),
            ("TRUSTED_SAME_REPO", "lite-gate must preserve TRUSTED_SAME_REPO handling"),
        )
        for needle, reason in judge_required:
            if needle not in judge_txt:
                errs.append(f"ci-judge.yml: {reason}")
        if "always() && (github.event_name == 'push'" in judge_txt:
            errs.append("ci-judge.yml: gate2-to-5-deterministic must not bypass gate1-path-dco-guard on push via always()")
        if re.search(r'(?<!")\$CLUSTER_DIRS\b', judge_txt):
            errs.append("ci-judge.yml: found unquoted $CLUSTER_DIRS; must use set -f + mapfile -t CLUSTER_ARGS + quoted \"${CLUSTER_ARGS[@]}\"")
        for token, min_count, label in (
            ("set -f", 2, "set -f in both lite-gate and gate6-blind-oracle"),
            ("mapfile -t CLUSTER_ARGS", 2, "mapfile -t CLUSTER_ARGS in both lite-gate and gate6-blind-oracle"),
            ("^clusters/[a-z0-9][a-z0-9_-]*/[a-z0-9][a-z0-9_-]*$", 2, "strict cluster dir regex in both lite-gate and gate6-blind-oracle"),
            ('"${CLUSTER_ARGS[@]}"', 2, 'quoted "${CLUSTER_ARGS[@]}" in both lite-gate and gate6-blind-oracle'),
        ):
            if judge_txt.count(token) < min_count:
                errs.append(f"ci-judge.yml: missing {label}")
        if re.search(r"python3\s+-\s+<<", judge_txt):
            errs.append("ci-judge.yml: must not contain inline multi-line python3 heredoc audit blocks")

    # Check scripts/verify_public.sh invokes shared scripts
    pub_path = ROOT / "scripts" / "verify_public.sh"
    if not pub_path.is_file():
        errs.append("verify_public.sh: file missing")
    else:
        pub_txt = pub_path.read_text(encoding="utf-8")
        for needle in (
            "scripts/verify_rust_wasm.sh",
            "scripts/verify_lean_axioms.py",
            "scripts/ci_gate1_guard.py --self-test",
            "scripts/audit_html_a11y_csp.py",
            "scripts/audit_actions_sha_pinning.py",
            "scripts/verify_architectural_invariants.py",
        ):
            if needle not in pub_txt:
                errs.append(f"verify_public.sh: must invoke {needle}")
        if re.search(r"python3\s+-\s+<<", pub_txt):
            errs.append("verify_public.sh: must not contain inline multi-line python3 heredoc audit blocks")

    return errs


def main() -> int:
    res = run_checks()
    print(json.dumps({"status": "ARCHITECTURAL_INVARIANTS_PASS" if res["ok"] else "ARCHITECTURAL_INVARIANTS_FAIL", **res}, indent=2))
    return 0 if res["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
