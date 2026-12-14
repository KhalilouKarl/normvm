#!/usr/bin/env python3
"""Blind Differential Review Engine (BPF PAC-Equivalence / Sym-Diff Checker for normvm.pack.v1).

Implements zero-confirmation-bias double-coding review at 100x speed:
  1. `review-prompt <pack_a.json>`: emits ONLY verbatim XML slices + norm list (hides Pack A's
     AST/elements/seats completely) so an independent agent produces a blind Pack B.
  2. `compare <pack_a.json> <pack_b.json>`: aligns elements by `xml_anchor` similarity + kind,
     verifies scope/Absätze & Tier-2 epistemic parity, and hunts for ANY input x* where
     verdict_A(x*) != verdict_B(x*) (via Z3 SMT when available + exact boundary/exhaustive sweep).
     * Exact match across all norms -> AUTO_APPROVED (0 human reading needed).
     * Any divergence -> DISAGREEMENT with exact counterfactual input x*.

Usage:
    python3 scripts/diff_review_pack.py review-prompt packs/bgb/bgb_p01.pack.json
    python3 scripts/diff_review_pack.py compare packs/bgb/bgb_p01.pack.json blind_p01.pack.json
    python3 scripts/diff_review_pack.py --self-test
"""
from __future__ import annotations

import argparse
import copy
import json
import pathlib
import re
import sys
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from audit_tatbestand_semantic import (  # noqa: E402
    _make_self_test_pack,
    compile_spec_evaluator,
    eval_int_python,
    eval_spec_python,
    normalize_for_anchor,
)
from verify_tatbestand import generate_vectors, require_int_bounds  # noqa: E402
from xml_pins import ensure_xml  # noqa: E402

try:
    import z3  # type: ignore
except ImportError:
    z3 = None


def _tok(s: str) -> set[str]:
    return set(re.findall(r"[a-z0-9äöüß]{2,}", normalize_for_anchor(s)))


def _grams3(s: str) -> set[str]:
    ns = re.sub(r"\s+", " ", normalize_for_anchor(s)).strip()
    if len(ns) < 3:
        return {ns} if ns else set()
    return {ns[i : i + 3] for i in range(len(ns) - 2)}


def _jaccard(a: set[str], b: set[str]) -> float:
    if not a and not b:
        return 1.0
    if not a or not b:
        return 0.0
    return len(a & b) / len(a | b)


def _max_weight_bipartite(weights: list[list[float]]) -> dict[int, int] | None:
    """Exact Kuhn-Munkres (Hungarian) maximum-weight 1-to-1 matching for N x N weights."""
    n = len(weights)
    if n == 0:
        return {}
    valid = [w for row in weights for w in row if w > -1e8]
    if not valid:
        return None
    max_w = max(valid)
    cost = [[(max_w - w) if w > -1e8 else 1e9 for w in row] for row in weights]
    u = [0.0] * (n + 1)
    v = [0.0] * (n + 1)
    p = [0] * (n + 1)
    way = [0] * (n + 1)
    for i in range(1, n + 1):
        p[0] = i
        j0 = 0
        minv = [1e18] * (n + 1)
        used = [False] * (n + 1)
        while True:
            used[j0] = True
            i0 = p[j0]
            delta = 1e18
            j1 = 0
            for j in range(1, n + 1):
                if not used[j]:
                    cur = cost[i0 - 1][j - 1] - u[i0] - v[j]
                    if cur < minv[j]:
                        minv[j] = cur
                        way[j] = j0
                    if minv[j] < delta:
                        delta = minv[j]
                        j1 = j
            for j in range(n + 1):
                if used[j]:
                    u[p[j]] += delta
                    v[j] -= delta
                else:
                    minv[j] -= delta
            j0 = j1
            if p[j0] == 0:
                break
        while True:
            j1 = way[j0]
            p[j0] = p[j1]
            j0 = j1
            if j0 == 0:
                break
    ans: dict[int, int] = {}
    for j in range(1, n + 1):
        if p[j] > 0:
            if weights[p[j] - 1][j - 1] <= -1e8:
                return None
            ans[p[j] - 1] = j - 1
    return ans if len(ans) == n else None


def _rewrite_var_ids(expr: Any, id_map: dict[str, str]) -> Any:
    if isinstance(expr, bool) or isinstance(expr, int) or expr is None:
        return expr
    if isinstance(expr, list):
        return [_rewrite_var_ids(x, id_map) for x in expr]
    if isinstance(expr, dict):
        k, v = next(iter(expr.items()))
        if k == "var" and isinstance(v, str):
            return {"var": id_map[v]}
        return {k: _rewrite_var_ids(v, id_map)}
    return expr


def _int_consts(expr: Any, out: set[int]) -> None:
    if isinstance(expr, dict):
        k, v = next(iter(expr.items()))
        if k == "int":
            out.add(int(v))
        else:
            _int_consts(v, out)
    elif isinstance(expr, list):
        for x in expr:
            _int_consts(x, out)


def align_elements(elems_a: list[dict[str, Any]], elems_b: list[dict[str, Any]]) -> tuple[dict[str, str] | None, str]:
    """Align each B element id -> matching A element id using anchor/3-gram similarity, kind/range parity, and bipartite matching."""
    if len(elems_a) != len(elems_b):
        return None, f"element count differs: A={len(elems_a)} vs B={len(elems_b)}"
    n = len(elems_b)
    if n == 0:
        return {}, "ok"
    weights: list[list[float]] = [[-1e9] * n for _ in range(n)]
    tok_a_anc = [_tok(ea.get("xml_anchor", "")) for ea in elems_a]
    tok_a_all = [tok_a_anc[i] | _tok(ea.get("id", "")) | _tok(ea.get("label_de", "")) for i, ea in enumerate(elems_a)]
    gram_a = [_grams3(ea.get("xml_anchor", "")) for ea in elems_a]
    norm_a = [normalize_for_anchor(ea.get("xml_anchor", "")) for ea in elems_a]

    for ib, eb in enumerate(elems_b):
        anc_b_raw = eb.get("xml_anchor", "")
        anc_b = normalize_for_anchor(anc_b_raw)
        tb_anc = _tok(anc_b_raw)
        tb_all = tb_anc | _tok(eb.get("id", "")) | _tok(eb.get("label_de", ""))
        gb = _grams3(anc_b_raw)
        for ia, ea in enumerate(elems_a):
            if (ea["kind"] == "BOOL") != (eb["kind"] == "BOOL"):
                continue
            anc_sim = _jaccard(tok_a_anc[ia], tb_anc)
            gram_sim = _jaccard(gram_a[ia], gb)
            all_sim = _jaccard(tok_a_all[ia], tb_all)
            anc_a = norm_a[ia]
            prefix_bonus = 0.0
            if anc_a and anc_b:
                if anc_a == anc_b:
                    prefix_bonus = 1.0
                elif anc_a.startswith(anc_b) or anc_b.startswith(anc_a):
                    prefix_bonus = 0.75
                elif anc_b in anc_a or anc_a in anc_b:
                    prefix_bonus = 0.45
            id_bonus = 0.25 if ea["id"] == eb["id"] else 0.0
            kind_bonus = 2.0 if ea["kind"] == eb["kind"] else 0.0
            range_bonus = 0.5 if (ea.get("min") == eb.get("min") and ea.get("max") == eb.get("max")) else 0.0
            sc = anc_sim * 0.45 + gram_sim * 0.35 + all_sim * 0.20 + prefix_bonus + kind_bonus + range_bonus + id_bonus
            if sc > 0.0:
                weights[ib][ia] = sc

    b_to_a = _max_weight_bipartite(weights)
    if b_to_a is None or len(b_to_a) != n:
        return None, "elements could not be 1-to-1 aligned (incompatible BOOL/INT kinds or anchors)"
    return {elems_b[ib]["id"]: elems_a[ia]["id"] for ib, ia in b_to_a.items()}, "ok"


