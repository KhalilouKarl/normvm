#!/usr/bin/env python3
"""Layer-1 3-Way Differential Fuzzer for normvm.tatbestand.v2 (Rust <-> Lean 4 <-> Python).

Exercises:
  - 3-valued Kleene & exact 2^K supervaluation across nested all/any/not/cmp ASTs
  - Signed negative & positive dividends/divisors for div_floor (Euclidean) and div_half_up
  - Remedy envelopes over Holds / Negated / Silent completions
  - Boundary fail-closed checks: div_floor(x, 0), div_half_up(x, 0), and K=9 > MAX_EXACT_PENUMBRA fallback

Usage:
  python3 scripts/fuzz_tatbestand_v2.py --specs 40
  python3 scripts/fuzz_tatbestand_v2.py --specs 12 --fast
"""
from __future__ import annotations

import argparse
import itertools
import json
import os
import pathlib
import random
import subprocess
import sys
import tempfile
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from audit_tatbestand_semantic import eval_spec_python  # noqa: E402

CLI_BIN = ROOT / "crates" / "target" / "release" / "normvm-cli"
LEAN_DIR = ROOT / "lean"

VERDICT_ORDER = ("Holds", "Negated", "Silent")
VERDICT_TO_LEAN = {
    "Holds": "StatutoryVerdict.holds",
    "Negated": "StatutoryVerdict.negated",
    "Silent": "StatutoryVerdict.silent",
}
CMP_OPS = ("lt", "le", "eq", "ne", "ge", "gt")
CMP_TO_LEAN = {
    "lt": "CmpOp.lt",
    "le": "CmpOp.le",
    "eq": "CmpOp.eq",
    "ne": "CmpOp.ne",
    "ge": "CmpOp.ge",
    "gt": "CmpOp.gt",
}


def _rand_nonzero_divisor(rng: random.Random, int_ids: list[str], depth: int) -> Any:
    choice = rng.random()
    if choice < 0.55 or depth >= 2:
        val = rng.choice([-17, -11, -7, -4, -3, -2, -1, 1, 2, 3, 4, 7, 10, 17])
        return {"int": val}
    v = rng.choice(int_ids)
    if rng.random() < 0.5:
        return {"max": [{"var": v}, {"int": rng.choice([1, 2, 3, 5])}]}
    return {"min": [{"var": v}, {"int": rng.choice([-1, -2, -3, -5])}]}


def _gen_int_expr(rng: random.Random, int_ids: list[str], depth: int = 0) -> Any:
    if depth >= 2 or rng.random() < 0.35:
        if rng.random() < 0.65:
            return {"var": rng.choice(int_ids)}
        return {"int": rng.randint(-40, 40)}
    op = rng.choice(["add", "sub", "mul", "div_floor", "div_half_up", "min", "max"])
    if op == "mul":
        # Keep multiplication magnitude small so nested specs remain cleanly within i64 bounds
        lhs = {"var": rng.choice(int_ids)} if rng.random() < 0.6 else {"int": rng.randint(-20, 20)}
        rhs = {"int": rng.randint(-12, 12)}
        return {"mul": [lhs, rhs]}
    if op in ("div_floor", "div_half_up"):
        lhs = _gen_int_expr(rng, int_ids, depth + 1)
        rhs = _rand_nonzero_divisor(rng, int_ids, depth + 1)
        return {op: [lhs, rhs]}
    return {op: [_gen_int_expr(rng, int_ids, depth + 1), _gen_int_expr(rng, int_ids, depth + 1)]}


def _gen_bool_expr(rng: random.Random, bool_ids: list[str], int_ids: list[str], depth: int = 0) -> Any:
    if depth >= 3 or rng.random() < 0.32:
        if rng.random() < 0.65:
            return {"var": rng.choice(bool_ids)}
        cmp_op = rng.choice(CMP_OPS)
        return {cmp_op: [_gen_int_expr(rng, int_ids, 1), _gen_int_expr(rng, int_ids, 1)]}
    kind = rng.choice(["not", "all", "any", "cmp"])
    if kind == "not":
        return {"not": _gen_bool_expr(rng, bool_ids, int_ids, depth + 1)}
    if kind in ("all", "any"):
        n_kids = rng.randint(2, 3)
        return {kind: [_gen_bool_expr(rng, bool_ids, int_ids, depth + 1) for _ in range(n_kids)]}
    cmp_op = rng.choice(CMP_OPS)
    return {cmp_op: [_gen_int_expr(rng, int_ids, 1), _gen_int_expr(rng, int_ids, 1)]}


