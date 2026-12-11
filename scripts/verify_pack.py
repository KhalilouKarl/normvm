#!/usr/bin/env python3
"""Batched NormVM Statute Pack Verifier (normvm.pack.v1).

Verifies an entire pack of 15-35+ norms with:
  --lite : Draft 2020-12 pack.schema.json + pinned XML SHA-256 + 10 semantic gates (0 toolchain needed)
  full   : all of --lite + ONE batched normvm-cli Rust evaluation + ONE batched Lean 4 compilation
           proving universal soundness theorems and Rust<->Lean vector equivalence across every norm.

Usage:
    python3 scripts/verify_pack.py --lite packs/bgb/bgb_p01.pack.json
    python3 scripts/verify_pack.py packs/*/*.pack.json
    python3 scripts/verify_pack.py --self-test
"""
from __future__ import annotations

import argparse
import json
import pathlib
import shutil
import subprocess
import sys
import tempfile
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from audit_tatbestand_semantic import _make_self_test_pack, audit_pack_data  # noqa: E402
from compile_tatbestand import emit_pack_lean  # noqa: E402
from validate_schemas import load_validator, format_path  # noqa: E402
from verify_tatbestand import TOOL, VERDICT_LEAN, generate_vectors  # noqa: E402

PACK_SCHEMA_PATH = ROOT / "NormCore" / "pack.schema.json"


def _batch_eval_pack(cli_bin: pathlib.Path, pack: dict[str, Any], vecs_by_uid: dict[str, list[dict[str, Any]]]) -> dict[str, list[str]]:
    """Evaluate all vectors across all norms of `pack` in a single normvm-cli subprocess call."""
    req_lines: list[str] = []
    offsets: list[tuple[str, int]] = []
    for item in pack["norms"]:
        uid = item["unit_slug"]
        spec = {"protocol": "normvm.tatbestand.v1", "elements": item["elements"], "trigger": item.get("trigger"), "holds": item["holds"]}
        vecs = vecs_by_uid[uid]
        offsets.append((uid, len(vecs)))
        for v in vecs:
            req_lines.append(json.dumps({"tool": TOOL, "arguments": {"spec": spec, "input": v}}))
    payload = "\n".join(req_lines) + "\n"
    proc = subprocess.run([str(cli_bin), "--json"], input=payload, text=True, capture_output=True, check=True)
    lines = [ln for ln in proc.stdout.splitlines() if ln.strip()]
    expected_total = sum(n for _, n in offsets)
    if len(lines) != expected_total:
        raise RuntimeError(f"Rust kernel returned {len(lines)} lines for {expected_total} vectors")

    out: dict[str, list[str]] = {}
    pos = 0
    for uid, n in offsets:
        verds: list[str] = []
        for raw in lines[pos : pos + n]:
            parsed = json.loads(raw)
            if not parsed.get("ok"):
                raise RuntimeError(f"{uid}: Rust kernel rejected vector: {parsed.get('error', parsed)}")
            verds.append(parsed["result"]["statutory_verdict"])
        out[uid] = verds
        pos += n
    return out