def align_remedies(
    rems_a: list[dict[str, Any]],
    rems_b: list[dict[str, Any]],
) -> tuple[dict[str, str] | None, str]:
    """Align B remedy ids -> A remedy ids by kind, anchor/label similarity, and bipartite matching."""
    if len(rems_a) != len(rems_b):
        return None, f"remedies count differs: A={len(rems_a)} vs B={len(rems_b)}"
    n = len(rems_b)
    if n == 0:
        return {}, "ok"
    if sorted(str(r.get("id", "")) for r in rems_a) == sorted(str(r.get("id", "")) for r in rems_b):
        return {str(r["id"]): str(r["id"]) for r in rems_b}, "ok"
    weights: list[list[float]] = [[-1e9] * n for _ in range(n)]
    tok_a_anc = [_tok(str(ra.get("xml_anchor", ""))) for ra in rems_a]
    tok_a_lbl = [_tok(str(ra.get("label_de", ""))) | _tok(str(ra.get("label_en", ""))) for ra in rems_a]
    gram_a = [_grams3(str(ra.get("xml_anchor", ""))) for ra in rems_a]
    norm_a = [normalize_for_anchor(str(ra.get("xml_anchor", ""))) for ra in rems_a]
    for ib, rb in enumerate(rems_b):
        anc_b_raw = str(rb.get("xml_anchor", ""))
        anc_b = normalize_for_anchor(anc_b_raw)
        tb_anc = _tok(anc_b_raw)
        tb_lbl = _tok(str(rb.get("label_de", ""))) | _tok(str(rb.get("label_en", "")))
        gb = _grams3(anc_b_raw)
        neg_b = rb.get("when_negated") is not None
        for ia, ra in enumerate(rems_a):
            if ra.get("kind") != rb.get("kind"):
                continue
            neg_a = ra.get("when_negated") is not None
            anc_sim = _jaccard(tok_a_anc[ia], tb_anc)
            gram_sim = _jaccard(gram_a[ia], gb)
            lbl_sim = _jaccard(tok_a_lbl[ia], tb_lbl)
            anc_a = norm_a[ia]
            prefix_bonus = 0.0
            if anc_a and anc_b:
                if anc_a == anc_b:
                    prefix_bonus = 1.0
                elif anc_a.startswith(anc_b) or anc_b.startswith(anc_a):
                    prefix_bonus = 0.75
                elif anc_b in anc_a or anc_a in anc_b:
                    prefix_bonus = 0.45
            neg_bonus = 0.8 if neg_a == neg_b else 0.0
            id_bonus = 0.5 if ra.get("id") == rb.get("id") else 0.0
            expr_bonus = 0.5 if _canon_int(ra["when_holds"]) == _canon_int(rb["when_holds"]) else 0.0
            weights[ib][ia] = 1.0 + anc_sim * 0.45 + gram_sim * 0.35 + lbl_sim * 0.25 + prefix_bonus + neg_bonus + id_bonus + expr_bonus
    b_to_a = _max_weight_bipartite(weights)
    if b_to_a is None or len(b_to_a) != n:
        return None, f"remedies id mismatch: A={[r.get('id') for r in rems_a]} vs B={[r.get('id') for r in rems_b]}"
    return {str(rems_b[ib]["id"]): str(rems_a[ia]["id"]) for ib, ia in b_to_a.items()}, "ok"


def _build_z3_ctx(elements: list[dict[str, Any]]):
    vars_z3: dict[str, Any] = {}
    s = z3.Solver()
    s.set("timeout", 2000)
    for el in elements:
        eid = el["id"]
        if el["kind"] == "BOOL":
            vars_z3[eid] = z3.Bool(eid)
        else:
            lo, hi = require_int_bounds(el)
            v = z3.Int(eid)
            vars_z3[eid] = v
            s.add(v >= lo, v <= hi)

    div_denoms: list[Any] = []

    def _zdf(x: Any, y: Any) -> Any:
        return z3.If(y != 0, x / y, z3.IntVal(0))

    def _zdhu(x: Any, y: Any) -> Any:
        neg = z3.Xor(x < 0, y < 0)
        na = z3.If(x < 0, -x, x)
        da = z3.If(y < 0, -y, y)
        q0 = na / da
        rem = na % da
        up = z3.If(da % 2 == 0, rem >= da / 2, rem > da / 2)
        mag = q0 + z3.If(up, 1, 0)
        return z3.If(neg, -mag, mag)

    def zint(e: Any) -> Any:
        k, a = next(iter(e.items()))
        if k == "var":
            return vars_z3[a]
        if k == "int":
            return int(a)
        x, y = zint(a[0]), zint(a[1])
        if k == "add":
            return x + y
        if k == "sub":
            return x - y
        if k == "mul":
            return x * y
        if k == "div_floor":
            div_denoms.append(y)
            return _zdf(x, y)
        if k == "div_half_up":
            div_denoms.append(y)
            return _zdhu(x, y)
        if k == "min":
            return z3.If(x <= y, x, y)
        if k == "max":
            return z3.If(x >= y, x, y)
        raise ValueError(f"unknown int operator '{k}'")

    def zbool(e: Any) -> Any:
        if isinstance(e, bool):
            return e
        k, a = next(iter(e.items()))
        if k == "var":
            return vars_z3[a]
        if k == "not":
            return z3.Not(zbool(a))
        if k == "all":
            return z3.And(*[zbool(x) for x in a])
        if k == "any":
            return z3.Or(*[zbool(x) for x in a])
        l, r = zint(a[0]), zint(a[1])
        return {"lt": l < r, "le": l <= r, "eq": l == r, "ne": l != r, "ge": l >= r, "gt": l > r}[k]

    return s, vars_z3, zint, zbool, div_denoms


