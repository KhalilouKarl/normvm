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
import concurrent.futures
import json
import os
import pathlib
import shutil
import subprocess
import sys
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from audit_tatbestand_semantic import _make_self_test_pack, audit_pack_data  # noqa: E402
from compile_tatbestand import render_pack_lean_shards, run_lean_sources  # noqa: E402
from validate_schemas import load_validator, format_path  # noqa: E402
from verify_tatbestand import TOOL, VERDICT_LEAN, generate_vectors  # noqa: E402

PACK_SCHEMA_PATH = ROOT / "NormCore" / "pack.schema.json"
_VALIDATOR: Any = None


def _get_validator() -> Any:
    global _VALIDATOR
    if _VALIDATOR is None:
        _VALIDATOR = load_validator(PACK_SCHEMA_PATH)
    return _VALIDATOR


def _batch_eval_packs(
    cli_bin: pathlib.Path,
    packs_and_vecs: list[tuple[dict[str, Any], dict[str, list[dict[str, Any]]]]],
) -> list[dict[str, list[str]]]:
    """Evaluate all vectors across one or more packs in a single normvm-cli subprocess call."""
    req_lines: list[str] = []
    offsets: list[tuple[int, str, int]] = []
    for p_idx, (pack, vecs_by_uid) in enumerate(packs_and_vecs):
        for item in pack["norms"]:
            uid = item["unit_slug"]
            spec_str = json.dumps(
                {"protocol": "normvm.tatbestand.v1", "elements": item["elements"], "trigger": item.get("trigger"), "holds": item["holds"]},
                separators=(",", ":"),
            )
            prefix = f'{{"tool":"{TOOL}","arguments":{{"spec":{spec_str},"input":'
            vecs = vecs_by_uid[uid]
            offsets.append((p_idx, uid, len(vecs)))
            for v in vecs:
                req_lines.append(f"{prefix}{json.dumps(v, separators=(',', ':'))}}}}}")
    if not req_lines:
        return [{} for _ in packs_and_vecs]
    payload = "\n".join(req_lines) + "\n"
    proc = subprocess.run([str(cli_bin), "--json"], input=payload, text=True, capture_output=True, check=True)
    lines = [ln for ln in proc.stdout.splitlines() if ln.strip()]
    expected_total = sum(n for _, _, n in offsets)
    if len(lines) != expected_total:
        raise RuntimeError(f"Rust kernel returned {len(lines)} lines for {expected_total} vectors")

    outs: list[dict[str, list[str]]] = [{} for _ in packs_and_vecs]
    pos = 0
    for p_idx, uid, n in offsets:
        verds: list[str] = []
        for raw in lines[pos : pos + n]:
            parsed = json.loads(raw)
            if not parsed.get("ok"):
                raise RuntimeError(f"{uid}: Rust kernel rejected vector: {parsed.get('error', parsed)}")
            verds.append(parsed["result"]["statutory_verdict"])
        outs[p_idx][uid] = verds
        pos += n
    return outs


def _batch_eval_pack(cli_bin: pathlib.Path, pack: dict[str, Any], vecs_by_uid: dict[str, list[dict[str, Any]]]) -> dict[str, list[str]]:
    return _batch_eval_packs(cli_bin, [(pack, vecs_by_uid)])[0]


def _check_pack_preflight(
    pack: dict[str, Any],
    *,
    label: str,
    xml_bytes: bytes | None = None,
) -> None:
    validator = _get_validator()
    errs = sorted(validator.iter_errors(pack), key=lambda e: [str(p) for p in e.absolute_path])
    if errs:
        msg = "; ".join(f"{format_path(list(e.absolute_path))}: {e.message}" for e in errs[:10])
        raise AssertionError(f"{label}: pack schema violation: {msg}")

    sem = audit_pack_data(pack, strict=True, xml_bytes=xml_bytes)
    if not sem["ok"]:
        raise AssertionError(f"{label}: semantic audit failed:\n  " + "\n  ".join(sem["errors"]))


def _check_mirror_cases(
    label: str,
    pack: dict[str, Any],
    vecs_by_uid: dict[str, list[dict[str, Any]]],
    verds_by_uid: dict[str, list[str]],
) -> None:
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


def _prepare_pack_worker(args: tuple[str, dict[str, Any], bool, str]) -> tuple[dict[str, Any], dict[str, list[dict[str, Any]]] | None, dict[str, list[str]] | None]:
    label, pack, lite, cli_bin_str = args
    _check_pack_preflight(pack, label=label, xml_bytes=None)
    if lite:
        return {"label": label, "norms": len(pack["norms"]), "mode": "lite"}, None, None
    if not pack["norms"]:
        return {"label": label, "norms": 0, "skip_norms": len(pack.get("skip_norms") or []), "vectors": 0}, {}, {}
    cli_bin = pathlib.Path(cli_bin_str)
    if not cli_bin.is_file():
        raise FileNotFoundError(f"missing Rust kernel {cli_bin}; run: cargo build --release --manifest-path crates/Cargo.toml -p normvm-cli")
    vecs_by_uid: dict[str, list[dict[str, Any]]] = {}
    for item in pack["norms"]:
        uid = item["unit_slug"]
        mc_inputs = [c["input"] for c in (item.get("mirror_cases") or [])]
        spec = {"elements": item["elements"], "trigger": item.get("trigger"), "holds": item["holds"]}
        vecs_by_uid[uid] = generate_vectors(spec, extra=mc_inputs)
    verds_by_uid = _batch_eval_pack(cli_bin, pack, vecs_by_uid)
    _check_mirror_cases(label, pack, vecs_by_uid, verds_by_uid)
    total_vecs = sum(len(v) for v in vecs_by_uid.values())
    return {"label": label, "norms": len(pack["norms"]), "vectors": total_vecs}, vecs_by_uid, verds_by_uid


