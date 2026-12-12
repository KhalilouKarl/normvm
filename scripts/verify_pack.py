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

from audit_tatbestand_semantic import (  # noqa: E402
    _make_self_test_pack,
    ast_ops,
    audit_pack_data,
    eval_int_python,
    eval_spec_python,
    supervaluate_penumbra_python,
)
from compile_tatbestand import render_pack_lean_shards, run_lean_sources  # noqa: E402
from validate_schemas import load_validator, format_path  # noqa: E402
from verify_tatbestand import TOOL, VERDICT_LEAN, generate_vectors  # noqa: E402

PACK_SCHEMA_PATH = ROOT / "NormCore" / "pack.schema.json"
_VALIDATOR: Any = None
V2_INT_OPS = {"div_floor", "div_half_up", "min", "max"}


def _get_validator() -> Any:
    global _VALIDATOR
    if _VALIDATOR is None:
        _VALIDATOR = load_validator(PACK_SCHEMA_PATH)
    return _VALIDATOR


def _needs_v2_kernel(pack: dict[str, Any], item: dict[str, Any]) -> bool:
    if pack.get("protocol") == "normvm.pack.v2":
        return True
    if item.get("remedies") or item.get("tier3_structure"):
        return True
    ops = ast_ops(item.get("trigger")) | ast_ops(item["holds"])
    return bool(ops & V2_INT_OPS)