def _extract_z3_model(elements: list[dict[str, Any]], vars_z3: dict[str, Any], m: Any) -> dict[str, Any]:
    out: dict[str, Any] = {}
    for el in elements:
        val = m.eval(vars_z3[el["id"]], model_completion=True)
        out[el["id"]] = bool(z3.is_true(val)) if el["kind"] == "BOOL" else int(val.as_long())
    return out


def _find_z3_counterexample(spec_a: dict[str, Any], spec_b: dict[str, Any]) -> tuple[dict[str, Any] | None, str]:
    if z3 is None:
        return None, "no_z3"
    s, vars_z3, _, zbool, div_denoms = _build_z3_ctx(spec_a["elements"])

    ta = zbool(spec_a["trigger"]) if spec_a.get("trigger") is not None else z3.BoolVal(True)
    tb = zbool(spec_b["trigger"]) if spec_b.get("trigger") is not None else z3.BoolVal(True)
    ha = zbool(spec_a["holds"])
    hb = zbool(spec_b["holds"])
    s.add(z3.Or(ta != tb, z3.And(ta, ha != hb)))
    for d in div_denoms:
        s.add(d != 0)
    chk = s.check()
    if chk == z3.unsat:
        return None, "unsat"
    if chk != z3.sat:
        return None, "unknown"
    return _extract_z3_model(spec_a["elements"], vars_z3, s.model()), "sat"


def _find_remedy_z3_counterexample(
    spec_a: dict[str, Any],
    spec_b: dict[str, Any],
    expr_a: Any,
    expr_b: Any,
    *,
    require_holds: bool = True,
) -> tuple[dict[str, Any] | None, str]:
    if z3 is None:
        return None, "no_z3"
    s, vars_z3, zint, zbool, div_denoms = _build_z3_ctx(spec_a["elements"])
    for sp in (spec_a, spec_b):
        tr = zbool(sp["trigger"]) if sp.get("trigger") is not None else True
        hd = zbool(sp["holds"])
        s.add(z3.And(tr, hd) if require_holds else z3.And(tr, z3.Not(hd)))
    s.add(zint(expr_a) != zint(expr_b))
    for d in div_denoms:
        s.add(d != 0)
    chk = s.check()
    if chk == z3.unsat:
        return None, "unsat"
    if chk != z3.sat:
        return None, "unknown"
    return _extract_z3_model(spec_a["elements"], vars_z3, s.model()), "sat"


def _canon_int(e: Any) -> tuple:
    k, a = next(iter(e.items()))
    if k == "var":
        return ("v", a)
    if k == "int":
        return ("i", int(a))
    ca, cb = _canon_int(a[0]), _canon_int(a[1])
    if k in ("add", "mul", "min", "max"):
        return (k, ca, cb) if ca <= cb else (k, cb, ca)
    return (k, ca, cb)


def _canon_remedies(rems: list[dict[str, Any]] | None) -> tuple | None:
    if not rems:
        return None
    return tuple(sorted(
        (
            str(r["id"]),
            str(r["kind"]),
            _canon_int(r["when_holds"]),
            _canon_int(r["when_negated"]) if r.get("when_negated") is not None else None,
        )
        for r in rems
    ))


def _canon_tier3_structure(t3: dict[str, Any] | None, id_map: dict[str, str] | None = None) -> tuple | None:
    if not t3:
        return None
    def _mp(eid: Any) -> str | None:
        if eid is None:
            return None
        s = str(eid)
        return id_map.get(s, s) if id_map else s
    mode = str(t3.get("mode", ""))
    pros = tuple(sorted(_mp(x) or "" for x in (t3.get("pro_factors") or [])))
    cons = tuple(sorted(_mp(x) or "" for x in (t3.get("con_factors") or [])))
    atyp = _mp(t3.get("atypik_ventil_id"))
    rb = t3.get("rosenberg")
    rb_t = (
        (_mp(rb.get("claim")), _mp(rb.get("presumption")), _mp(rb.get("rebuttal")))
        if isinstance(rb, dict)
        else None
    )
    return (mode, pros, cons, atyp, rb_t)


def _canon_norm_refs(refs: list[dict[str, Any]] | None, id_map: dict[str, str] | None = None) -> tuple | None:
    if not refs:
        return None
    return tuple(sorted(
        (
            str(r.get("target_law_slug", "")),
            str(r.get("target_norm_id", "")),
            str(r.get("relation", "")),
            str((id_map.get(r.get("bind_elem_id"), r.get("bind_elem_id")) if id_map else r.get("bind_elem_id")) or ""),
        )
        for r in refs
    ))


def _canon_bool(e: Any) -> tuple:
    if isinstance(e, bool):
        return ("b", bool(e))
    k, a = next(iter(e.items()))
    if k == "var":
        return ("v", a)
    if k == "not":
        cs = _canon_bool(a)
        op = cs[0]
        if op == "b":
            return ("b", not cs[1])
        if op == "not":
            return cs[1]
        if op == "lt":
            return ("le", cs[2], cs[1])
        if op == "le":
            return ("lt", cs[2], cs[1])
        if op == "eq":
            return ("ne", cs[1], cs[2])
        if op == "ne":
            return ("eq", cs[1], cs[2])
        return ("not", cs)
    if k in ("all", "any"):
        flat: list[tuple] = []
        for sub in a:
            cs = _canon_bool(sub)
            if cs[0] == k:
                flat.extend(cs[1:])
            else:
                flat.append(cs)
        uniq = tuple(sorted(set(flat)))
        return uniq[0] if len(uniq) == 1 else (k, *uniq)
    ca, cb = _canon_int(a[0]), _canon_int(a[1])
    if k == "lt":
        return ("lt", ca, cb)
    if k == "gt":
        return ("lt", cb, ca)
    if k == "le":
        return ("le", ca, cb)
    if k == "ge":
        return ("le", cb, ca)
    if k in ("eq", "ne"):
        return (k, ca, cb) if ca <= cb else (k, cb, ca)
    return (k, ca, cb)