def verify_packs_batch(
    packs_info: list[tuple[str, dict[str, Any], bytes | None]],
    *,
    lite: bool,
    cli_bin: pathlib.Path,
    lean_dir: pathlib.Path,
    use_lean: bool,
) -> list[dict[str, Any]]:
    cpus = max(1, os.cpu_count() or 2)
    if len(packs_info) > 1 and all(xb is None for _, _, xb in packs_info) and cpus > 1:
        with concurrent.futures.ProcessPoolExecutor(max_workers=min(len(packs_info), cpus)) as ex:
            prepared = list(ex.map(
                _prepare_pack_worker,
                [(label, pack, lite, str(cli_bin)) for label, pack, _ in packs_info],
            ))
        if lite:
            return [sum_obj for sum_obj, _, _ in prepared]
        all_vecs = [v for _, v, _ in prepared]
        all_verds = [vd for _, _, vd in prepared]
        summaries: list[dict[str, Any]] = []
        for sum_obj, _, _ in prepared:
            sum_obj["lean"] = "ok" if use_lean else "skipped"
            summaries.append(sum_obj)
    else:
        for label, pack, xml_bytes in packs_info:
            _check_pack_preflight(pack, label=label, xml_bytes=xml_bytes)

        if lite:
            return [{"label": label, "norms": len(pack["norms"]), "mode": "lite"} for label, pack, _ in packs_info]

        has_any_norms = any(pack.get("norms") for _, pack, _ in packs_info)
        if has_any_norms and not cli_bin.is_file():
            raise FileNotFoundError(f"missing Rust kernel {cli_bin}; run: cargo build --release --manifest-path crates/Cargo.toml -p normvm-cli")

        all_vecs = []
        for _, pack, _ in packs_info:
            vecs_by_uid: dict[str, list[dict[str, Any]]] = {}
            for item in pack["norms"]:
                uid = item["unit_slug"]
                mc_inputs = [c["input"] for c in (item.get("mirror_cases") or [])]
                spec = {"elements": item["elements"], "trigger": item.get("trigger"), "holds": item["holds"]}
                vecs_by_uid[uid] = generate_vectors(spec, extra=mc_inputs)
            all_vecs.append(vecs_by_uid)

        all_verds = (
            _batch_eval_packs(
                cli_bin,
                [(pack, vecs_by_uid) for (_, pack, _), vecs_by_uid in zip(packs_info, all_vecs)],
            )
            if has_any_norms
            else [{} for _ in packs_info]
        )
        summaries = []
        for (label, pack, _), vecs_by_uid, verds_by_uid in zip(packs_info, all_vecs, all_verds):
            _check_mirror_cases(label, pack, vecs_by_uid, verds_by_uid)
            total_vecs = sum(len(v) for v in vecs_by_uid.values())
            summaries.append({
                "label": label,
                "norms": len(pack["norms"]),
                "vectors": total_vecs,
                "lean": "ok" if use_lean else "skipped",
            })

    if use_lean:
        lean_items: list[tuple[str, dict[str, Any], list[tuple[dict[str, Any], str]]]] = []
        seen_ns_keys: set[tuple[str, str]] = set()
        has_ns_collision = False
        for (_, pack, _), vecs_by_uid, verds_by_uid in zip(packs_info, all_vecs, all_verds):
            law = pack["law_slug"]
            for item in pack["norms"]:
                uid = item["unit_slug"]
                k = (law, uid)
                if k in seen_ns_keys:
                    has_ns_collision = True
                seen_ns_keys.add(k)
                lean_items.append((law, item, list(zip(vecs_by_uid[uid], verds_by_uid[uid]))))

        if lean_items:
            total_all_vecs = sum(len(v) for _, _, v in lean_items)
            if has_ns_collision:
                for (label, pack, _), vecs_by_uid, verds_by_uid in zip(packs_info, all_vecs, all_verds):
                    p_items = [
                        (pack["law_slug"], it, list(zip(vecs_by_uid[it["unit_slug"]], verds_by_uid[it["unit_slug"]])))
                        for it in pack["norms"]
                    ]
                    n_shards = cpus if sum(len(v) for _, _, v in p_items) >= 256 else 1
                    sources = render_pack_lean_shards(p_items, num_shards=n_shards)
                    run_lean_sources(sources, lean_dir, label=label)
            else:
                n_shards = cpus if total_all_vecs >= 256 else 1
                sources = render_pack_lean_shards(lean_items, num_shards=n_shards)
                lbl = ",".join(label for label, _, _ in packs_info)
                run_lean_sources(sources, lean_dir, label=lbl)

    return summaries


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
    return verify_packs_batch(
        [(label, pack, xml_bytes)],
        lite=lite,
        cli_bin=cli_bin,
        lean_dir=lean_dir,
        use_lean=use_lean,
    )[0]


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

    packs_info = [(p.as_posix(), json.loads(p.read_text(encoding="utf-8")), None) for p in args.packs]
    summaries = verify_packs_batch(
        packs_info,
        lite=args.lite,
        cli_bin=args.cli_bin,
        lean_dir=args.lean_dir.resolve(),
        use_lean=not args.no_lean,
    )
    print("PACK_VERIFY_PASS " + json.dumps(summaries, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main(sys.argv[1:]))
    except Exception as exc:
        print(f"PACK_VERIFY_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