def verify_pack_obj(
    pack: dict[str, Any],
    *,
    label: str,
    lite: bool,
    cli_bin: pathlib.Path,
    lean_dir: pathlib.Path,
    use_lean: bool,
    xml_bytes: bytes | None = None,
) -> dict[str, Any]:
    validator = load_validator(PACK_SCHEMA_PATH)
    errs = sorted(validator.iter_errors(pack), key=lambda e: [str(p) for p in e.absolute_path])
    if errs:
        msg = "; ".join(f"{format_path(list(e.absolute_path))}: {e.message}" for e in errs[:10])
        raise AssertionError(f"{label}: pack schema violation: {msg}")

    sem = audit_pack_data(pack, strict=True, xml_bytes=xml_bytes)
    if not sem["ok"]:
        raise AssertionError(f"{label}: semantic audit failed:\n  " + "\n  ".join(sem["errors"]))

    if lite:
        return {"label": label, "norms": len(pack["norms"]), "mode": "lite"}

    if not cli_bin.is_file():
        raise FileNotFoundError(f"missing Rust kernel {cli_bin}; run: cargo build --release --manifest-path crates/Cargo.toml -p normvm-cli")

    vecs_by_uid: dict[str, list[dict[str, Any]]] = {}
    mc_counts: dict[str, int] = {}
    for item in pack["norms"]:
        uid = item["unit_slug"]
        mc_inputs = [c["input"] for c in (item.get("mirror_cases") or [])]
        mc_counts[uid] = len(mc_inputs)
        spec = {"elements": item["elements"], "trigger": item.get("trigger"), "holds": item["holds"]}
        vecs_by_uid[uid] = generate_vectors(spec, extra=mc_inputs)

    verds_by_uid = _batch_eval_pack(cli_bin, pack, vecs_by_uid)

    # Check mirror cases against Rust kernel if declared in pack
    for item in pack["norms"]:
        uid = item["unit_slug"]
        mcs = item.get("mirror_cases") or []
        if not mcs:
            continue
        lookup = {tuple(sorted(v.items())): vd for v, vd in zip(vecs_by_uid[uid], verds_by_uid[uid])}
        seen = set()
        for mc in mcs:
            got = lookup[tuple(sorted(mc["input"].items()))]
            exp = mc["expected_verdict"]
            assert got == exp, f"{label}/{uid}: mirror case '{mc['id']}' Rust kernel returned {got} != expected {exp}"
            seen.add(got)
        if item.get("trigger") is not None:
            assert seen == set(VERDICT_LEAN), f"{label}/{uid}: mirror cases must cover Holds, Negated, Silent"

    total_vecs = sum(len(v) for v in vecs_by_uid.values())
    if use_lean:
        vmap = {uid: list(zip(vecs_by_uid[uid], verds_by_uid[uid])) for uid in vecs_by_uid}
        with tempfile.NamedTemporaryFile("w", suffix=".lean", dir=lean_dir, delete=False, encoding="utf-8") as fh:
            tmp = pathlib.Path(fh.name)
        try:
            emit_pack_lean(pack, tmp, verdicts_by_unit=vmap)
            proc = subprocess.run(["lake", "env", "lean", tmp.name], cwd=lean_dir, capture_output=True, text=True)
            if proc.returncode != 0:
                tail = (proc.stdout + proc.stderr).strip().splitlines()[:30]
                raise AssertionError(f"{label}: batched Lean check failed:\n  " + "\n  ".join(tail))
        finally:
            tmp.unlink(missing_ok=True)

    return {
        "label": label,
        "norms": len(pack["norms"]),
        "vectors": total_vecs,
        "lean": "ok" if use_lean else "skipped",
    }


def self_test(cli_bin: pathlib.Path, lean_dir: pathlib.Path) -> int:
    pack, xml_bytes = _make_self_test_pack()
    lite_res = verify_pack_obj(pack, label="<selftest-lite>", lite=True, cli_bin=cli_bin, lean_dir=lean_dir, use_lean=False, xml_bytes=xml_bytes)
    has_cli = cli_bin.is_file()
    has_lake = shutil.which("lake") is not None
    full_res = None
    if has_cli:
        full_res = verify_pack_obj(
            pack, label="<selftest-full>", lite=False, cli_bin=cli_bin, lean_dir=lean_dir, use_lean=has_lake, xml_bytes=xml_bytes
        )
    print(json.dumps({"status": "VERIFY_PACK_SELFTEST_PASS", "lite": lite_res, "full": full_res}))
    return 0


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("packs", nargs="*", type=pathlib.Path)
    ap.add_argument("--lite", action="store_true", help="Schema + XML pin + 10 semantic gates only (no Rust/Lean)")
    ap.add_argument("--no-lean", action="store_true")
    ap.add_argument("--cli-bin", type=pathlib.Path, default=ROOT / "crates" / "target" / "release" / "normvm-cli")
    ap.add_argument("--lean-dir", type=pathlib.Path, default=ROOT / "lean")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args(argv)

    if args.self_test:
        return self_test(args.cli_bin, args.lean_dir.resolve())
    if not args.packs:
        ap.error("supply pack JSON paths or --self-test")

    summaries = []
    for p in args.packs:
        pack = json.loads(p.read_text(encoding="utf-8"))
        res = verify_pack_obj(
            pack,
            label=p.as_posix(),
            lite=args.lite,
            cli_bin=args.cli_bin,
            lean_dir=args.lean_dir.resolve(),
            use_lean=not args.no_lean,
        )
        summaries.append(res)
    print("PACK_VERIFY_PASS " + json.dumps(summaries, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main(sys.argv[1:]))
    except Exception as exc:
        print(f"PACK_VERIFY_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