def compare_norm_specs(norm_a: dict[str, Any], norm_b: dict[str, Any]) -> dict[str, Any]:
    reasons: list[str] = []
    warnings: list[str] = []
    cov_a = sorted(norm_a["scope"].get("covered_absaetze") or [])
    cov_b = sorted(norm_b["scope"].get("covered_absaetze") or [])
    if cov_a != cov_b:
        reasons.append(f"covered_absaetze mismatch: A={cov_a} vs B={cov_b}")
    pol_a = norm_a["scope"].get("verdict_polarity")
    pol_b = norm_b["scope"].get("verdict_polarity")
    if pol_a != pol_b:
        reasons.append(f"verdict_polarity mismatch: A={pol_a} vs B={pol_b}")

    id_map, align_msg = align_elements(norm_a["elements"], norm_b["elements"])
    if id_map is None:
        reasons.append(align_msg)
        return {
            "norm_id": norm_a["norm_id"],
            "unit_slug": norm_a["unit_slug"],
            "status": "DISAGREEMENT",
            "reasons": reasons,
            "warnings": warnings,
        }

    # Check epistemic, kind, and exact integer [min, max] parity on aligned pairs
    el_a_map = {e["id"]: e for e in norm_a["elements"]}
    el_b_map = {e["id"]: e for e in norm_b["elements"]}
    bounds_match = True
    bounds_ce: dict[str, Any] | None = None
    for bid, aid in id_map.items():
        ea, eb = el_a_map[aid], el_b_map[bid]
        if ea["kind"] != eb["kind"]:
            reasons.append(f"kind mismatch on '{aid}' vs '{bid}': {ea['kind']} != {eb['kind']}")
        if ea.get("epistemic") != eb.get("epistemic"):
            warnings.append(f"epistemic tag diff on '{aid}' vs '{bid}': {ea.get('epistemic')} != {eb.get('epistemic')}")
        if ea["kind"] != "BOOL" and (ea.get("min"), ea.get("max")) != (eb.get("min"), eb.get("max")):
            bounds_match = False
            reasons.append(
                f"integer domain bounds mismatch on '{aid}' vs '{bid}': "
                f"A=({ea.get('min')}, {ea.get('max')}) != B=({eb.get('min')}, {eb.get('max')})"
            )
            if bounds_ce is None:
                bounds_ce = {
                    el["id"]: (False if el["kind"] == "BOOL" else int(el.get("min") or 0))
                    for el in norm_a["elements"]
                }
                if ea.get("max") != eb.get("max"):
                    bounds_ce[aid] = int(ea["max"] if ea.get("max") is not None else eb["max"])
                else:
                    bounds_ce[aid] = int(ea["min"] if ea.get("min") is not None else eb["min"])

    tier_a = norm_a.get("norm_tier")
    tier_b = norm_b.get("norm_tier")
    if (tier_a is not None or tier_b is not None) and tier_a != tier_b:
        reasons.append(f"norm_tier mismatch: A={tier_a} vs B={tier_b}")
    canon_t3_a = _canon_tier3_structure(norm_a.get("tier3_structure"))
    canon_t3_b = _canon_tier3_structure(norm_b.get("tier3_structure"), id_map)
    if canon_t3_a != canon_t3_b:
        reasons.append(f"tier3_structure mismatch: A={canon_t3_a} vs B={canon_t3_b}")
    canon_refs_a = _canon_norm_refs(norm_a.get("norm_refs"))
    canon_refs_b = _canon_norm_refs(norm_b.get("norm_refs"), id_map)
    if canon_refs_a != canon_refs_b:
        reasons.append(f"norm_refs mismatch: A={canon_refs_a} vs B={canon_refs_b}")

    spec_a = {"elements": norm_a["elements"], "trigger": norm_a.get("trigger"), "holds": norm_a["holds"]}
    spec_b_aligned = {
        "elements": norm_a["elements"],
        "trigger": _rewrite_var_ids(norm_b.get("trigger"), id_map),
        "holds": _rewrite_var_ids(norm_b["holds"], id_map),
    }
    rems_a = norm_a.get("remedies") or []
    rems_b_raw = [
        {
            **rb,
            "when_holds": _rewrite_var_ids(rb["when_holds"], id_map),
            "when_negated": _rewrite_var_ids(rb["when_negated"], id_map) if rb.get("when_negated") is not None else None,
        }
        for rb in (norm_b.get("remedies") or [])
    ]
    rem_map, rem_align_err = align_remedies(rems_a, rems_b_raw)
    rems_b = [
        {**rb, "id": rem_map[str(rb["id"])]} if (rem_map is not None and str(rb.get("id")) in rem_map) else rb
        for rb in rems_b_raw
    ]

    # Sound canonical AST equivalence fast-path
    trig_a, trig_b = spec_a.get("trigger"), spec_b_aligned.get("trigger")
    if (
        not reasons
        and bounds_match
        and rem_map is not None
        and ((trig_a is None) == (trig_b is None))
        and (trig_a is None or _canon_bool(trig_a) == _canon_bool(trig_b))
        and _canon_bool(spec_a["holds"]) == _canon_bool(spec_b_aligned["holds"])
        and _canon_remedies(rems_a) == _canon_remedies(rems_b)
        and tier_a == tier_b
        and canon_t3_a == canon_t3_b
        and canon_refs_a == canon_refs_b
    ):
        return {
            "norm_id": norm_a["norm_id"],
            "unit_slug": norm_a["unit_slug"],
            "status": "AUTO_APPROVED",
            "element_map_b_to_a": id_map,
            "counterexample": None,
            "reasons": [],
            "warnings": warnings,
        }

    # Sweep union of boundary literals from both A and B using compiled Python evaluators
    ev_a = compile_spec_evaluator(spec_a)
    ev_b = compile_spec_evaluator(spec_b_aligned)
    union_vecs = generate_vectors(spec_a) + generate_vectors(spec_b_aligned)
    ce: dict[str, Any] | None = None
    ver_pair: tuple[str, str] | None = None
    seen_k: set[tuple] = set()
    ids = [e["id"] for e in spec_a["elements"]]
    uniq_vecs: list[dict[str, Any]] = []
    for vec in union_vecs:
        k = tuple(vec[i] for i in ids)
        if k in seen_k:
            continue
        seen_k.add(k)
        uniq_vecs.append(vec)
        va = ev_a(vec)
        vb = ev_b(vec)
        if va != vb:
            ce = vec
            ver_pair = (va, vb)
            break

    if ce is None:
        zce, z3_status = _find_z3_counterexample(spec_a, spec_b_aligned)
        if zce is not None:
            ce = zce
            ver_pair = (ev_a(zce), ev_b(zce))
        elif z3_status == "unknown":
            reasons.append("Z3 solver timed out (unknown) — equivalence not proved")
        elif z3_status == "no_z3" and any(e["kind"] != "BOOL" for e in spec_a["elements"]):
            reasons.append("z3-solver unavailable — arithmetic equivalence not proved")

    if ce is not None and ver_pair is not None:
        reasons.append(f"semantic disagreement at {ce}: verdict_A={ver_pair[0]} vs verdict_B={ver_pair[1]}")

    # Check remedy expression equivalence when verdicts are otherwise aligned
    if ce is None and (rems_a or rems_b):
        if rem_map is None:
            reasons.append(rem_align_err or f"remedies id mismatch: A={[r.get('id') for r in rems_a]} vs B={[r.get('id') for r in rems_b]}")
        else:
            map_a = {r["id"]: r for r in rems_a}
            map_b = {r["id"]: r for r in rems_b}
            for rid in sorted(map_a):
                ra, rb = map_a[rid], map_b[rid]
                if ra["kind"] != rb["kind"]:
                    reasons.append(f"remedy '{rid}' kind mismatch: {ra['kind']} != {rb['kind']}")
                    continue
                if (ra.get("when_negated") is not None) != (rb.get("when_negated") is not None):
                    reasons.append(f"remedy '{rid}' when_negated presence mismatch")
                    continue
                pairs: list[tuple[str, Any, Any, bool]] = []
                if _canon_int(ra["when_holds"]) != _canon_int(rb["when_holds"]):
                    pairs.append(("when_holds", ra["when_holds"], rb["when_holds"], True))
                if ra.get("when_negated") is not None and _canon_int(ra["when_negated"]) != _canon_int(rb["when_negated"]):
                    pairs.append(("when_negated", ra["when_negated"], rb["when_negated"], False))
                for field_name, ea, eb, req_h in pairs:
                    r_ce: dict[str, Any] | None = None
                    target_v = "Holds" if req_h else "Negated"
                    for vec in uniq_vecs:
                        if ev_a(vec) == target_v and ev_b(vec) == target_v:
                            try:
                                va_i = eval_int_python(ea, vec)
                                vb_i = eval_int_python(eb, vec)
                                if va_i != vb_i:
                                    r_ce = vec
                                    reasons.append(f"remedy '{rid}' {field_name} disagreement at {vec}: {va_i} != {vb_i}")
                                    break
                            except Exception:
                                continue
                    if r_ce is None:
                        r_ce, r_st = _find_remedy_z3_counterexample(spec_a, spec_b_aligned, ea, eb, require_holds=req_h)
                        if r_ce is not None:
                            reasons.append(
                                f"remedy '{rid}' {field_name} Z3 disagreement at {r_ce}: "
                                f"{eval_int_python(ea, r_ce)} != {eval_int_python(eb, r_ce)}"
                            )
                        elif r_st == "unknown":
                            reasons.append(f"remedy '{rid}' {field_name} Z3 solver timed out (unknown)")
                        elif r_st == "no_z3":
                            reasons.append(f"remedy '{rid}' {field_name} z3-solver unavailable")
                    if r_ce is not None and ce is None:
                        ce = r_ce

            # Penumbra remedy_envelopes supervaluation parity when tier2_penumbra booleans exist
            penumbra_ids = [
                e["id"]
                for e in norm_a["elements"]
                if e["kind"] == "BOOL" and e.get("epistemic") == "tier2_penumbra"
            ]
            if ce is None and not reasons and 1 <= len(penumbra_ids) <= 8:
                import itertools
                for base_vec in uniq_vecs[:8]:
                    env_a: dict[str, tuple[int, int]] = {}
                    env_b: dict[str, tuple[int, int]] = {}
                    for ev_fn, rems_cur, env_out in ((ev_a, rems_a, env_a), (ev_b, rems_b, env_b)):
                        vals_by_rid: dict[str, list[int]] = {r["id"]: [] for r in rems_cur}
                        for bits in itertools.product((False, True), repeat=len(penumbra_ids)):
                            v_c = dict(base_vec)
                            for pid_k, bval in zip(penumbra_ids, bits):
                                v_c[pid_k] = bval
                            vd_c = ev_fn(v_c)
                            for r in rems_cur:
                                if vd_c == "Holds":
                                    vals_by_rid[r["id"]].append(eval_int_python(r["when_holds"], v_c))
                                elif vd_c == "Negated" and r.get("when_negated") is not None:
                                    vals_by_rid[r["id"]].append(eval_int_python(r["when_negated"], v_c))
                                else:
                                    vals_by_rid[r["id"]].append(0)
                        for r in rems_cur:
                            vs = vals_by_rid[r["id"]]
                            env_out[r["id"]] = (min(vs), max(vs))
                    if env_a != env_b:
                        ce = {k: ("penumbra" if k in penumbra_ids else base_vec[k]) for k in base_vec}
                        reasons.append(f"penumbra remedy_envelopes mismatch: A={env_a} vs B={env_b}")
                        break

    if ce is None and bounds_ce is not None:
        ce = bounds_ce

    status = "AUTO_APPROVED" if not reasons else "DISAGREEMENT"
    return {
        "norm_id": norm_a["norm_id"],
        "unit_slug": norm_a["unit_slug"],
        "status": status,
        "element_map_b_to_a": id_map,
        "counterexample": ce,
        "reasons": reasons,
        "warnings": warnings,
    }


