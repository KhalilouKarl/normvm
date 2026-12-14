#!/usr/bin/env python3
"""Batched NormVM Statute Pack Verifier (normvm.pack.v1).

Verifies an entire pack of 15-35+ norms with:
  --lite : Draft 2020-12 pack.schema.json + pinned XML SHA-256 + 15 semantic gates (0 toolchain needed)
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
from compile_tatbestand import render_cluster_files, render_pack_lean_shards, run_lean_sources  # noqa: E402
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


def _tier3_structure_to_hook(
    t3: Any, elements: list[dict[str, Any]] | None = None
) -> dict[str, Any] | None:
    if not isinstance(t3, dict):
        return None
    mode = t3.get("mode")
    if mode == "atypik_ventil" and t3.get("atypik_ventil_id"):
        return {"atypik_ventil_id": t3["atypik_ventil_id"]}
    if mode == "rosenberg_burden" and isinstance(t3.get("rosenberg"), dict):
        return {"rosenberg": t3["rosenberg"]}
    if mode in ("horty_precedent", "alexy_balancing"):
        if isinstance(t3.get("horty"), dict):
            hk = t3["horty"]
            for f in list(hk.get("pro_factors") or []) + list(hk.get("con_factors") or []):
                bit = int(f.get("bit", -1))
                if bit < 0 or bit >= 30:
                    raise ValueError(f"Horty factor bit {bit} outside valid 0..29 range")
            return {"horty": hk}
        bool_ids = {e["id"] for e in (elements or []) if e.get("kind") == "BOOL"}
        pro_ids = [str(eid) for eid in (t3.get("pro_factors") or []) if not elements or eid in bool_ids]
        con_ids = [str(eid) for eid in (t3.get("con_factors") or []) if not elements or eid in bool_ids]
        if len(pro_ids) >= 30 or len(con_ids) >= 30:
            raise ValueError(f"Horty factors exceed 30-bit cap: pro={len(pro_ids)}, con={len(con_ids)}")
        cases: list[dict[str, Any]] = []
        if pro_ids:
            cases.append({"case_id": 1, "pro_mask": (1 << len(pro_ids)) - 1, "con_mask": 0, "verdict": 0})
        if con_ids:
            cases.append({"case_id": 2, "pro_mask": 0, "con_mask": (1 << len(con_ids)) - 1, "verdict": 1})
        if cases:
            return {
                "horty": {
                    "cases": cases,
                    "pro_factors": [{"element_id": eid, "bit": i} for i, eid in enumerate(pro_ids)],
                    "con_factors": [{"element_id": eid, "bit": i} for i, eid in enumerate(con_ids)],
                }
            }
    return None


def _eval_rosenberg_python(rb_hook: dict[str, Any], vec: dict[str, Any]) -> str:
    if vec.get(rb_hook["rebuttal"]) is True:
        return "Negated"
    if vec.get(rb_hook["presumption"]) is True or vec.get(rb_hook["claim"]) is True:
        return "Holds"
    return "Negated"


def _eval_horty_python(hk: dict[str, Any], vec: dict[str, Any]) -> tuple[int, int, int, int, int]:
    pro_mask = 0
    for pf in hk.get("pro_factors") or []:
        bit = int(pf["bit"])
        if bit < 0 or bit >= 30:
            raise ValueError(f"Horty pro bit {bit} outside 0..29")
        if vec.get(pf["element_id"]) is True:
            pro_mask |= (1 << bit)
    con_mask = 0
    for cf in hk.get("con_factors") or []:
        bit = int(cf["bit"])
        if bit < 0 or bit >= 30:
            raise ValueError(f"Horty con bit {bit} outside 0..29")
        if vec.get(cf["element_id"]) is True:
            con_mask |= (1 << bit)
    safe_cnt = 0
    liable_cnt = 0
    for c in hk.get("cases") or []:
        c_pro = int(c["pro_mask"])
        c_con = int(c["con_mask"])
        verdict = int(c["verdict"])
        if verdict == 0:
            if (c_pro & pro_mask) == c_pro and (con_mask & c_con) == con_mask:
                safe_cnt += 1
        elif verdict == 1:
            if (pro_mask & c_pro) == pro_mask and (c_con & con_mask) == c_con:
                liable_cnt += 1
    if safe_cnt > 0 and liable_cnt == 0:
        cls = 0
    elif safe_cnt == 0 and liable_cnt > 0:
        cls = 1
    elif safe_cnt > 0 and liable_cnt > 0:
        cls = 2
    else:
        cls = 3
    return pro_mask, con_mask, cls, safe_cnt, liable_cnt


def _div_half_up_scalar(a: int, b: int) -> int:
    da, na = abs(b), abs(a)
    q0, r = divmod(na, da)
    half_up = (r >= da // 2) if (da % 2 == 0) else (r > da // 2)
    mag = q0 + 1 if half_up else q0
    return -mag if ((a < 0) != (b < 0)) else mag


def _eval_int_iv_python(expr: dict[str, Any], ivs: dict[str, tuple[int, int]]) -> tuple[int, int]:
    if "var" in expr:
        return ivs[expr["var"]]
    if "int" in expr:
        v = int(expr["int"])
        return (v, v)
    k, a = next(iter(expr.items()))
    x0, x1 = _eval_int_iv_python(a[0], ivs)
    y0, y1 = _eval_int_iv_python(a[1], ivs)
    if k == "add":
        return (x0 + y0, x1 + y1)
    if k == "sub":
        return (x0 - y1, x1 - y0)
    if k == "mul":
        ps = (x0 * y0, x0 * y1, x1 * y0, x1 * y1)
        return (min(ps), max(ps))
    if k == "min":
        return (min(x0, y0), min(x1, y1))
    if k == "max":
        return (max(x0, y0), max(x1, y1))
    if k in ("div_floor", "div_half_up"):
        if y0 <= 0 <= y1:
            raise ZeroDivisionError(f"interval divisor overlaps 0: [{y0}, {y1}]")
        fn = (lambda p, q: p // q) if k == "div_floor" else _div_half_up_scalar
        ys = [y0, y1]
        if y0 <= -1 <= y1:
            ys.append(-1)
        if y0 <= 1 <= y1:
            ys.append(1)
        qs = [fn(px, py) for px in (x0, x1) for py in ys]
        return (min(qs), max(qs))
    raise ValueError(f"unsupported int expr {expr}")


def _eval_kleene_verdict_python(spec_v2: dict[str, Any], sv_in: dict[str, Any]) -> set[str]:
    kbools: dict[str, str] = {}
    ivs: dict[str, tuple[int, int]] = {}
    for el in spec_v2["elements"]:
        eid = el["id"]
        v = sv_in.get(eid)
        if el["kind"] == "BOOL":
            if v is True:
                kbools[eid] = "CoreTrue"
            elif v is False:
                kbools[eid] = "CoreFalse"
            else:
                kbools[eid] = "Penumbra"
        else:
            if v in (None, "missing"):
                ivs[eid] = (int(el["min"]), int(el["max"]))
            elif isinstance(v, dict):
                ivs[eid] = (int(v["lo"]), int(v["hi"]))
            else:
                iv = int(v)
                ivs[eid] = (iv, iv)

    def _knot(kv: str) -> str:
        return "CoreFalse" if kv == "CoreTrue" else ("CoreTrue" if kv == "CoreFalse" else "Penumbra")

    def _kand(k1: str, k2: str) -> str:
        if k1 == "CoreFalse" or k2 == "CoreFalse":
            return "CoreFalse"
        if k1 == "CoreTrue" and k2 == "CoreTrue":
            return "CoreTrue"
        return "Penumbra"

    def _kor(k1: str, k2: str) -> str:
        if k1 == "CoreTrue" or k2 == "CoreTrue":
            return "CoreTrue"
        if k1 == "CoreFalse" and k2 == "CoreFalse":
            return "CoreFalse"
        return "Penumbra"

    def _kcmp(op: str, a: tuple[int, int], b: tuple[int, int]) -> str:
        a0, a1 = a
        b0, b1 = b
        if op == "lt":
            return "CoreTrue" if a1 < b0 else ("CoreFalse" if a0 >= b1 else "Penumbra")
        if op == "le":
            return "CoreTrue" if a1 <= b0 else ("CoreFalse" if a0 > b1 else "Penumbra")
        if op == "gt":
            return "CoreTrue" if a0 > b1 else ("CoreFalse" if a1 <= b0 else "Penumbra")
        if op == "ge":
            return "CoreTrue" if a0 >= b1 else ("CoreFalse" if a1 < b0 else "Penumbra")
        if op == "eq":
            return "CoreTrue" if (a0 == a1 == b0 == b1) else ("CoreFalse" if (a1 < b0 or b1 < a0) else "Penumbra")
        if op == "ne":
            return _knot(_kcmp("eq", a, b))
        raise ValueError(op)

    def _eb(ex: dict[str, Any]) -> str:
        if "var" in ex:
            return kbools[ex["var"]]
        if "bool" in ex:
            return "CoreTrue" if ex["bool"] else "CoreFalse"
        k, a = next(iter(ex.items()))
        if k == "not":
            return _knot(_eb(a))
        if k == "all":
            acc = "CoreTrue"
            for x in a:
                acc = _kand(acc, _eb(x))
            return acc
        if k == "any":
            acc = "CoreFalse"
            for x in a:
                acc = _kor(acc, _eb(x))
            return acc
        return _kcmp(k, _eval_int_iv_python(a[0], ivs), _eval_int_iv_python(a[1], ivs))

    trig = spec_v2.get("trigger")
    k_eng = "CoreTrue" if trig is None else _eb(trig)
    k_hld = _eb(spec_v2["holds"])
    if k_eng == "CoreFalse":
        return {"Silent"}
    base = {"Holds"} if k_hld == "CoreTrue" else ({"Negated"} if k_hld == "CoreFalse" else {"Holds", "Negated"})
    return base if k_eng == "CoreTrue" else (base | {"Silent"})


def _strip_elements(elements: list[dict[str, Any]]) -> list[dict[str, Any]]:
    """Strip prose and unused fields from elements, keeping only id, kind, min, and max."""
    stripped: list[dict[str, Any]] = []
    for e in elements:
        out: dict[str, Any] = {"id": e["id"], "kind": e["kind"]}
        if e.get("min") is not None:
            out["min"] = e["min"]
        if e.get("max") is not None:
            out["max"] = e["max"]
        stripped.append(out)
    return stripped


def _strip_remedies(remedies: list[dict[str, Any]]) -> list[dict[str, Any]]:
    """Strip prose and unused fields from remedies, keeping only when_holds and when_negated."""
    stripped: list[dict[str, Any]] = []
    for r in remedies:
        out: dict[str, Any] = {"when_holds": r["when_holds"]}
        if r.get("when_negated") is not None:
            out["when_negated"] = r["when_negated"]
        stripped.append(out)
    return stripped


def _build_cli_spec(
    item: dict[str, Any],
    *,
    use_v2: bool,
    t3_hook: dict[str, Any] | None = None,
) -> dict[str, Any]:
    """Build a prose-stripped norm spec payload for normvm-cli without mutating item."""
    spec: dict[str, Any] = {
        "protocol": "normvm.tatbestand.v2" if use_v2 else "normvm.tatbestand.v1",
        "elements": _strip_elements(item["elements"]),
        "trigger": item.get("trigger"),
        "holds": item["holds"],
    }
    if use_v2:
        if item.get("remedies"):
            spec["remedies"] = _strip_remedies(item["remedies"])
        if t3_hook is not None:
            spec["tier3_hook"] = t3_hook
    return spec


def _batch_eval_packs(
    cli_bin: pathlib.Path,
    packs_and_vecs: list[tuple[dict[str, Any], dict[str, list[dict[str, Any]]]]],
    *,
    v2_checks_out: list[dict[str, dict[str, Any]]] | None = None,
) -> list[dict[str, list[str]]]:
    """Evaluate all vectors (plus tier2_penumbra & atypik_ventil checks) in a single normvm-cli call."""
    req_lines: list[str] = []
    offsets: list[tuple[int, str, dict[str, Any], dict[str, Any], bool, int]] = []
    sv_batches: list[
        tuple[int, str, dict[str, Any], list[tuple[dict[str, Any], list[str], str | None]]]
    ] = []
    graph_batches: list[tuple[str, int]] = []

    for p_idx, (pack, vecs_by_uid) in enumerate(packs_and_vecs):
        for item in pack["norms"]:
            uid = item["unit_slug"]
            use_v2 = _needs_v2_kernel(pack, item)
            t3_hook = _tier3_structure_to_hook(item.get("tier3_structure"), item["elements"]) if use_v2 else None
            spec_obj = _build_cli_spec(item, use_v2=use_v2, t3_hook=t3_hook)
            tool_name = "eval_tatbestand_v2" if use_v2 else TOOL
            vecs = vecs_by_uid[uid]
            offsets.append((p_idx, uid, pack, item, use_v2, len(vecs)))
            req_lines.append(
                json.dumps(
                    {"tool": tool_name, "arguments": {"spec": spec_obj, "inputs": vecs}},
                    separators=(",", ":"),
                )
            )

    # Append tier2_penumbra & atypik_ventil supervaluation checks in the exact same batched subprocess
    for p_idx, (pack, vecs_by_uid) in enumerate(packs_and_vecs):
        for item in pack["norms"]:
            uid = item["unit_slug"]
            t3_hook = _tier3_structure_to_hook(item.get("tier3_structure"), item["elements"])
            atyp_id = t3_hook.get("atypik_ventil_id") if t3_hook else None
            penumbra_ids = [
                e["id"]
                for e in item["elements"]
                if e.get("kind") == "BOOL" and e.get("epistemic") == "tier2_penumbra" and e["id"] != atyp_id
            ]
            vecs = vecs_by_uid.get(uid) or []
            if (not penumbra_ids and not atyp_id) or not vecs:
                continue
            tier1_ids = [e["id"] for e in item["elements"] if e["id"] not in set(penumbra_ids) and e["id"] != atyp_id]
            spec_v2 = _build_cli_spec(item, use_v2=True, t3_hook=t3_hook)
            norm_sv_inputs: list[dict[str, Any]] = []
            norm_sv_meta: list[tuple[dict[str, Any], list[str], str | None]] = []
            if penumbra_ids:
                holds_v: list[dict[str, Any]] = []
                other_v: list[dict[str, Any]] = []
                for v in vecs:
                    if atyp_id and v.get(atyp_id):
                        continue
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
                    sv_in = {k: ("penumbra" if k in set(penumbra_ids) else (False if k == atyp_id else v[k])) for k in v}
                    norm_sv_inputs.append(sv_in)
                    norm_sv_meta.append((sv_in, penumbra_ids, atyp_id))
            if atyp_id:
                base_a = next((v for v in vecs if not v.get(atyp_id) and eval_spec_python(spec_v2, v) == "Holds"), vecs[0])
                for val_a in (True, "penumbra"):
                    sv_a = dict(base_a)
                    sv_a[atyp_id] = val_a
                    norm_sv_inputs.append(sv_a)
                    norm_sv_meta.append((sv_a, penumbra_ids, atyp_id))
            if norm_sv_inputs:
                sv_batches.append((p_idx, uid, item, norm_sv_meta))
                req_lines.append(
                    json.dumps(
                        {"tool": "eval_tatbestand_v2", "arguments": {"spec": spec_v2, "inputs": norm_sv_inputs}},
                        separators=(",", ":"),
                    )
                )

    # Append same-pack norm_refs bind_elem_id graph verification requests
    for _p_idx, (pack, vecs_by_uid) in enumerate(packs_and_vecs):
        norm_by_id = {n["norm_id"]: n for n in pack["norms"]}
        for item in pack["norms"]:
            uid = item["unit_slug"]
            refs = item.get("norm_refs") or []
            if not refs:
                continue
            r_vecs = vecs_by_uid.get(uid) or []
            if not r_vecs:
                continue
            bindings: list[dict[str, Any]] = []
            seen_binds: set[str] = set()
            for r in refs:
                beid = r.get("bind_elem_id")
                if (
                    not isinstance(beid, str)
                    or not beid
                    or beid in seen_binds
                    or r.get("target_law_slug") != pack.get("law_slug")
                    or r.get("target_norm_id") not in norm_by_id
                ):
                    continue
                tnorm = norm_by_id[r["target_norm_id"]]
                if tnorm["norm_id"] == item["norm_id"]:
                    continue
                tvecs = vecs_by_uid.get(tnorm["unit_slug"]) or []
                if not tvecs:
                    continue
                if r.get("relation") in ("quantifies", "modifies") and not tnorm.get("remedies"):
                    el_target = next((e for e in item["elements"] if e["id"] == beid), None)
                    if el_target and el_target.get("kind") != "BOOL":
                        continue
                seen_binds.add(beid)
                t_hook = _tier3_structure_to_hook(tnorm.get("tier3_structure"), tnorm["elements"])
                bindings.append({
                    "bind_elem_id": beid,
                    "relation": r["relation"],
                    "target_spec": _build_cli_spec(tnorm, use_v2=True, t3_hook=t_hook),
                    "target_input": tvecs[0],
                })
            if bindings:
                r_hook = _tier3_structure_to_hook(item.get("tier3_structure"), item["elements"])
                graph_batches.append((uid, len(bindings)))
                req_lines.append(
                    json.dumps(
                        {
                            "tool": "eval_norm_graph_v2",
                            "arguments": {
                                "spec": _build_cli_spec(item, use_v2=True, t3_hook=r_hook),
                                "input": r_vecs[0],
                                "bindings": bindings,
                            },
                        },
                        separators=(",", ":"),
                    )
                )

    if not req_lines:
        return [{} for _ in packs_and_vecs]
    payload = "\n".join(req_lines) + "\n"
    proc = subprocess.run([str(cli_bin), "--json"], input=payload, text=True, capture_output=True, check=True)
    lines = [ln for ln in proc.stdout.splitlines() if ln.strip()]
    expected_lines = len(offsets) + len(sv_batches) + len(graph_batches)
    if len(lines) != expected_lines:
        raise RuntimeError(f"Rust kernel returned {len(lines)} lines for {expected_lines} batched requests")

    outs: list[dict[str, list[str]]] = [{} for _ in packs_and_vecs]
    v2_map: list[dict[str, dict[str, Any]]] = [{"": {}} for _ in packs_and_vecs]
    for d in v2_map:
        d.clear()
    for (p_idx, uid, pack, item, use_v2, n), raw in zip(offsets, lines[: len(offsets)]):
        parsed = json.loads(raw)
        if not parsed.get("ok"):
            raise RuntimeError(f"{uid}: Rust kernel rejected vector batch: {parsed.get('error', parsed)}")
        results = parsed["result"]["results"]
        if len(results) != n:
            raise RuntimeError(f"{uid}: Rust kernel returned {len(results)} results for {n} vectors")
        verds: list[str] = []
        vecs = packs_and_vecs[p_idx][1][uid]
        rems = item.get("remedies") or []
        rem_checks: dict[str, list[tuple[str, dict[str, Any], int]]] = {r["id"]: [] for r in rems}
        ros_checks: list[tuple[bool, bool, bool, str]] = []
        seen_ros: set[tuple[bool, bool, bool]] = set()
        horty_checks: list[tuple[int, int, int]] = []
        seen_horty: set[tuple[int, int]] = set()
        t3_hook_item = _tier3_structure_to_hook(item.get("tier3_structure"), item["elements"])
        for vec, res in zip(vecs, results):
            if use_v2:
                env_list = res["verdict_envelope"]
                if len(env_list) != 1:
                    raise RuntimeError(f"{uid}: expected singleton concrete verdict_envelope, got {env_list}")
                vd = env_list[0]
                if t3_hook_item is not None:
                    t3_res = res.get("tier3_result") or {}
                    if "rosenberg" in t3_hook_item:
                        rb_h = t3_hook_item["rosenberg"]
                        exp_ros = _eval_rosenberg_python(rb_h, vec)
                        if t3_res.get("rosenberg_verdict") != exp_ros:
                            raise RuntimeError(
                                f"{uid}: rosenberg_verdict Rust={t3_res.get('rosenberg_verdict')} != Python={exp_ros} at {vec}"
                            )
                        rkey = (bool(vec.get(rb_h["claim"])), bool(vec.get(rb_h["presumption"])), bool(vec.get(rb_h["rebuttal"])))
                        if rkey not in seen_ros and len(ros_checks) < 4:
                            seen_ros.add(rkey)
                            ros_checks.append((*rkey, exp_ros))
                    if "horty" in t3_hook_item:
                        pm, cm, exp_cls, exp_safe, exp_liab = _eval_horty_python(t3_hook_item["horty"], vec)
                        got_h = (
                            t3_res.get("horty_classification"),
                            t3_res.get("horty_supporting_safe"),
                            t3_res.get("horty_supporting_liable"),
                        )
                        if got_h != (exp_cls, exp_safe, exp_liab):
                            raise RuntimeError(
                                f"{uid}: horty tier3_result Rust={got_h} != Python={(exp_cls, exp_safe, exp_liab)} at {vec}"
                            )
                        if (pm, cm) not in seen_horty and len(horty_checks) < 4:
                            seen_horty.add((pm, cm))
                            horty_checks.append((pm, cm, exp_cls))
                if rems:
                    renvs = res.get("remedy_envelopes") or []
                    if len(renvs) != len(rems):
                        raise RuntimeError(f"{uid}: remedy_envelopes count mismatch: {len(renvs)} != {len(rems)}")
                    for rem, renv in zip(rems, renvs):
                        rid = rem["id"]
                        if vd == "Holds":
                            exp = eval_int_python(rem["when_holds"], vec)
                            if int(renv["lo"]) != exp or int(renv["hi"]) != exp:
                                raise RuntimeError(f"{uid}: remedy '{rid}' Rust={renv} != Python={exp} at {vec}")
                            if len(rem_checks[rid]) < 8:
                                rem_checks[rid].append(("when_holds", vec, exp))
                        elif vd == "Negated" and rem.get("when_negated") is not None:
                            exp = eval_int_python(rem["when_negated"], vec)
                            if int(renv["lo"]) != exp or int(renv["hi"]) != exp:
                                raise RuntimeError(f"{uid}: remedy '{rid}' when_negated Rust={renv} != Python={exp} at {vec}")
                            if sum(1 for k_r, _, _ in rem_checks[rid] if k_r == "when_negated") < 4:
                                rem_checks[rid].append(("when_negated", vec, exp))
                verds.append(vd)
            else:
                verds.append(res["statutory_verdict"])
        outs[p_idx][uid] = verds
        v2_map[p_idx][uid] = {
            "remedy_checks": rem_checks,
            "penumbra_checks": [],
            "penumbra_remedy_checks": [],
            "rosenberg_checks": ros_checks,
            "horty_checks": horty_checks,
        }

    sv_end = len(offsets) + len(sv_batches)
    for (p_idx, uid, item, norm_sv_meta), raw in zip(sv_batches, lines[len(offsets) : sv_end]):
        parsed = json.loads(raw)
        if not parsed.get("ok"):
            raise RuntimeError(f"{uid}: Rust supervaluation batch rejected: {parsed.get('error', parsed)}")
        results = parsed["result"]["results"]
        if len(results) != len(norm_sv_meta):
            raise RuntimeError(
                f"{uid}: Rust supervaluation returned {len(results)} results for {len(norm_sv_meta)} probes"
            )
        spec_v2 = {"elements": item["elements"], "trigger": item.get("trigger"), "holds": item["holds"]}
        entry = v2_map[p_idx].setdefault(
            uid,
            {"remedy_checks": {}, "penumbra_checks": [], "penumbra_remedy_checks": [], "rosenberg_checks": [], "horty_checks": []},
        )
        for (sv_in, pen_ids, atyp_id), res in zip(norm_sv_meta, results):
            if atyp_id and sv_in.get(atyp_id) is not False:
                if res["verdict_envelope"] != ["Silent"] or not res.get("atypik_routed_to_human"):
                    raise RuntimeError(
                        f"{uid}: active atypik_ventil must return ['Silent'] + atypik_routed_to_human=True, got {res}"
                    )
                continue
            if res.get("exact_supervaluation") and len(pen_ids) <= 8:
                rust_env = res["verdict_envelope"]
                rust_set = set(rust_env)
                py_set = supervaluate_penumbra_python(spec_v2, sv_in, pen_ids)
                if rust_set != py_set:
                    raise RuntimeError(f"{uid}: supervaluation mismatch Rust={rust_set} != Python={py_set} at {sv_in}")
                pi_idx = len(entry["penumbra_checks"])
                rems = item.get("remedies") or []
                if rems:
                    import itertools
                    rust_renvs = res.get("remedy_envelopes") or []
                    if len(rust_renvs) != len(rems):
                        raise RuntimeError(f"{uid}: supervaluation remedy_envelopes count mismatch")
                    vals_by_r: list[list[int]] = [[] for _ in rems]
                    for bits in itertools.product((False, True), repeat=len(pen_ids)):
                        v_c = dict(sv_in)
                        for pid_k, bval in zip(pen_ids, bits):
                            v_c[pid_k] = bval
                        vd_c = eval_spec_python(spec_v2, v_c)
                        for r_i, rem in enumerate(rems):
                            if vd_c == "Holds":
                                vals_by_r[r_i].append(eval_int_python(rem["when_holds"], v_c))
                            elif vd_c == "Negated" and rem.get("when_negated") is not None:
                                vals_by_r[r_i].append(eval_int_python(rem["when_negated"], v_c))
                            else:
                                vals_by_r[r_i].append(0)
                    for r_i, (rem, r_env) in enumerate(zip(rems, rust_renvs)):
                        exp_lo, exp_hi = min(vals_by_r[r_i]), max(vals_by_r[r_i])
                        if int(r_env["lo"]) != exp_lo or int(r_env["hi"]) != exp_hi:
                            raise RuntimeError(
                                f"{uid}: supervaluation remedy '{rem['id']}' Rust={r_env} != Python=({exp_lo}, {exp_hi})"
                            )
                        if pi_idx < 2:
                            entry["penumbra_remedy_checks"].append((pi_idx, rem["id"], sv_in, exp_lo, exp_hi))
                entry["penumbra_checks"].append((sv_in, rust_env))
            elif not res.get("exact_supervaluation"):
                c_env = res.get("verdict_envelope") or []
                exp_k_set = _eval_kleene_verdict_python(spec_v2, sv_in)
                if not isinstance(c_env, list) or not c_env or set(c_env) != exp_k_set:
                    raise RuntimeError(
                        f"{uid}: K>8 conservative Kleene envelope Rust={c_env} != Python={sorted(exp_k_set)} at {sv_in}"
                    )
                rems = item.get("remedies") or []
                if rems:
                    rust_renvs = res.get("remedy_envelopes") or []
                    if len(rust_renvs) != len(rems):
                        raise RuntimeError(f"{uid}: K>8 remedy_envelopes count mismatch")
                    for rv in rust_renvs:
                        lo_r, hi_r = int(rv["lo"]), int(rv["hi"])
                        if lo_r > hi_r or (exp_k_set == {"Silent"} and (lo_r != 0 or hi_r != 0)):
                            raise RuntimeError(f"{uid}: K>8 invalid remedy_envelope {rv} for {exp_k_set}")

    for (uid, n_bindings), raw in zip(graph_batches, lines[sv_end:]):
        parsed = json.loads(raw)
        if not parsed.get("ok"):
            raise RuntimeError(f"{uid}: Rust eval_norm_graph_v2 rejected bind_elem_id graph: {parsed.get('error', parsed)}")
        result_g = parsed.get("result") or {}
        root_res = result_g.get("root") or {}
        r_env = root_res.get("verdict_envelope") or []
        if not r_env or not (set(r_env) <= set(VERDICT_LEAN)):
            raise RuntimeError(f"{uid}: invalid eval_norm_graph_v2 verdict_envelope {r_env}")
        if len(result_g.get("resolved_ref_envelopes") or []) != n_bindings:
            raise RuntimeError(f"{uid}: resolved_ref_envelopes count mismatch in eval_norm_graph_v2")

    if v2_checks_out is not None:
        v2_checks_out.clear()
        v2_checks_out.extend(v2_map)
    return outs


def _batch_eval_pack(
    cli_bin: pathlib.Path,
    pack: dict[str, Any],
    vecs_by_uid: dict[str, list[dict[str, Any]]],
    *,
    v2_checks_out: dict[str, dict[str, Any]] | None = None,
) -> dict[str, list[str]]:
    res_list: list[dict[str, dict[str, Any]]] = []
    out = _batch_eval_packs(cli_bin, [(pack, vecs_by_uid)], v2_checks_out=res_list)[0]
    if v2_checks_out is not None and res_list:
        v2_checks_out.clear()
        v2_checks_out.update(res_list[0])
    return out


def _check_pack_preflight(
    pack: dict[str, Any],
    *,
    label: str,
    xml_bytes: bytes | None = None,
) -> None:
    validator = _get_validator()
    errs = sorted(validator.iter_errors(pack), key=lambda e: [str(p) for p in e.absolute_path])
    if errs:
        msg = "\n  ".join(
            f"[SCHEMA_VIOLATION path={format_path(list(e.absolute_path))}]: {e.message}"
            for e in errs[:10]
        )
        raise AssertionError(f"{label}: pack schema violation:\n  {msg}")

    sem = audit_pack_data(pack, strict=True, xml_bytes=xml_bytes)
    if not sem["ok"]:
        raise AssertionError(f"{label}: semantic audit failed:\n  " + "\n  ".join(sem["errors"]))

    for norm_idx, item in enumerate(pack.get("norms") or []):
        t3 = item.get("tier3_structure")
        if isinstance(t3, dict) and t3.get("mode") == "alexy_balancing":
            el_ids = {e["id"] for e in (item.get("elements") or [])}
            pros = [p for p in (t3.get("pro_factors") or []) if p in el_ids]
            cons = [c for c in (t3.get("con_factors") or []) if c in el_ids]
            t3_path = f"$.norms[{norm_idx}].tier3_structure"
            if not (pros or cons):
                raise AssertionError(
                    f"{label}/{item.get('unit_slug')} Gate 14 [GATE_14_V2_STRUCTURE path={t3_path}]: "
                    "alexy_balancing requires grounded pro_factors or con_factors"
                )
            if not (str(t3.get("balancing_rule_de") or "").strip() and str(t3.get("balancing_rule_en") or "").strip()):
                raise AssertionError(
                    f"{label}/{item.get('unit_slug')} Gate 14 [GATE_14_V2_STRUCTURE path={t3_path}]: "
                    "alexy_balancing requires balancing_rule_de and balancing_rule_en"
                )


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


def _prepare_pack_worker(
    args: tuple[str, dict[str, Any], bool, str],
) -> tuple[dict[str, Any], dict[str, list[dict[str, Any]]] | None, dict[str, list[str]] | None, dict[str, dict[str, Any]] | None]:
    label, pack, lite, cli_bin_str = args
    _check_pack_preflight(pack, label=label, xml_bytes=None)
    if lite:
        return {"label": label, "norms": len(pack["norms"]), "mode": "lite"}, None, None, None
    if not pack["norms"]:
        return {"label": label, "norms": 0, "skip_norms": len(pack.get("skip_norms") or []), "vectors": 0}, {}, {}, {}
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
    v2_pack_checks: dict[str, dict[str, Any]] = {}
    verds_by_uid = _batch_eval_pack(cli_bin, pack, vecs_by_uid, v2_checks_out=v2_pack_checks)
    _check_mirror_cases(label, pack, vecs_by_uid, verds_by_uid)
    total_vecs = sum(len(v) for v in vecs_by_uid.values())
    return {"label": label, "norms": len(pack["norms"]), "vectors": total_vecs}, vecs_by_uid, verds_by_uid, v2_pack_checks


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
            return [sum_obj for sum_obj, _, _, _ in prepared]
        all_vecs = [v for _, v, _, _ in prepared]
        all_verds = [vd for _, _, vd, _ in prepared]
        all_v2_checks = [vc or {} for _, _, _, vc in prepared]
        summaries: list[dict[str, Any]] = []
        for sum_obj, _, _, _ in prepared:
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

        all_v2_checks: list[dict[str, dict[str, Any]]] = [{} for _ in packs_info]
        all_verds = (
            _batch_eval_packs(
                cli_bin,
                [(pack, vecs_by_uid) for (_, pack, _), vecs_by_uid in zip(packs_info, all_vecs)],
                v2_checks_out=all_v2_checks,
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
        v2_checks_merged: dict[tuple[str, str], dict[str, Any]] = {}
        seen_ns_keys: set[tuple[str, str]] = set()
        has_ns_collision = False
        for (_, pack, _), vecs_by_uid, verds_by_uid, v2c_by_uid in zip(packs_info, all_vecs, all_verds, all_v2_checks):
            law = pack["law_slug"]
            for item in pack["norms"]:
                uid = item["unit_slug"]
                k = (law, uid)
                if k in seen_ns_keys:
                    has_ns_collision = True
                seen_ns_keys.add(k)
                lean_items.append((law, item, list(zip(vecs_by_uid[uid], verds_by_uid[uid]))))
                if uid in v2c_by_uid:
                    v2_checks_merged[k] = v2c_by_uid[uid]

        if lean_items:
            total_all_vecs = sum(len(v) for _, _, v in lean_items)
            if has_ns_collision:
                for (label, pack, _), vecs_by_uid, verds_by_uid, v2c_by_uid in zip(packs_info, all_vecs, all_verds, all_v2_checks):
                    law = pack["law_slug"]
                    p_items = [
                        (law, it, list(zip(vecs_by_uid[it["unit_slug"]], verds_by_uid[it["unit_slug"]])))
                        for it in pack["norms"]
                    ]
                    p_v2 = {(law, uid): val for uid, val in v2c_by_uid.items()}
                    n_shards = cpus if sum(len(v) for _, _, v in p_items) >= 256 else 1
                    sources = render_pack_lean_shards(p_items, num_shards=n_shards, v2_checks_by_key=p_v2)
                    run_lean_sources(sources, lean_dir, label=label)
            else:
                n_shards = cpus if total_all_vecs >= 256 else 1
                sources = render_pack_lean_shards(lean_items, num_shards=n_shards, v2_checks_by_key=v2_checks_merged)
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


def _test_batch_ndjson_prose_stripping(cli_bin: pathlib.Path, v2_pack: dict[str, Any]) -> None:
    """Regression check: one concrete request line per norm and zero prose keys in NDJSON payload."""
    import copy

    probe_pack = copy.deepcopy(v2_pack)
    probe_pack["norms"][0]["elements"][0]["fallgruppe_hint"] = "Typischer Fallgruppen-Hinweis"
    vecs_by_uid = {
        n["unit_slug"]: generate_vectors(
            {"elements": n["elements"], "trigger": n.get("trigger"), "holds": n["holds"]}
        )
        for n in probe_pack["norms"]
    }
    captured_payloads: list[str] = []
    orig_run = subprocess.run

    def _spy_run(*args: Any, **kwargs: Any) -> Any:
        payload_str = kwargs.get("input", "")
        captured_payloads.append(payload_str)
        if cli_bin.is_file():
            return orig_run(*args, **kwargs)
        req_objs = [json.loads(ln) for ln in payload_str.splitlines() if ln.strip()]
        resp_lines: list[str] = []
        for req in req_objs:
            n_in = len(req["arguments"]["inputs"])
            if req["tool"] == "eval_tatbestand_v2":
                res_items = [
                    {
                        "protocol": "normvm.tatbestand.v2",
                        "verdict_envelope": ["Silent"],
                        "exact_supervaluation": False,
                        "remedy_envelopes": [{"lo": 0, "hi": 0}] * len(req["arguments"]["spec"].get("remedies") or []),
                        "atypik_routed_to_human": True,
                    }
                    for _ in range(n_in)
                ]
            else:
                res_items = [{"protocol": "normvm.tatbestand.v1", "statutory_verdict": "Silent"} for _ in range(n_in)]
            resp_lines.append(json.dumps({"ok": True, "result": {"protocol": "mock", "results": res_items}}))
        return subprocess.CompletedProcess(args[0], 0, stdout="\n".join(resp_lines) + "\n", stderr="")

    subprocess.run = _spy_run  # type: ignore[assignment]
    try:
        _batch_eval_packs(cli_bin, [(probe_pack, vecs_by_uid)])
    finally:
        subprocess.run = orig_run  # type: ignore[assignment]

    assert len(captured_payloads) == 1, f"expected 1 CLI invocation, got {len(captured_payloads)}"
    payload = captured_payloads[0]
    for forbidden in ("label_de", "label_en", "xml_anchor", "fallgruppe_hint"):
        assert forbidden not in payload, f"forbidden prose key '{forbidden}' leaked into NDJSON payload"
    req_lines = [json.loads(ln) for ln in payload.splitlines() if ln.strip()]
    num_norms = len(probe_pack["norms"])
    # Each norm emits exactly 1 concrete vector request line (+ at most 1 supervaluation probe line)
    concrete_reqs = req_lines[:num_norms]
    assert len(concrete_reqs) == num_norms, f"expected {num_norms} concrete request lines, got {len(concrete_reqs)}"
    assert len(req_lines) <= 2 * num_norms, f"expected <= {2 * num_norms} total NDJSON lines, got {len(req_lines)}"
    for req in req_lines:
        assert "inputs" in req["arguments"] and "input" not in req["arguments"], (
            f"expected batched 'inputs' request, got keys {list(req['arguments'].keys())}"
        )
    # Verify in-memory pack prose fields were not mutated
    assert "label_de" in probe_pack["norms"][0]["elements"][0]
    assert "fallgruppe_hint" in probe_pack["norms"][0]["elements"][0]
    assert "label_de" in probe_pack["norms"][0]["remedies"][0]


def self_test(cli_bin: pathlib.Path, lean_dir: pathlib.Path) -> int:
    import copy

    pack, xml_bytes = _make_self_test_pack()
    lite_res = verify_pack_obj(pack, label="<selftest-lite>", lite=True, cli_bin=cli_bin, lean_dir=lean_dir, use_lean=False, xml_bytes=xml_bytes)

    # Regression: line breaks and Unicode line separators in citation must fail preflight
    # and cannot emit uncommented top-level Lean lines from shards or cluster files.
    for bad_cit in (
        "BGB § 37 Abs. 1\n#check (0 : Nat)",
        "BGB § 37 Abs. 1\n",
        "BGB § 37 Abs. 1\r#eval (0 : Nat)",
        "BGB § 37 Abs. 1\u0085#print Nat",
        "BGB § 37 Abs. 1\u2028#check (0 : Nat)",
        "BGB § 37 Abs. 1\u2029axiom bad : False",
    ):
        inj_pack = copy.deepcopy(pack)
        inj_pack["norms"][0]["citation"] = bad_cit
        try:
            _check_pack_preflight(inj_pack, label="<injected-citation-pack>", xml_bytes=xml_bytes)
        except AssertionError:
            pass
        else:
            raise AssertionError(f"_check_pack_preflight accepted injected citation {bad_cit!r}")

        try:
            shards = render_pack_lean_shards([(inj_pack["law_slug"], inj_pack["norms"][0], None)], num_shards=1)
        except ValueError:
            pass
        else:
            assert not any(
                line.strip() == "#check (0 : Nat)" and not line.lstrip().startswith("--")
                for line in shards[0].splitlines()
            ), f"render_pack_lean_shards emitted uncommented injected Lean line for {bad_cit!r}"
            raise AssertionError(f"render_pack_lean_shards accepted injected citation {bad_cit!r}")

        try:
            cfiles = render_cluster_files(inj_pack, inj_pack["norms"][0], xml_bytes)
        except ValueError:
            pass
        else:
            for fname in ("core.lean", "export.lean"):
                assert not any(
                    line.strip() == "#check (0 : Nat)" and not line.lstrip().startswith("--")
                    for line in cfiles[fname].splitlines()
                ), f"render_cluster_files({fname}) emitted uncommented injected Lean line for {bad_cit!r}"
            raise AssertionError(f"render_cluster_files accepted injected citation {bad_cit!r}")

    v2_pack, _ = _make_self_test_pack()
    v2_pack["schema_version"] = "2.0.0"
    v2_pack["protocol"] = "normvm.pack.v2"
    n0 = v2_pack["norms"][0]
    n0["norm_tier"] = "tier2_penumbra"
    n0["elements"][-1]["epistemic"] = "tier2_penumbra"
    n0["elements"].append({
        "id": "atypik_haertefall",
        "kind": "BOOL",
        "label_de": "Atypischer Ausnahmefall erfordert richterliche Abwägung",
        "label_en": "Atypical hardship triggers human judicial balancing",
        "xml_anchor": n0["elements"][0]["xml_anchor"],
        "epistemic": "tier2_penumbra",
    })
    n0["trigger"] = {"all": [n0["trigger"], {"not": {"var": "atypik_haertefall"}}]}
    for mc in n0.get("mirror_cases") or []:
        mc["input"]["atypik_haertefall"] = False
    for seat in n0.get("seats") or []:
        seat["questions"]["atypik_haertefall"] = {
            "de": "Liegt ein atypischer Sonderfall außerhalb der Regelwertung vor?",
            "en": "Does an atypical exception require human judicial review?",
        }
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
        "atypik_ventil_id": "atypik_haertefall",
    }
    n0["norm_refs"] = [{
        "target_law_slug": "bgb",
        "target_norm_id": "s12",
        "relation": "analogous",
        "xml_anchor": n0["elements"][0]["xml_anchor"],
    }]
    v2_lite_res = verify_pack_obj(v2_pack, label="<selftest-v2-lite>", lite=True, cli_bin=cli_bin, lean_dir=lean_dir, use_lean=False, xml_bytes=xml_bytes)
    _test_batch_ndjson_prose_stripping(cli_bin, v2_pack)

    # Negative schema checks: invalid ASTs, missing non-BOOL min/max, float mirror_cases[].input, empty Wave 1/2 packs
    import copy
    validator = _get_validator()

    def _assert_schema_rejects(mutated: dict[str, Any], reason: str) -> None:
        errs = list(validator.iter_errors(mutated))
        assert errs, f"Expected pack.schema.json to reject {reason}, but it passed"

    # 1. Invalid AST operators in trigger, holds, remedies[].when_holds, remedies[].when_negated
    bad_trig = copy.deepcopy(v2_pack)
    bad_trig["norms"][0]["trigger"] = {"bogus_op": [{"var": "atypik_haertefall"}]}
    _assert_schema_rejects(bad_trig, "invalid trigger AST operator")

    bad_holds = copy.deepcopy(v2_pack)
    bad_holds["norms"][0]["holds"] = {"unknown_cmp": [{"int": 1}, {"int": 2}]}
    _assert_schema_rejects(bad_holds, "invalid holds AST operator")

    bad_rem_holds = copy.deepcopy(v2_pack)
    bad_rem_holds["norms"][0]["remedies"][0]["when_holds"] = {"pow": [{"int": 2}, {"int": 3}]}
    _assert_schema_rejects(bad_rem_holds, "invalid remedies[].when_holds AST operator")

    bad_rem_neg = copy.deepcopy(v2_pack)
    bad_rem_neg["norms"][0]["remedies"][0]["when_negated"] = {"mod": [{"int": 5}, {"int": 2}]}
    _assert_schema_rejects(bad_rem_neg, "invalid remedies[].when_negated AST operator")

    # 2. Missing min/max on non-BOOL element
    bad_bounds = copy.deepcopy(pack)
    non_bool_el = next(e for e in bad_bounds["norms"][0]["elements"] if e["kind"] != "BOOL")
    del non_bool_el["min"]
    _assert_schema_rejects(bad_bounds, "non-BOOL element missing min")

    bad_bounds_max = copy.deepcopy(pack)
    non_bool_el_max = next(e for e in bad_bounds_max["norms"][0]["elements"] if e["kind"] != "BOOL")
    del non_bool_el_max["max"]
    _assert_schema_rejects(bad_bounds_max, "non-BOOL element missing max")

    # 3. Float or nested object in mirror_cases[].input
    bad_mc_float = copy.deepcopy(pack)
    bad_mc_float["norms"][0]["mirror_cases"] = [
        {"id": "mc_float", "expected_verdict": "Holds", "input": {"mitglieder_gesamt": 12.5}}
    ]
    _assert_schema_rejects(bad_mc_float, "float in mirror_cases[].input")

    bad_mc_obj = copy.deepcopy(pack)
    bad_mc_obj["norms"][0]["mirror_cases"] = [
        {"id": "mc_obj", "expected_verdict": "Holds", "input": {"mitglieder_gesamt": {"nested": 1}}}
    ]
    _assert_schema_rejects(bad_mc_obj, "nested object in mirror_cases[].input")

    # 4. Wave-aware cardinality: empty norms rejected for Wave 1/2 or missing skip_norms, allowed for Wave 3/4 with skip_norms
    for bad_wave in (1, 2, None):
        empty_p = copy.deepcopy(pack)
        empty_p["norms"] = []
        if bad_wave is not None:
            empty_p["wave"] = bad_wave
        else:
            empty_p.pop("wave", None)
        empty_p["skip_norms"] = [
            {"norm_id": "s1", "enbez": "§ 1", "reason": "meta_entry_force", "note": "Inkrafttreten provision with no substantive rule."}
        ]
        _assert_schema_rejects(empty_p, f"empty norms with wave={bad_wave}")

    empty_w3_no_skips = copy.deepcopy(pack)
    empty_w3_no_skips["wave"] = 3
    empty_w3_no_skips["norms"] = []
    empty_w3_no_skips.pop("skip_norms", None)
    _assert_schema_rejects(empty_w3_no_skips, "empty norms in wave 3 without skip_norms")

    valid_w4_skips = copy.deepcopy(pack)
    valid_w4_skips["wave"] = 4
    valid_w4_skips["norms"] = []
    valid_w4_skips["skip_norms"] = [
        {"norm_id": "s1", "enbez": "§ 1", "reason": "meta_entry_force", "note": "Inkrafttreten provision with no substantive rule."}
    ]
    assert list(validator.iter_errors(valid_w4_skips)) == [], "Wave 4 skip-only pack with skip_norms must pass schema"

    # RT-03 guard: >= 30 Horty factors must raise ValueError
    try:
        _tier3_structure_to_hook({
            "mode": "alexy_balancing",
            "pro_factors": [f"p{i}" for i in range(30)],
            "con_factors": ["c0"],
        })
        raise AssertionError("expected ValueError for >= 30 Horty factors")
    except ValueError:
        pass

    has_cli = cli_bin.is_file()
    has_lake = shutil.which("lake") is not None
    full_res = None
    v2_full_res = None
    showcase_res = None
    if has_cli:
        full_res = verify_pack_obj(
            pack, label="<selftest-full>", lite=False, cli_bin=cli_bin, lean_dir=lean_dir, use_lean=has_lake, xml_bytes=xml_bytes
        )
        v2_full_res = verify_pack_obj(
            v2_pack, label="<selftest-v2-full>", lite=False, cli_bin=cli_bin, lean_dir=lean_dir, use_lean=has_lake, xml_bytes=xml_bytes
        )
        showcase_p = ROOT / "examples" / "agg_v2_showcase.pack.json"
        if has_lake and showcase_p.is_file():
            showcase_res = verify_pack_obj(
                json.loads(showcase_p.read_text(encoding="utf-8")),
                label="examples/agg_v2_showcase.pack.json",
                lite=False,
                cli_bin=cli_bin,
                lean_dir=lean_dir,
                use_lean=True,
                xml_bytes=None,
            )

        # RT-03a: Rosenberg burden exact Rust parity + Lean v2_rosenberg_equiv proof
        anc0 = pack["norms"][0]["elements"][0]["xml_anchor"]
        rb_pack = copy.deepcopy(pack)
        rb_pack["protocol"] = "normvm.pack.v2"
        rb_pack["norms"] = [copy.deepcopy(pack["norms"][0])]
        rb_n = rb_pack["norms"][0]
        rb_n["norm_tier"] = "tier3_balancing"
        rb_n["non_numeric_reason"] = "Self-test synthetic fixture isolating Rosenberg burden and K>8 Kleene evaluation."
        rb_n["elements"] = [
            {"id": eid, "kind": "BOOL", "label_de": f"Merkmal {eid}", "label_en": f"Flag {eid}", "xml_anchor": anc0, "epistemic": "tier1_fact"}
            for eid in ("rb_trig", "rb_claim", "rb_presump", "rb_rebut")
        ]
        rb_n["trigger"] = {"var": "rb_trig"}
        rb_n["holds"] = {"all": [{"var": "rb_trig"}, {"any": [{"var": "rb_claim"}, {"var": "rb_presump"}]}, {"not": {"var": "rb_rebut"}}]}
        rb_n["tier3_structure"] = {
            "mode": "rosenberg_burden",
            "rosenberg": {"claim": "rb_claim", "presumption": "rb_presump", "rebuttal": "rb_rebut"},
        }
        rb_n["seats"] = [
            {"party_id": "klaeger", "role_de": "Kläger", "role_en": "Claimant", "questions": {eid: {"de": f"Anspruchsvoraussetzung {eid} erfüllt?", "en": f"Is {eid} satisfied?"} for eid in ("rb_trig", "rb_claim", "rb_presump", "rb_rebut")}},
            {"party_id": "beklagte", "role_de": "Beklagter", "role_en": "Respondent", "questions": {eid: {"de": f"Gegenvorbringen zu {eid} erheblich?", "en": f"Defense against {eid} raised?"} for eid in ("rb_trig", "rb_claim", "rb_presump", "rb_rebut")}},
        ]
        rb_n["mirror_cases"] = [
            {"id": "RB-H", "expected_verdict": "Holds", "input": {"rb_trig": True, "rb_claim": True, "rb_presump": False, "rb_rebut": False}},
            {"id": "RB-N", "expected_verdict": "Negated", "input": {"rb_trig": True, "rb_claim": True, "rb_presump": False, "rb_rebut": True}},
            {"id": "RB-S", "expected_verdict": "Silent", "input": {"rb_trig": False, "rb_claim": True, "rb_presump": False, "rb_rebut": False}},
        ]
        verify_pack_obj(rb_pack, label="<selftest-rosenberg>", lite=False, cli_bin=cli_bin, lean_dir=lean_dir, use_lean=has_lake, xml_bytes=xml_bytes)

        # RT-03b: K=9 conservative Kleene parity + remedy bounds (exact_supervaluation=False)
        k9_ids = [f"k9_e{i}" for i in range(9)]
        k9_pack = copy.deepcopy(rb_pack)
        k9_n = k9_pack["norms"][0]
        k9_n["norm_tier"] = "tier2_penumbra"
        k9_n.pop("tier3_structure", None)
        k9_n["elements"] = [
            {"id": eid, "kind": "BOOL", "label_de": f"Wertung {eid}", "label_en": f"Factor {eid}", "xml_anchor": anc0, "epistemic": "tier2_penumbra"}
            for eid in k9_ids
        ]
        k9_n["trigger"] = {"var": "k9_e0"}
        k9_n["holds"] = {"all": [{"var": eid} for eid in k9_ids]}
        k9_n["remedies"] = [{
            "id": "k9_rem",
            "kind": "COUNT",
            "label_de": "Einheiten",
            "label_en": "Units",
            "xml_anchor": anc0,
            "when_holds": {"int": 7},
        }]
        k9_n["seats"] = [
            {"party_id": "klaeger", "role_de": "Kläger", "role_en": "Claimant", "questions": {eid: {"de": f"Klägerangabe {eid}?", "en": f"Claimant {eid}?"} for eid in k9_ids}},
            {"party_id": "beklagte", "role_de": "Beklagter", "role_en": "Respondent", "questions": {eid: {"de": f"Beklagteneinwand {eid}?", "en": f"Defense {eid}?"} for eid in k9_ids}},
        ]
        k9_n["mirror_cases"] = [
            {"id": "K9-H", "expected_verdict": "Holds", "input": {eid: True for eid in k9_ids}},
            {"id": "K9-N", "expected_verdict": "Negated", "input": {**{eid: True for eid in k9_ids}, "k9_e1": False}},
            {"id": "K9-S", "expected_verdict": "Silent", "input": {**{eid: True for eid in k9_ids}, "k9_e0": False}},
        ]
        verify_pack_obj(k9_pack, label="<selftest-k9>", lite=False, cli_bin=cli_bin, lean_dir=lean_dir, use_lean=has_lake, xml_bytes=xml_bytes)

        # RT-02a: Same-pack bind_elem_id eval_norm_graph_v2 execution
        if len(pack["norms"]) >= 2:
            g_pack = copy.deepcopy(pack)
            g_pack["protocol"] = "normvm.pack.v2"
            g_n1 = g_pack["norms"][1]
            g_n1["norm_refs"] = [{
                "target_law_slug": g_pack["law_slug"],
                "target_norm_id": g_pack["norms"][0]["norm_id"],
                "relation": "requires",
                "xml_anchor": g_n1["elements"][0]["xml_anchor"],
                "bind_elem_id": g_n1["elements"][0]["id"],
            }]
            verify_pack_obj(g_pack, label="<selftest-norm-graph>", lite=False, cli_bin=cli_bin, lean_dir=lean_dir, use_lean=False, xml_bytes=xml_bytes)

        # RT-02b: Guarded divisor with JSON "missing" via normvm-cli
        div_req = {
            "tool": "eval_tatbestand_v2",
            "arguments": {
                "spec": {
                    "protocol": "normvm.tatbestand.v2",
                    "elements": [{"id": "t", "kind": "BOOL"}, {"id": "d", "kind": "COUNT", "min": 0, "max": 100}],
                    "trigger": {"var": "t"},
                    "holds": {"all": [{"var": "t"}, {"gt": [{"var": "d"}, {"int": 0}]}]},
                    "remedies": [{"when_holds": {"div_floor": [{"int": 100}, {"var": "d"}]}}],
                },
                "inputs": [{"t": True, "d": "missing"}],
            },
        }
        div_proc = subprocess.run([str(cli_bin), "--json"], input=json.dumps(div_req) + "\n", text=True, capture_output=True, check=True)
        div_resp = json.loads(div_proc.stdout.strip())
        assert div_resp.get("ok") is True and div_resp["result"]["results"][0]["remedy_envelopes"] == [{"lo": 0, "hi": 100}], div_resp
        div_req_pos = copy.deepcopy(div_req)
        div_req_pos["arguments"]["spec"]["elements"][1]["min"] = 1
        div_proc_pos = subprocess.run([str(cli_bin), "--json"], input=json.dumps(div_req_pos) + "\n", text=True, capture_output=True, check=True)
        div_resp_pos = json.loads(div_proc_pos.stdout.strip())
        assert div_resp_pos.get("ok") is True and div_resp_pos["result"]["results"][0]["remedy_envelopes"] == [{"lo": 1, "hi": 100}], div_resp_pos

    print(json.dumps({
        "status": "VERIFY_PACK_SELFTEST_PASS",
        "lite": lite_res,
        "full": full_res,
        "v2_lite": v2_lite_res,
        "v2_full": v2_full_res,
        "showcase_v2": showcase_res,
    }))
    return 0


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("packs", nargs="*", type=pathlib.Path)
    ap.add_argument("--lite", action="store_true", help="Schema + XML pin + 15 semantic gates only (no Rust/Lean)")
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