def _eval_int_py(expr: Any, env: dict[str, Any]) -> int:
    k, v = next(iter(expr.items()))
    if k == "var":
        return int(env[v])
    if k == "int":
        return int(v)
    a = _eval_int_py(v[0], env)
    b = _eval_int_py(v[1], env)
    if k == "add":
        return a + b
    if k == "sub":
        return a - b
    if k == "mul":
        return a * b
    if k == "min":
        return min(a, b)
    if k == "max":
        return max(a, b)
    if k == "div_floor":
        if b == 0:
            raise ZeroDivisionError("div_floor by zero")
        q, r = divmod(a, b)
        if r != 0 and b < 0:
            q += 1
        return q
    if k == "div_half_up":
        if b == 0:
            raise ZeroDivisionError("div_half_up by zero")
        neg = (a < 0) ^ (b < 0)
        na, da = abs(a), abs(b)
        q0, rem = divmod(na, da)
        half_up = (rem >= da // 2) if (da % 2 == 0) else (rem > da // 2)
        mag = q0 + (1 if half_up else 0)
        return -mag if neg else mag
    raise ValueError(f"unknown int op {k}")


def _eval_v2_python(spec: dict[str, Any], inp: dict[str, Any]) -> dict[str, Any]:
    bool_ids = [el["id"] for el in spec["elements"] if el["kind"] == "BOOL"]
    pen_ids = [bid for bid in bool_ids if inp[bid] == "penumbra"]
    seen_verdicts: set[str] = set()
    for bits in itertools.product((False, True), repeat=len(pen_ids)):
        concrete = dict(inp)
        for bid, bval in zip(pen_ids, bits):
            concrete[bid] = bval
        seen_verdicts.add(eval_spec_python(spec, concrete))

    envelope = [v for v in VERDICT_ORDER if v in seen_verdicts]
    has_holds = "Holds" in seen_verdicts
    has_neg = "Negated" in seen_verdicts
    has_silent = "Silent" in seen_verdicts
    remedy_envs = []
    for rem in spec.get("remedies") or []:
        vals: list[int] = []
        wh: int | None = None
        wn: int | None = None
        if has_holds:
            wh = _eval_int_py(rem["when_holds"], inp)
            vals.append(wh)
        if has_neg:
            if rem.get("when_negated") is not None:
                wn = _eval_int_py(rem["when_negated"], inp)
                vals.append(wn)
            else:
                vals.append(0)
        if has_silent:
            vals.append(0)
        remedy_envs.append({
            "lo": min(vals) if vals else 0,
            "hi": max(vals) if vals else 0,
            "wh": wh,
            "wn": wn,
        })

    return {"verdict_envelope": envelope, "remedy_envelopes": remedy_envs}


def _int_to_lean(expr: Any, int_idx: dict[str, int]) -> str:
    k, v = next(iter(expr.items()))
    if k == "var":
        return f"(IntExprV2.var {int_idx[v]})"
    if k == "int":
        return f"(IntExprV2.const ({int(v)} : Int))"
    ctor = {
        "add": "add",
        "sub": "sub",
        "mul": "mul",
        "div_floor": "divFloor",
        "div_half_up": "divHalfUp",
        "min": "min",
        "max": "max",
    }[k]
    return f"(IntExprV2.{ctor} {_int_to_lean(v[0], int_idx)} {_int_to_lean(v[1], int_idx)})"


def _bool_to_lean(expr: Any, bool_idx: dict[str, int], int_idx: dict[str, int]) -> str:
    k, v = next(iter(expr.items()))
    if k == "var":
        return f"(BoolExprV2.var {bool_idx[v]})"
    if k == "not":
        return f"(BoolExprV2.not {_bool_to_lean(v, bool_idx, int_idx)})"
    if k in ("all", "any"):
        items = ", ".join(_bool_to_lean(c, bool_idx, int_idx) for c in v)
        return f"(BoolExprV2.{k} [{items}])"
    if k in CMP_TO_LEAN:
        return f"(BoolExprV2.cmp {CMP_TO_LEAN[k]} {_int_to_lean(v[0], int_idx)} {_int_to_lean(v[1], int_idx)})"
    raise ValueError(f"unknown bool op {k}")


def _run_rust_batch(reqs: list[dict[str, Any]]) -> list[dict[str, Any]]:
    payload = "\n".join(json.dumps(r, ensure_ascii=False) for r in reqs) + "\n"
    proc = subprocess.run(
        [str(CLI_BIN), "--json"],
        input=payload,
        text=True,
        capture_output=True,
        check=False,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"normvm-cli --json failed (rc={proc.returncode}): {proc.stderr[-400:]}")
    lines = [ln for ln in proc.stdout.splitlines() if ln.strip()]
    if len(lines) != len(reqs):
        raise RuntimeError(f"expected {len(reqs)} lines from normvm-cli, got {len(lines)}")
    return [json.loads(ln) for ln in lines]


def _run_boundary_checks() -> None:
    div0_spec = {
        "protocol": "normvm.tatbestand.v2",
        "elements": [
            {"id": "a", "kind": "BOOL"},
            {"id": "x", "kind": "COUNT", "min": -100, "max": 100},
            {"id": "d", "kind": "COUNT", "min": -10, "max": 10},
        ],
        "trigger": {"var": "a"},
        "holds": {"gt": [{"div_floor": [{"var": "x"}, {"var": "d"}]}, {"int": 0}]},
    }
    div0_hu_spec = {
        "protocol": "normvm.tatbestand.v2",
        "elements": [
            {"id": "a", "kind": "BOOL"},
            {"id": "x", "kind": "COUNT", "min": -100, "max": 100},
            {"id": "d", "kind": "COUNT", "min": -10, "max": 10},
        ],
        "trigger": {"var": "a"},
        "holds": {"gt": [{"div_half_up": [{"var": "x"}, {"var": "d"}]}, {"int": 0}]},
    }
    k9_elems = [{"id": f"p{i}", "kind": "BOOL"} for i in range(9)]
    k9_spec = {
        "protocol": "normvm.tatbestand.v2",
        "elements": k9_elems,
        "trigger": {"var": "p0"},
        "holds": {"all": [{"var": f"p{i}"} for i in range(9)]},
    }
    k9_inp = {f"p{i}": "penumbra" for i in range(9)}
    # Check 4 (RT-05): IntRange missing triggers exact_supervaluation=False
    range_spec = {
        "protocol": "normvm.tatbestand.v2",
        "elements": [{"id": "n", "kind": "COUNT", "min": 0, "max": 100}],
        "trigger": None,
        "holds": {"any": [{"lt": [{"var": "n"}, {"int": 50}]}, {"ge": [{"var": "n"}, {"int": 50}]}]},
    }
    # Check 5 (RT-05): atypik_ventil active forces Silent & clears decisive/implicant fields
    atyp_spec = {
        "protocol": "normvm.tatbestand.v2",
        "elements": [{"id": "a", "kind": "BOOL"}, {"id": "p", "kind": "BOOL"}, {"id": "av", "kind": "BOOL"}],
        "trigger": {"var": "a"},
        "holds": {"all": [{"var": "a"}, {"var": "p"}]},
        "tier3_hook": {"atypik_ventil_idx": 2},
    }
    # Check 6 (RT-05): {lo, hi} range outside element min/max rejected
    oob_spec = {
        "protocol": "normvm.tatbestand.v2",
        "elements": [{"id": "n", "kind": "COUNT", "min": 0, "max": 100}],
        "trigger": None,
        "holds": {"ge": [{"var": "n"}, {"int": 10}]},
    }

    # Check 7 (RT-05): IntRange missing must NOT falsely mark decisive penumbra bool as irrelevant
    intrange_irrel_spec = {
        "protocol": "normvm.tatbestand.v2",
        "elements": [{"id": "b", "kind": "BOOL"}, {"id": "n", "kind": "COUNT", "min": 0, "max": 100}],
        "trigger": None,
        "holds": {
            "any": [
                {"all": [{"var": "b"}, {"lt": [{"var": "n"}, {"int": 50}]}]},
                {"ge": [{"var": "n"}, {"int": 50}]},
            ]
        },
    }

    reqs = [
        {"tool": "eval_tatbestand_v2", "arguments": {"spec": div0_spec, "input": {"a": True, "x": 15, "d": 0}}},
        {"tool": "eval_tatbestand_v2", "arguments": {"spec": div0_hu_spec, "input": {"a": True, "x": 15, "d": 0}}},
        {"tool": "eval_tatbestand_v2", "arguments": {"spec": k9_spec, "input": k9_inp}},
        {"tool": "eval_tatbestand_v2", "arguments": {"spec": range_spec, "input": {"n": "missing"}}},
        {"tool": "eval_tatbestand_v2", "arguments": {"spec": atyp_spec, "input": {"a": True, "p": "penumbra", "av": "penumbra"}}},
        {"tool": "eval_tatbestand_v2", "arguments": {"spec": oob_spec, "input": {"n": {"lo": -5, "hi": 10}}}},
        {"tool": "eval_tatbestand_v2", "arguments": {"spec": intrange_irrel_spec, "input": {"b": "penumbra", "n": "missing"}}},
    ]
    resps = _run_rust_batch(reqs)
    assert resps[0].get("ok") is False, f"div_floor(x, 0) must fail closed, got {resps[0]}"
    assert resps[1].get("ok") is False, f"div_half_up(x, 0) must fail closed, got {resps[1]}"
    k9 = resps[2]
    assert k9.get("ok") is True, f"K=9 fallback must succeed cleanly, got {k9}"
    k9r = k9["result"]
    assert k9r["exact_supervaluation"] is False, f"K=9 must set exact_supervaluation=False: {k9r}"
    assert k9r["verdict_envelope"] == k9r["kleene_verdict_envelope"], k9r
    assert len(k9r["decisive_elements"]) == 9, k9r

    r4 = resps[3]
    assert r4.get("ok") is True and r4["result"]["exact_supervaluation"] is False, r4
    r5 = resps[4]
    assert r5.get("ok") is True, r5
    r5r = r5["result"]
    assert r5r["verdict_envelope"] == ["Silent"] and r5r["atypik_routed_to_human"] is True, r5r
    assert r5r["decisive_elements"] == [] and r5r["minimal_holds_implicants"] == [], r5r
    assert resps[5].get("ok") is False, f"Out-of-bounds {{lo, hi}} range must be rejected: {resps[5]}"
    r7 = resps[6]
    assert r7.get("ok") is True, r7
    r7r = r7["result"]
    assert r7r["exact_supervaluation"] is False, r7r
    assert r7r["decisive_elements"] == ["b"] and r7r["irrelevant_elements"] == [], r7r

    # Check 8 (Track C): eval_norm_graph_v2 cross-statute composition (crisp, negated, penumbra, depth > 4 fail-closed)
    s276_spec = {
        "protocol": "normvm.tatbestand.v2",
        "elements": [{"id": "verschulden", "kind": "BOOL"}],
        "trigger": None,
        "holds": {"var": "verschulden"},
    }
    s280_spec = {
        "protocol": "normvm.tatbestand.v2",
        "elements": [{"id": "schuldverhaeltnis", "kind": "BOOL"}, {"id": "pflichtverletzung", "kind": "BOOL"}, {"id": "vertretenmuessen", "kind": "BOOL"}],
        "trigger": {"var": "schuldverhaeltnis"},
        "holds": {"all": [{"var": "schuldverhaeltnis"}, {"var": "pflichtverletzung"}, {"var": "vertretenmuessen"}]},
    }
    deep_bind: dict[str, Any] = {
        "bind_elem_id": "verschulden",
        "relation": "requires",
        "target_spec": s276_spec,
        "target_input": {"verschulden": True},
        "nested_refs": [],
    }
    for _ in range(4):
        deep_bind = {
            "bind_elem_id": "verschulden",
            "relation": "requires",
            "target_spec": s276_spec,
            "target_input": {"verschulden": True},
            "nested_refs": [deep_bind],
        }
    g_reqs = [
        {"tool": "eval_norm_graph_v2", "arguments": {
            "spec": s280_spec,
            "input": {"schuldverhaeltnis": True, "pflichtverletzung": True, "vertretenmuessen": False},
            "bindings": [{"bind_elem_id": "vertretenmuessen", "relation": "requires", "target_spec": s276_spec, "target_input": {"verschulden": True}}],
        }},
        {"tool": "eval_norm_graph_v2", "arguments": {
            "spec": s280_spec,
            "input": {"schuldverhaeltnis": True, "pflichtverletzung": True, "vertretenmuessen": True},
            "bindings": [{"bind_elem_id": "vertretenmuessen", "relation": "requires", "target_spec": s276_spec, "target_input": {"verschulden": False}}],
        }},
        {"tool": "eval_norm_graph_v2", "arguments": {
            "spec": s280_spec,
            "input": {"schuldverhaeltnis": True, "pflichtverletzung": True, "vertretenmuessen": True},
            "bindings": [{"bind_elem_id": "vertretenmuessen", "relation": "requires", "target_spec": s276_spec, "target_input": {"verschulden": "penumbra"}}],
        }},
        {"tool": "eval_norm_graph_v2", "arguments": {
            "spec": s276_spec,
            "input": {"verschulden": True},
            "bindings": [deep_bind],
        }},
        {"tool": "eval_norm_graph_v2", "arguments": {
            "spec": {
                "protocol": "normvm.tatbestand.v2",
                "elements": [
                    {"id": "schuld", "kind": "BOOL", "min": None, "max": None},
                    {"id": "bar_excluded", "kind": "BOOL", "min": None, "max": None},
                ],
                "trigger": {"var": "schuld"},
                "holds": {"all": [{"var": "schuld"}, {"var": "bar_excluded"}]},
            },
            "input": {"schuld": True, "bar_excluded": False},
            "bindings": [{
                "bind_elem_id": "bar_excluded",
                "relation": "excludes",
                "target_spec": {
                    "protocol": "normvm.tatbestand.v2",
                    "elements": [{"id": "atyp", "kind": "BOOL", "min": None, "max": None}],
                    "trigger": None,
                    "holds": {"var": "atyp"},
                    "tier3_hook": {"atypik_ventil_id": "atyp"},
                },
                "target_input": {"atyp": True},
            }],
        }},
        {"tool": "eval_norm_graph_v2", "arguments": {
            "spec": s280_spec,
            "input": {"schuldverhaeltnis": True, "pflichtverletzung": True, "vertretenmuessen": True},
            "bindings": [
                {"bind_elem_id": "vertretenmuessen", "relation": "requires", "target_spec": s276_spec, "target_input": {"verschulden": True}},
                {"bind_elem_id": "vertretenmuessen", "relation": "requires", "target_spec": s276_spec, "target_input": {"verschulden": False}},
            ],
        }},
        {"tool": "eval_norm_graph_v2", "arguments": {
            "spec": {
                "protocol": "normvm.tatbestand.v2",
                "elements": [
                    {"id": "ok", "kind": "BOOL", "min": None, "max": None},
                    {"id": "amt", "kind": "EUR_CENTS", "min": 0, "max": 100_000},
                ],
                "trigger": {"var": "ok"},
                "holds": {"all": [{"var": "ok"}, {"ge": [{"var": "amt"}, {"int": 5000}]}]},
            },
            "input": {"ok": True, "amt": 0},
            "bindings": [{
                "bind_elem_id": "amt",
                "relation": "quantifies",
                "target_spec": {
                    "protocol": "normvm.tatbestand.v2",
                    "elements": [{"id": "c_ok", "kind": "BOOL", "min": None, "max": None}],
                    "trigger": None,
                    "holds": {"var": "c_ok"},
                    "remedies": [{"id": "r_fee", "when_holds": {"int": 5000}}],
                },
                "target_input": {"c_ok": True},
            }],
        }},
        # Check #9: RT-03 guarded-division lazy evaluation + RT-01 invalid ISO_DATE 20270230 rejection
        {"tool": "eval_tatbestand_v2", "arguments": {
            "spec": {
                "protocol": "normvm.tatbestand.v2",
                "elements": [
                    {"id": "t", "kind": "BOOL", "min": None, "max": None},
                    {"id": "d", "kind": "COUNT", "min": 0, "max": 10},
                ],
                "trigger": {"var": "t"},
                "holds": {"all": [{"var": "t"}, {"gt": [{"var": "d"}, {"int": 0}]}]},
                "remedies": [{"id": "r", "when_holds": {"div_floor": [{"int": 100}, {"var": "d"}]}}],
            },
            "input": {"t": False, "d": 0},
        }},
        {"tool": "eval_tatbestand_v2", "arguments": {
            "spec": {
                "protocol": "normvm.tatbestand.v2",
                "elements": [{"id": "dt", "kind": "ISO_DATE", "min": 19000101, "max": 20991231}],
                "trigger": None,
                "holds": {"ge": [{"var": "dt"}, {"int": 20261001}]},
            },
            "input": {"dt": 20270230},
        }},
    ]
    g_resps = _run_rust_batch(g_reqs)
    assert g_resps[0].get("ok") and g_resps[0]["result"]["root"]["verdict_envelope"] == ["Holds"], g_resps[0]
    assert g_resps[1].get("ok") and g_resps[1]["result"]["root"]["verdict_envelope"] == ["Negated"], g_resps[1]
    assert g_resps[2].get("ok") and g_resps[2]["result"]["root"]["verdict_envelope"] == ["Holds", "Negated"], g_resps[2]
    assert g_resps[3].get("ok") is False and "TooDeep" in json.dumps(g_resps[3].get("error", "")), g_resps[3]
    assert g_resps[4].get("ok") and g_resps[4]["result"]["resolved_ref_envelopes"][0]["injected_kleene"] == "penumbra" and g_resps[4]["result"]["root"]["atypik_routed_to_human"] is True, g_resps[4]
    assert g_resps[5].get("ok") is False and "InvalidSpec" in json.dumps(g_resps[5].get("error", "")), g_resps[5]
    assert g_resps[6].get("ok") and g_resps[6]["result"]["root"]["verdict_envelope"] == ["Holds"] and g_resps[6]["result"]["resolved_ref_envelopes"][0]["injected_int_range"] == {"lo": 5000, "hi": 5000}, g_resps[6]
    assert g_resps[7].get("ok") and g_resps[7]["result"]["verdict_envelope"] == ["Silent"] and g_resps[7]["result"]["remedy_envelopes"] == [{"lo": 0, "hi": 0}], g_resps[7]
    assert g_resps[8].get("ok") is False and "ISO_DATE" in json.dumps(g_resps[8].get("error", "")), g_resps[8]


def run_fuzz(*, specs_count: int = 40, seed: int = 20261212, fast: bool = False) -> dict[str, Any]:
    if not CLI_BIN.is_file():
        raise FileNotFoundError(f"missing release normvm-cli at {CLI_BIN}")
    _run_boundary_checks()

    rng = random.Random(seed)
    cases: list[tuple[dict[str, Any], dict[str, Any], dict[str, Any]]] = []
    rust_reqs: list[dict[str, Any]] = []

    for s_idx in range(specs_count):
        n_bool = rng.randint(2, 5)
        n_int = rng.randint(2, 3)
        bool_ids = [f"b{i}" for i in range(n_bool)]
        int_ids = [f"n{i}" for i in range(n_int)]

        elems: list[dict[str, Any]] = [{"id": bid, "kind": "BOOL"} for bid in bool_ids]
        for nid in int_ids:
            elems.append({"id": nid, "kind": "COUNT", "min": -500, "max": 500})

        trigger = {"var": bool_ids[0]} if rng.random() < 0.7 else _gen_bool_expr(rng, bool_ids, int_ids, 1)
        holds = _gen_bool_expr(rng, bool_ids, int_ids, 0)
        remedies: list[dict[str, Any]] = [
            {"id": "rem0", "kind": "EUR_CENTS", "when_holds": _gen_int_expr(rng, int_ids, 0)}
        ]
        if s_idx % 2 == 1:
            remedies[0]["when_negated"] = _gen_int_expr(rng, int_ids, 1)
        if rng.random() < 0.4:
            remedies.append({"id": "rem1", "kind": "EUR_CENTS", "when_holds": _gen_int_expr(rng, int_ids, 0)})

        spec = {
            "protocol": "normvm.tatbestand.v2",
            "elements": elems,
            "trigger": trigger,
            "holds": holds,
            "remedies": remedies,
        }

        for _ in range(4):
            inp: dict[str, Any] = {}
            k_pen = rng.randint(1, min(3, n_bool))
            pen_set = set(rng.sample(bool_ids, k_pen))
            for bid in bool_ids:
                inp[bid] = "penumbra" if bid in pen_set else rng.choice([True, False])
            for nid in int_ids:
                inp[nid] = rng.randint(-50, 50)
            py_out = _eval_v2_python(spec, inp)
            cases.append((spec, inp, py_out))
            rust_reqs.append({"tool": "eval_tatbestand_v2", "arguments": {"spec": spec, "input": inp}})

    rust_resps = _run_rust_batch(rust_reqs)
    for idx, ((spec, inp, py_out), rr) in enumerate(zip(cases, rust_resps)):
        if not rr.get("ok"):
            raise AssertionError(f"Rust failure at vector #{idx}: {rr}")
        rres = rr["result"]
        if rres["verdict_envelope"] != py_out["verdict_envelope"]:
            raise AssertionError(
                f"Rust!=Python verdict_envelope at #{idx}: rust={rres['verdict_envelope']} py={py_out['verdict_envelope']} inp={inp}"
            )
        rust_rems = rres["remedy_envelopes"]
        py_rems = [{"lo": x["lo"], "hi": x["hi"]} for x in py_out["remedy_envelopes"]]
        if rust_rems != py_rems:
            raise AssertionError(f"Rust!=Python remedy_envelopes at #{idx}: rust={rust_rems} py={py_rems}")

    lean_checks = 0
    if not fast:
        lean_lines = [
            "import NormVM.TatbestandV2",
            "open NormVM.DeonticCore",
            "open NormVM.TatbestandV2",
            "",
            "-- Track C 3-way evalComposedNormV2 cross-norm check (BGB s280 x s276 / RT-04)",
            "example : evalComposedNormV2 none (BoolExprV2.var 0) [KleeneVal.coreTrue] (fun _ => 0) false false (some (BoolExprV2.var 0)) (BoolExprV2.all [BoolExprV2.var 0, BoolExprV2.var 1, BoolExprV2.var 2]) 2 [KleeneVal.coreTrue, KleeneVal.coreTrue, KleeneVal.coreFalse] (fun _ => 0) = [StatutoryVerdict.holds] := rfl",
            "example : evalComposedNormV2 none (BoolExprV2.var 0) [KleeneVal.penumbra] (fun _ => 0) false false (some (BoolExprV2.var 0)) (BoolExprV2.all [BoolExprV2.var 0, BoolExprV2.var 1, BoolExprV2.var 2]) 2 [KleeneVal.coreTrue, KleeneVal.coreTrue, KleeneVal.coreFalse] (fun _ => 0) = [StatutoryVerdict.holds, StatutoryVerdict.negated] := rfl",
            "example : evalComposedNormV2 none (BoolExprV2.var 0) [KleeneVal.coreTrue] (fun _ => 0) true true (some (BoolExprV2.var 0)) (BoolExprV2.all [BoolExprV2.var 0, BoolExprV2.var 1, BoolExprV2.var 2]) 2 [KleeneVal.coreTrue, KleeneVal.coreTrue, KleeneVal.coreFalse] (fun _ => 0) = [StatutoryVerdict.holds, StatutoryVerdict.negated] := rfl",
            "",
        ]
        lean_checks += 3
        for idx, (spec, inp, py_out) in enumerate(cases):
            bool_ids = [el["id"] for el in spec["elements"] if el["kind"] == "BOOL"]
            int_ids = [el["id"] for el in spec["elements"] if el["kind"] != "BOOL"]
            b_idx = {bid: i for i, bid in enumerate(bool_ids)}
            n_idx = {nid: i for i, nid in enumerate(int_ids)}

            trig_lean = _bool_to_lean(spec["trigger"], b_idx, n_idx)
            holds_lean = _bool_to_lean(spec["holds"], b_idx, n_idx)
            kv_list = ", ".join(
                "KleeneVal.penumbra" if inp[bid] == "penumbra"
                else ("KleeneVal.coreTrue" if inp[bid] else "KleeneVal.coreFalse")
                for bid in bool_ids
            )
            fint_arms = " ".join(f"| {i} => ({inp[nid]} : Int)" for i, nid in enumerate(int_ids))
            fint_fn = f"(fun k => match k with {fint_arms} | _ => 0)"
            exp_list = ", ".join(VERDICT_TO_LEAN[v] for v in py_out["verdict_envelope"])
            lean_lines.append(
                f"example : evalVerdictEnvelopeV2 (some {trig_lean}) {holds_lean} [{kv_list}] {fint_fn} = [{exp_list}] := rfl"
            )
            lean_checks += 1
            for r_i, (rem, py_r) in enumerate(zip(spec["remedies"], py_out["remedy_envelopes"])):
                if py_r["wh"] is not None:
                    wh_lean = _int_to_lean(rem["when_holds"], n_idx)
                    lean_lines.append(
                        f"example : evalIntV2 {fint_fn} {wh_lean} = ({py_r['wh']} : Int) := rfl"
                    )
                    lean_checks += 1
                if py_r["wn"] is not None:
                    wn_lean = _int_to_lean(rem["when_negated"], n_idx)
                    lean_lines.append(
                        f"example : evalIntV2 {fint_fn} {wn_lean} = ({py_r['wn']} : Int) := rfl"
                    )
                    lean_checks += 1

        with tempfile.NamedTemporaryFile(mode="w", suffix=".lean", prefix="fuzz_tv2_", dir="/tmp", delete=True, encoding="utf-8") as tf:
            tf.write("\n".join(lean_lines) + "\n")
            tf.flush()
            env = dict(os.environ)
            env["PATH"] = f"{pathlib.Path.home() / '.elan' / 'bin'}:{env.get('PATH', '')}"
            lp = subprocess.run(
                ["lake", "-d", str(LEAN_DIR), "env", "lean", tf.name],
                cwd=LEAN_DIR,
                env=env,
                text=True,
                capture_output=True,
                check=False,
            )
            if lp.returncode != 0:
                raise RuntimeError(f"Lean 4 rfl verification failed (rc={lp.returncode}):\n{lp.stdout[-600:]}\n{lp.stderr[-600:]}")

    return {
        "status": "FUZZ_TATBESTAND_V2_PASS",
        "specs": specs_count,
        "vectors": len(cases),
        "lean_rfl_checks": lean_checks,
        "boundary_checks": 9,
        "fast": fast,
    }


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--specs", type=int, default=40)
    ap.add_argument("--seed", type=int, default=20261212)
    ap.add_argument("--fast", action="store_true", help="Skip Lean 4 rfl pass (fast Rust+Python+boundary check)")
    args = ap.parse_args(argv)

    rep = run_fuzz(specs_count=args.specs, seed=args.seed, fast=args.fast)
    print(json.dumps(rep, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