def compare_packs(pack_a: dict[str, Any], pack_b: dict[str, Any]) -> dict[str, Any]:
    b_by_slug = {x["unit_slug"]: x for x in pack_b["norms"] if x.get("unit_slug")}
    b_by_unit: dict[tuple[str, tuple[int, ...]], list[dict[str, Any]]] = {}
    b_by_norm: dict[str, list[dict[str, Any]]] = {}
    for x in pack_b["norms"]:
        ukey = (x["norm_id"], tuple(sorted(x["scope"].get("covered_absaetze") or [])))
        b_by_unit.setdefault(ukey, []).append(x)
        b_by_norm.setdefault(x["norm_id"], []).append(x)

    results = []
    for na in pack_a["norms"]:
        nb = b_by_slug.get(na.get("unit_slug"))
        if nb is not None and nb["norm_id"] != na["norm_id"]:
            nb = None
        if nb is None:
            key = (na["norm_id"], tuple(sorted(na["scope"].get("covered_absaetze") or [])))
            cands = b_by_unit.get(key, [])
            if len(cands) == 1:
                nb = cands[0]
            elif len(cands) > 1:
                ta = _tok((na.get("scope") or {}).get("consequence_de", "")) | {
                    t for e in na.get("elements", []) for t in _tok(e.get("xml_anchor", ""))
                }
                nb = max(
                    cands,
                    key=lambda c: (
                        1 if len(c.get("elements", [])) == len(na.get("elements", [])) else 0,
                        _jaccard(
                            ta,
                            _tok((c.get("scope") or {}).get("consequence_de", ""))
                            | {t for e in c.get("elements", []) for t in _tok(e.get("xml_anchor", ""))},
                        ),
                    ),
                )
        if nb is None and len(b_by_norm.get(na["norm_id"], [])) == 1:
            nb = b_by_norm[na["norm_id"]][0]
        if nb is None:
            results.append({
                "norm_id": na["norm_id"],
                "unit_slug": na["unit_slug"],
                "status": "DISAGREEMENT",
                "reasons": [f"norm '{na['norm_id']}' missing from blind Pack B"],
            })
            continue
        results.append(compare_norm_specs(na, nb))

    agreed = sum(1 for r in results if r["status"] == "AUTO_APPROVED")
    return {
        "ok": agreed == len(results),
        "agreed": agreed,
        "total": len(results),
        "disagreements": len(results) - agreed,
        "results": results,
    }