def _batch_eval_packs(
    cli_bin: pathlib.Path,
    packs_and_vecs: list[tuple[dict[str, Any], dict[str, list[dict[str, Any]]]]],
) -> list[dict[str, list[str]]]:
    """Evaluate all vectors (plus tier2_penumbra supervaluation checks) in a single normvm-cli call."""
    req_lines: list[str] = []
    offsets: list[tuple[int, str, dict[str, Any], dict[str, Any], bool, int]] = []
    sv_checks: list[tuple[str, dict[str, Any], dict[str, Any], list[str]]] = []

    for p_idx, (pack, vecs_by_uid) in enumerate(packs_and_vecs):
        for item in pack["norms"]:
            uid = item["unit_slug"]
            use_v2 = _needs_v2_kernel(pack, item)
            spec_v2: dict[str, Any] = {
                "protocol": "normvm.tatbestand.v2",
                "elements": item["elements"],
                "trigger": item.get("trigger"),
                "holds": item["holds"],
            }
            if item.get("remedies"):
                spec_v2["remedies"] = item["remedies"]
            spec_obj = spec_v2 if use_v2 else {
                "protocol": "normvm.tatbestand.v1",
                "elements": item["elements"],
                "trigger": item.get("trigger"),
                "holds": item["holds"],
            }
            tool_name = "eval_tatbestand_v2" if use_v2 else TOOL
            spec_str = json.dumps(spec_obj, separators=(",", ":"))
            prefix = f'{{"tool":"{tool_name}","arguments":{{"spec":{spec_str},"input":'
            vecs = vecs_by_uid[uid]
            offsets.append((p_idx, uid, pack, item, use_v2, len(vecs)))
            for v in vecs:
                req_lines.append(f"{prefix}{json.dumps(v, separators=(',', ':'))}}}}}")

    # Append tier2_penumbra supervaluation checks in the exact same batched subprocess
    for _, (pack, vecs_by_uid) in enumerate(packs_and_vecs):
        for item in pack["norms"]:
            uid = item["unit_slug"]
            penumbra_ids = [
                e["id"]
                for e in item["elements"]
                if e.get("kind") == "BOOL" and e.get("epistemic") == "tier2_penumbra"
            ]
            vecs = vecs_by_uid.get(uid) or []
            if not penumbra_ids or not vecs:
                continue
            tier1_ids = [e["id"] for e in item["elements"] if e["id"] not in set(penumbra_ids)]
            spec_v2 = {
                "protocol": "normvm.tatbestand.v2",
                "elements": item["elements"],
                "trigger": item.get("trigger"),
                "holds": item["holds"],
            }
            if item.get("remedies"):
                spec_v2["remedies"] = item["remedies"]
            spec_str = json.dumps(spec_v2, separators=(",", ":"))
            prefix = f'{{"tool":"eval_tatbestand_v2","arguments":{{"spec":{spec_str},"input":'
            holds_v: list[dict[str, Any]] = []
            other_v: list[dict[str, Any]] = []
            for v in vecs:
                (holds_v if eval_spec_python(spec_v2, v) == "Holds" else other_v).append(v)
            seen_t1: set[tuple[Any, ...]] = set()
            selected: list[dict[str, Any]] = []
            for bucket, limit in ((holds_v, 4), (other_v, 8)):
                for v in bucket:
                    t1_key = tuple(v[tid] for tid in tier1_ids)
                    if t1_key in seen_t1:
                        continue
                    seen_t1.add(t1_key)
                    selected.append(v)
                    if len(selected) >= limit:
                        break
            for v in selected[:8]:
                sv_in = {k: ("penumbra" if k in set(penumbra_ids) else v[k]) for k in v}
                sv_checks.append((uid, spec_v2, sv_in, penumbra_ids))
                req_lines.append(f"{prefix}{json.dumps(sv_in, separators=(',', ':'))}}}}}")

    if not req_lines:
        return [{} for _ in packs_and_vecs]
    payload = "\n".join(req_lines) + "\n"
    proc = subprocess.run([str(cli_bin), "--json"], input=payload, text=True, capture_output=True, check=True)
    lines = [ln for ln in proc.stdout.splitlines() if ln.strip()]
    expected_total = sum(n for _, _, _, _, _, n in offsets) + len(sv_checks)
    if len(lines) != expected_total:
        raise RuntimeError(f"Rust kernel returned {len(lines)} lines for {expected_total} vectors")

    outs: list[dict[str, list[str]]] = [{} for _ in packs_and_vecs]
    pos = 0
    for p_idx, uid, pack, item, use_v2, n in offsets:
        verds: list[str] = []
        vecs = packs_and_vecs[p_idx][1][uid]
        rems = item.get("remedies") or []
        for vec, raw in zip(vecs, lines[pos : pos + n]):
            parsed = json.loads(raw)
            if not parsed.get("ok"):
                raise RuntimeError(f"{uid}: Rust kernel rejected vector: {parsed.get('error', parsed)}")
            res = parsed["result"]
            if use_v2:
                env_list = res["verdict_envelope"]
                if len(env_list) != 1:
                    raise RuntimeError(f"{uid}: expected singleton concrete verdict_envelope, got {env_list}")
                vd = env_list[0]
                if rems:
                    renvs = res.get("remedy_envelopes") or []
                    if len(renvs) != len(rems):
                        raise RuntimeError(f"{uid}: remedy_envelopes count mismatch: {len(renvs)} != {len(rems)}")
                    for rem, renv in zip(rems, renvs):
                        if vd == "Holds":
                            exp = eval_int_python(rem["when_holds"], vec)
                            if int(renv["lo"]) != exp or int(renv["hi"]) != exp:
                                raise RuntimeError(f"{uid}: remedy '{rem['id']}' Rust={renv} != Python={exp} at {vec}")
                        elif vd == "Negated" and rem.get("when_negated") is not None:
                            exp = eval_int_python(rem["when_negated"], vec)
                            if int(renv["lo"]) != exp or int(renv["hi"]) != exp:
                                raise RuntimeError(f"{uid}: remedy '{rem['id']}' when_negated Rust={renv} != Python={exp} at {vec}")
                verds.append(vd)
            else:
                verds.append(res["statutory_verdict"])
        outs[p_idx][uid] = verds
        pos += n

    for (uid, spec_v2, sv_in, pen_ids), raw in zip(sv_checks, lines[pos:]):
        parsed = json.loads(raw)
        if not parsed.get("ok"):
            raise RuntimeError(f"{uid}: Rust supervaluation rejected input {sv_in}: {parsed.get('error', parsed)}")
        res = parsed["result"]
        if res.get("exact_supervaluation") and len(pen_ids) <= 8:
            rust_set = set(res["verdict_envelope"])
            py_set = supervaluate_penumbra_python(spec_v2, sv_in, pen_ids)
            if rust_set != py_set:
                raise RuntimeError(f"{uid}: supervaluation mismatch Rust={rust_set} != Python={py_set} at {sv_in}")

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
        spec: dict[str, Any] = {"elements": item["elements"], "trigger": item.get("trigger"), "holds": item["holds"]}
        if item.get("remedies"):
            spec["remedies"] = item["remedies"]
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
                spec: dict[str, Any] = {"elements": item["elements"], "trigger": item.get("trigger"), "holds": item["holds"]}
                if item.get("remedies"):
                    spec["remedies"] = item["remedies"]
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

    v2_pack, _ = _make_self_test_pack()
    v2_pack["schema_version"] = "2.0.0"
    v2_pack["protocol"] = "normvm.pack.v2"
    n0 = v2_pack["norms"][0]
    n0["norm_tier"] = "tier2_penumbra"
    n0["elements"][-1]["epistemic"] = "tier2_penumbra"
    n0["remedies"] = [{
        "id": "quorum_cap",
        "kind": "COUNT",
        "label_de": "Minderheitsquorum-Schwelle",
        "label_en": "Minority quorum threshold",
        "xml_anchor": n0["elements"][0]["xml_anchor"],
        "when_holds": {
            "min": [
                {"max": [{"div_half_up": [{"var": "mitglieder_gesamt"}, {"int": 10}]}, {"int": 1}]},
                {"div_floor": [{"var": "mitglieder_gesamt"}, {"int": 5}]},
            ]
        },
    }]
    n0["tier3_structure"] = {
        "mode": "atypik_ventil",
        "atypik_ventil_id": n0["elements"][-1]["id"],
    }
    n0["norm_refs"] = [{
        "target_law_slug": "bgb",
        "target_norm_id": "s12",
        "relation": "analogous",
        "xml_anchor": n0["elements"][0]["xml_anchor"],
    }]
    v2_lite_res = verify_pack_obj(v2_pack, label="<selftest-v2-lite>", lite=True, cli_bin=cli_bin, lean_dir=lean_dir, use_lean=False, xml_bytes=xml_bytes)

    has_cli = cli_bin.is_file()
    has_lake = shutil.which("lake") is not None
    full_res = None
    v2_full_res = None
    if has_cli:
        full_res = verify_pack_obj(
            pack, label="<selftest-full>", lite=False, cli_bin=cli_bin, lean_dir=lean_dir, use_lean=has_lake, xml_bytes=xml_bytes
        )
        v2_full_res = verify_pack_obj(
            v2_pack, label="<selftest-v2-full>", lite=False, cli_bin=cli_bin, lean_dir=lean_dir, use_lean=has_lake, xml_bytes=xml_bytes
        )
    print(json.dumps({"status": "VERIFY_PACK_SELFTEST_PASS", "lite": lite_res, "full": full_res, "v2_lite": v2_lite_res, "v2_full": v2_full_res}))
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