_FUSSNOTEN_RX = re.compile(r"<fussnoten>.*?</fussnoten>", re.S)
_BR_RX = re.compile(r"<BR\s*/?>", re.IGNORECASE)
_ATTR_TAG_RX = re.compile(r"<([A-Za-z0-9_:-]+)(?:\s+[^>]*)?>")
_UNWRAP_TAG_RX = re.compile(r"</?(?:LA|Content|I|B|U|SP|NB|ABWFORMAT)>")
_SUP_RX = re.compile(r"<SUP>(\d+[a-z]?)</SUP>")
_EMPTY_TAG_RX = re.compile(r"<([A-Za-z0-9_:-]+)>\s*</\1>")
_BETWEEN_TAGS_RX = re.compile(r">\s+<")
_WS_RX = re.compile(r"\s+")
_P_BLOCK_RX = re.compile(r"<P>.*?</P>", re.S)
_P_ABS_NUM_RX = re.compile(r"<P>\s*\((\d+)[a-z]?\)")


def _clean_xml_for_prompt(raw_slice: str) -> str:
    s = _FUSSNOTEN_RX.sub("", raw_slice)
    s = _BR_RX.sub(" ", s)
    s = _ATTR_TAG_RX.sub(r"<\1>", s)
    s = _UNWRAP_TAG_RX.sub("", s)
    s = _SUP_RX.sub(r"[S\1] ", s)
    prev = None
    while prev != s:
        prev = s
        s = _EMPTY_TAG_RX.sub("", s)
    s = _BETWEEN_TAGS_RX.sub("><", s)
    return _WS_RX.sub(" ", s).strip()


def render_blind_review_prompt(
    pack: dict[str, Any],
    schema_frozen: bool = False,
    xml_bytes: bytes | None = None,
) -> str:
    """Emit ONLY compact verbatim XML slices + norm list (ZERO Pack A logic/verdict) to eliminate confirmation bias."""
    law = pack["law_slug"]
    sha = pack["xml_sha256"]
    if xml_bytes is None:
        xml_path = ensure_xml(law, sha)
        if xml_path is None:
            raise RuntimeError(f"could not fetch pinned XML for {law}")
        xml_bytes = xml_path.read_bytes()

    proto = pack.get("protocol", "normvm.pack.v1")
    lines = [
        f"# BLIND FORMALIZATION ({pack['jurabk']}/{law}) xml_sha256={sha} commit={pack['pinned_commit']}",
        f'Output `{proto}` JSON (`verdict_polarity`: `"positive_consequence"`|`"bar_or_exclusion"`, `COUNT`/unit kinds, `tier2_penumbra` on open terms'
        + (', `remedies`/`div_floor`/`div_half_up`/`min`/`max`/`norm_refs`/`tier3_structure`' if proto == "normvm.pack.v2" else '')
        + ').',
    ]
    if schema_frozen:
        lines.append("`schema` gives candidate variable IDs/kinds/ranges/anchors only; derive scope/verdict_polarity/epistemic/trigger/holds strictly from XML and add elements if any XML condition or defeater is missing.")
    lines.append("")
    seen_abs: dict[tuple[int, int], dict[int, list[str]]] = {}
    seen_para: dict[tuple[int, int, int], int] = {}
    seen_full: dict[tuple[int, int], int] = {}

    for idx, item in enumerate(pack["norms"], 1):
        bs, be = int(item["byte_start"]), int(item["byte_end"])
        sc = item.get("scope") or {}
        mode = sc.get("mode", "full_norm")
        cov = tuple(sorted(int(k) for k in (sc.get("covered_absaetze") or [])))
        hdr = f"#{idx} {item['citation']} ({item['norm_id']}/{item['unit_slug']} {bs}:{be})"
        schema_line = ""
        if schema_frozen:
            frozen = [
                {
                    k: e[k]
                    for k in ("id", "kind", "min", "max", "xml_anchor")
                    if k in e and e[k] is not None
                }
                for e in item.get("elements", [])
            ]
            schema_line = f"schema={json.dumps(frozen, ensure_ascii=False, separators=(',', ':'))}"

        key = (bs, be)
        emitted_subsection = False
        if mode == "subsections" and cov:
            if key not in seen_abs:
                cln_sub = _clean_xml_for_prompt(xml_bytes[bs:be].decode("utf-8", errors="strict"))
                by_abs: dict[int, list[str]] = {}
                for p in _P_BLOCK_RX.findall(cln_sub):
                    m = _P_ABS_NUM_RX.match(p)
                    if m:
                        by_abs.setdefault(int(m.group(1)), []).append(p)
                seen_abs[key] = by_abs
            by_abs = seen_abs[key]
            if all(k in by_abs for k in cov):
                parts: list[str] = []
                refs: list[str] = []
                for k in cov:
                    pkey = (bs, be, k)
                    if pkey in seen_para:
                        refs.append(f"Abs.({k})@#{seen_para[pkey]}")
                    else:
                        seen_para[pkey] = idx
                        parts.extend(by_abs[k])
                if refs and not parts:
                    lines.append(f"{hdr} (see {', '.join(refs)})")
                    if schema_line:
                        lines.append(schema_line)
                else:
                    lines.append(hdr + (f" (also {', '.join(refs)})" if refs else ""))
                    if schema_line:
                        lines.append(schema_line)
                    lines.append(f"```xml\n{''.join(parts)}\n```")
                emitted_subsection = True

        if not emitted_subsection:
            if key in seen_full:
                lines.append(f"{hdr} (see #{seen_full[key]})")
                if schema_line:
                    lines.append(schema_line)
            else:
                cln = _clean_xml_for_prompt(xml_bytes[bs:be].decode("utf-8", errors="strict"))
                seen_full[key] = idx
                lines.append(hdr)
                if schema_line:
                    lines.append(schema_line)
                lines.append(f"```xml\n{cln}\n```")
    return "\n".join(lines)


def self_test() -> int:
    pack_a, _ = _make_self_test_pack()
    # Test 1: Refactored semantically equivalent blind pack B (reordered elements + De Morgan equivalent AST)
    pack_b_ok = copy.deepcopy(pack_a)
    for item in pack_b_ok["norms"]:
        item["elements"] = list(reversed(item["elements"]))
        rename = {e["id"]: f"rev_{e['id']}" for e in item["elements"]}
        for e in item["elements"]:
            e["id"] = rename[e["id"]]
        item["trigger"] = _rewrite_var_ids(item.get("trigger"), rename)
        item["holds"] = _rewrite_var_ids(item["holds"], rename)
    # Also rewrite BGB § 12 holds via De Morgan equivalence: !( !recht_bestritten && !(gleicher && unbefugt && interesse) )
    r12 = pack_b_ok["norms"][1]["holds"]["any"]
    pack_b_ok["norms"][1]["holds"] = {"not": {"all": [{"not": r12[0]}, {"not": r12[1]}]}}

    cmp_ok = compare_packs(pack_a, pack_b_ok)
    assert cmp_ok["ok"] and cmp_ok["agreed"] == 2, f"Equivalent specs should AUTO_APPROVE: {cmp_ok}"

    # Test 2: Missing-exception mutant (author dropped !excluded / unbefugt or Satz 2 exception)
    pack_b_diff = copy.deepcopy(pack_b_ok)
    # Blind reviewer keeps BGB § 12 `unbefugt`, while author bug drops `unbefugt` in a mutated Pack A
    bad_a = copy.deepcopy(pack_a)
    bad_a["norms"][1]["holds"] = {"any": [{"var": "recht_bestritten"}, {"all": [{"var": "gleicher_name_gebraucht"}, {"var": "interesse_verletzt"}]}]}
    cmp_bad = compare_packs(bad_a, pack_b_diff)
    assert not cmp_bad["ok"] and cmp_bad["disagreements"] == 1, cmp_bad
    assert cmp_bad["results"][1]["counterexample"] is not None, cmp_bad

    # Test 3: Polarity mismatch must fail even when AST matches
    bad_pol = copy.deepcopy(pack_b_ok)
    bad_pol["norms"][0]["scope"]["verdict_polarity"] = "bar_or_exclusion"
    cmp_pol = compare_packs(pack_a, bad_pol)
    assert not cmp_pol["ok"] and any("verdict_polarity mismatch" in r for r in cmp_pol["results"][0]["reasons"]), cmp_pol

    # Test 4: schema_frozen must NOT leak epistemic tags, verdict_polarity, trigger, or holds
    sf_prompt = render_blind_review_prompt(pack_a, schema_frozen=True)
    for forbidden in ('"epistemic"', '"tier1_fact"', '"tier2_penumbra"', '"verdict_polarity"', '"holds"'):
        assert forbidden not in sf_prompt, f"schema_frozen leaked {forbidden}"
    assert "schema=" in sf_prompt

    # Test 5: 3-valued Silent vs Negated trigger difference MUST fail as DISAGREEMENT; epistemic drift alone AUTO_APPROVEs
    pack_sn = copy.deepcopy(pack_a)
    pack_sn["norms"][0]["trigger"] = {"all": [{"var": "verlangen_gestellt"}, {"var": "in_schriftform"}]}
    cmp_sn = compare_norm_specs(pack_a["norms"][0], pack_sn["norms"][0])
    assert cmp_sn["status"] == "DISAGREEMENT" and cmp_sn["counterexample"] is not None, f"Expected Silent!=Negated DISAGREEMENT: {cmp_sn}"

    pack_ep = copy.deepcopy(pack_a)
    pack_ep["norms"][0]["elements"][0]["epistemic"] = "tier2_penumbra"
    cmp_ep = compare_norm_specs(pack_a["norms"][0], pack_ep["norms"][0])
    assert cmp_ep["status"] == "AUTO_APPROVED" and any("epistemic" in w for w in cmp_ep["warnings"]), cmp_ep

    # Test 6 & 7: pack.v2 Z3 remedy equivalence (min/div_floor algebra) vs remedy disagreement counterexample
    v2_a = copy.deepcopy(pack_a["norms"][0])
    anc0 = v2_a["elements"][0]["xml_anchor"]
    v2_a["elements"].append({"id": "betrag", "kind": "EUR_CENTS", "min": 1, "max": 1000, "xml_anchor": anc0})
    v2_a["holds"] = {"all": [v2_a["holds"], {"ge": [{"var": "betrag"}, {"int": 10}]}]}
    v2_a["remedies"] = [{
        "id": "cap_amt",
        "kind": "EUR_CENTS",
        "label_de": "Begrenzung",
        "label_en": "Cap amount",
        "xml_anchor": anc0,
        "when_holds": {"min": [{"div_floor": [{"mul": [{"var": "betrag"}, {"int": 2}]}, {"int": 2}]}, {"int": 300}]},
    }]
    v2_b_ok = copy.deepcopy(v2_a)
    v2_b_ok["remedies"][0]["when_holds"] = {"min": [{"int": 300}, {"var": "betrag"}]}
    cmp_rem_ok = compare_norm_specs(v2_a, v2_b_ok)
    assert cmp_rem_ok["status"] == "AUTO_APPROVED", f"Equivalent v2 remedy should AUTO_APPROVE: {cmp_rem_ok}"

    v2_b_bad = copy.deepcopy(v2_a)
    v2_b_bad["remedies"][0]["when_holds"] = {"min": [{"int": 200}, {"var": "betrag"}]}
    cmp_rem_bad = compare_norm_specs(v2_a, v2_b_bad)
    assert cmp_rem_bad["status"] == "DISAGREEMENT" and cmp_rem_bad["counterexample"] is not None, cmp_rem_bad

    # Test 8: Integer [min, max] truncation and tier3_structure/norm_refs mismatch MUST fail
    v2_b_trunc = copy.deepcopy(v2_a)
    v2_b_trunc["elements"][-1]["max"] = 500
    cmp_trunc = compare_norm_specs(v2_a, v2_b_trunc)
    assert cmp_trunc["status"] == "DISAGREEMENT" and cmp_trunc["counterexample"] is not None, cmp_trunc

    v2_t3_a = copy.deepcopy(v2_a)
    v2_t3_a["norm_tier"] = "tier3_balancing"
    v2_t3_a["tier3_structure"] = {"mode": "atypik_ventil", "atypik_ventil_id": "verlangen_gestellt"}
    v2_t3_a["norm_refs"] = [{"target_law_slug": "bgb", "target_norm_id": "s32", "relation": "requires"}]
    v2_t3_b = copy.deepcopy(v2_t3_a)
    v2_t3_b["norm_refs"] = []
    cmp_refs = compare_norm_specs(v2_t3_a, v2_t3_b)
    assert cmp_refs["status"] == "DISAGREEMENT" and any("norm_refs" in r for r in cmp_refs["reasons"]), cmp_refs

    v2_bind_a = copy.deepcopy(v2_t3_a)
    v2_bind_a["norm_refs"][0]["bind_elem_id"] = v2_bind_a["elements"][0]["id"]
    v2_bind_b = copy.deepcopy(v2_bind_a)
    v2_bind_b["norm_refs"][0]["bind_elem_id"] = "betrag"
    cmp_bind = compare_norm_specs(v2_bind_a, v2_bind_b)
    assert cmp_bind["status"] == "DISAGREEMENT" and any("norm_refs" in r for r in cmp_bind["reasons"]), cmp_bind

    # Test 9: Penumbra remedy_envelopes parity across when_negated
    v2_pen_a = copy.deepcopy(v2_a)
    v2_pen_a["elements"][1]["epistemic"] = "tier2_penumbra"
    v2_pen_a["remedies"][0]["when_negated"] = {"int": 50}
    v2_pen_b = copy.deepcopy(v2_pen_a)
    v2_pen_b["remedies"][0]["when_negated"] = {"int": 90}
    cmp_pen = compare_norm_specs(v2_pen_a, v2_pen_b)
    assert cmp_pen["status"] == "DISAGREEMENT" and cmp_pen["counterexample"] is not None, cmp_pen

    # Test 10: Missing min/max on non-BOOL element raises ValueError (never KeyError)
    if z3 is not None:
        try:
            _build_z3_ctx([{"id": "missing_bounds", "kind": "EUR_CENTS"}])
            raise AssertionError("expected ValueError for missing min/max in _build_z3_ctx")
        except ValueError:
            pass

    # Test 11: Arbitrary renamed remedy IDs align cleanly; value drift on renamed remedy fails
    v2_ren_ok = copy.deepcopy(v2_a)
    v2_ren_ok["remedies"][0]["id"] = "fee_amt"
    cmp_ren_ok = compare_norm_specs(v2_a, v2_ren_ok)
    assert cmp_ren_ok["status"] == "AUTO_APPROVED", f"Renamed identical remedy should AUTO_APPROVE: {cmp_ren_ok}"

    v2_ren_bad = copy.deepcopy(v2_ren_ok)
    v2_ren_bad["remedies"][0]["when_holds"] = {"min": [{"int": 150}, {"var": "betrag"}]}
    cmp_ren_bad = compare_norm_specs(v2_a, v2_ren_bad)
    assert cmp_ren_bad["status"] == "DISAGREEMENT" and cmp_ren_bad["reasons"], cmp_ren_bad

    print(json.dumps({
        "status": "DIFF_REVIEW_PACK_SELFTEST_PASS",
        "equivalent_auto_approved": cmp_ok["agreed"],
        "mutant_counterexample": cmp_bad["results"][1]["counterexample"],
        "silent_negated_disagreement": cmp_sn["counterexample"],
        "epistemic_warnings": len(cmp_ep["warnings"]),
        "v2_remedy_disagreement_ce": cmp_rem_bad["counterexample"],
    }))
    return 0


def main(argv: list[str]) -> int:
    if argv == ["--self-test"]:
        return self_test()
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p_cmp = sub.add_parser("compare", help="Compare author pack against independent blind pack")
    p_cmp.add_argument("pack_a", type=pathlib.Path)
    p_cmp.add_argument("pack_b", type=pathlib.Path)
    p_cmp.add_argument("--json", action="store_true")

    p_pr = sub.add_parser("review-prompt", help="Print blind review prompt with XML slices only")
    p_pr.add_argument("pack", type=pathlib.Path)
    p_pr.add_argument("--schema-frozen", action="store_true", help="Include read-only element schema IDs/kinds/anchors without logic ASTs")

    args = ap.parse_args(argv)
    if args.cmd == "review-prompt":
        pack = json.loads(args.pack.read_text(encoding="utf-8"))
        print(render_blind_review_prompt(pack, schema_frozen=args.schema_frozen))
        return 0
    if args.cmd == "compare":
        pa = json.loads(args.pack_a.read_text(encoding="utf-8"))
        pb = json.loads(args.pack_b.read_text(encoding="utf-8"))
        res = compare_packs(pa, pb)
        if args.json:
            print(json.dumps(res, ensure_ascii=False, indent=2))
        else:
            for r in res["results"]:
                ce = f" counterexample={r['counterexample']}" if r.get("counterexample") else ""
                why = f" ({'; '.join(r['reasons'])})" if r.get("reasons") else ""
                print(f"{r['status']:13s} {r['norm_id']} [{r['unit_slug']}]{ce}{why}")
            print(f"DIFF_REVIEW_SUMMARY agreed={res['agreed']}/{res['total']} disagreements={res['disagreements']}")
        return 0 if res["ok"] else 1
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
