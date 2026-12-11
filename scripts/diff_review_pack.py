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

from audit_tatbestand_semantic import _make_self_test_pack, eval_spec_python, normalize_for_anchor  # noqa: E402
from verify_tatbestand import generate_vectors  # noqa: E402
from xml_pins import ensure_xml  # noqa: E402

try:
    import z3  # type: ignore
except ImportError:
    z3 = None


def _tok(s: str) -> set[str]:
    return {t for t in re.findall(r"[a-z0-9äöüß]+", normalize_for_anchor(s)) if len(t) >= 3}


def _jaccard(a: set[str], b: set[str]) -> float:
    if not a and not b:
        return 1.0
    if not a or not b:
        return 0.0
    return len(a & b) / len(a | b)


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
    """Align each B element id -> matching A element id using xml_anchor + kind + id tokens."""
    if len(elems_a) != len(elems_b):
        return None, f"element count differs: A={len(elems_a)} vs B={len(elems_b)}"
    scores: list[tuple[float, int, int]] = []
    for ib, eb in enumerate(elems_b):
        tb = _tok(eb.get("xml_anchor", "")) | _tok(eb.get("id", "")) | _tok(eb.get("label_de", ""))
        for ia, ea in enumerate(elems_a):
            if (ea["kind"] == "BOOL") != (eb["kind"] == "BOOL"):
                continue
            ta = _tok(ea.get("xml_anchor", "")) | _tok(ea.get("id", "")) | _tok(ea.get("label_de", ""))
            anc_sim = _jaccard(_tok(ea.get("xml_anchor", "")), _tok(eb.get("xml_anchor", "")))
            all_sim = _jaccard(ta, tb)
            id_bonus = 0.25 if ea["id"] == eb["id"] else 0.0
            kind_bonus = 0.1 if ea["kind"] == eb["kind"] else 0.0
            scores.append((anc_sim * 0.65 + all_sim * 0.35 + id_bonus + kind_bonus, ib, ia))
    scores.sort(reverse=True)
    b_to_a: dict[int, int] = {}
    used_a: set[int] = set()
    for sc, ib, ia in scores:
        if ib in b_to_a or ia in used_a or sc <= 0.0:
            continue
        b_to_a[ib] = ia
        used_a.add(ia)
    if len(b_to_a) != len(elems_b):
        return None, "elements could not be 1-to-1 aligned (incompatible BOOL/INT kinds or anchors)"
    return {elems_b[ib]["id"]: elems_a[ia]["id"] for ib, ia in b_to_a.items()}, "ok"


def _find_z3_counterexample(spec_a: dict[str, Any], spec_b: dict[str, Any]) -> tuple[dict[str, Any] | None, str]:
    if z3 is None:
        return None, "no_z3"
    vars_z3: dict[str, Any] = {}
    s = z3.Solver()
    s.set("timeout", 2000)
    for el in spec_a["elements"]:
        eid = el["id"]
        if el["kind"] == "BOOL":
            vars_z3[eid] = z3.Bool(eid)
        else:
            v = z3.Int(eid)
            vars_z3[eid] = v
            s.add(v >= int(el["min"]), v <= int(el["max"]))

    def zint(e: Any) -> Any:
        k, a = next(iter(e.items()))
        if k == "var":
            return vars_z3[a]
        if k == "int":
            return int(a)
        x, y = zint(a[0]), zint(a[1])
        return x + y if k == "add" else x - y if k == "sub" else x * y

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

    def zverdict(sp: dict[str, Any]) -> Any:
        tr = zbool(sp["trigger"]) if sp.get("trigger") is not None else True
        hd = zbool(sp["holds"])
        return z3.If(z3.Not(tr), 0, z3.If(hd, 1, 2))

    s.add(zverdict(spec_a) != zverdict(spec_b))
    chk = s.check()
    if chk == z3.unsat:
        return None, "unsat"
    if chk != z3.sat:
        return None, "unknown"
    m = s.model()
    out: dict[str, Any] = {}
    for el in spec_a["elements"]:
        val = m.eval(vars_z3[el["id"]], model_completion=True)
        out[el["id"]] = bool(z3.is_true(val)) if el["kind"] == "BOOL" else int(val.as_long())
    return out, "sat"


def compare_norm_specs(norm_a: dict[str, Any], norm_b: dict[str, Any]) -> dict[str, Any]:
    reasons: list[str] = []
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
        return {"norm_id": norm_a["norm_id"], "unit_slug": norm_a["unit_slug"], "status": "DISAGREEMENT", "reasons": reasons}

    # Check epistemic & int-kind parity on aligned pairs
    el_a_map = {e["id"]: e for e in norm_a["elements"]}
    el_b_map = {e["id"]: e for e in norm_b["elements"]}
    for bid, aid in id_map.items():
        ea, eb = el_a_map[aid], el_b_map[bid]
        if ea["kind"] != eb["kind"]:
            reasons.append(f"kind mismatch on '{aid}' vs '{bid}': {ea['kind']} != {eb['kind']}")
        if ea.get("epistemic") != eb.get("epistemic"):
            reasons.append(f"epistemic tag mismatch on '{aid}' vs '{bid}': {ea.get('epistemic')} != {eb.get('epistemic')}")

    spec_a = {"elements": norm_a["elements"], "trigger": norm_a.get("trigger"), "holds": norm_a["holds"]}
    spec_b_aligned = {
        "elements": norm_a["elements"],
        "trigger": _rewrite_var_ids(norm_b.get("trigger"), id_map),
        "holds": _rewrite_var_ids(norm_b["holds"], id_map),
    }

    # Sweep union of boundary literals from both A and B
    lits: set[int] = set()
    _int_consts(spec_b_aligned.get("trigger"), lits)
    _int_consts(spec_b_aligned["holds"], lits)
    union_vecs = generate_vectors(spec_a) + generate_vectors(spec_b_aligned)
    ce: dict[str, Any] | None = None
    ver_pair: tuple[str, str] | None = None
    seen_k: set[tuple] = set()
    ids = [e["id"] for e in spec_a["elements"]]
    for vec in union_vecs:
        k = tuple(vec[i] for i in ids)
        if k in seen_k:
            continue
        seen_k.add(k)
        va = eval_spec_python(spec_a, vec)
        vb = eval_spec_python(spec_b_aligned, vec)
        if va != vb:
            ce = vec
            ver_pair = (va, vb)
            break

    if ce is None:
        zce, z3_status = _find_z3_counterexample(spec_a, spec_b_aligned)
        if zce is not None:
            ce = zce
            ver_pair = (eval_spec_python(spec_a, zce), eval_spec_python(spec_b_aligned, zce))
        elif z3_status == "unknown":
            reasons.append("Z3 solver timed out (unknown) — equivalence not proved")
        elif z3_status == "no_z3" and any(e["kind"] != "BOOL" for e in spec_a["elements"]):
            reasons.append("z3-solver unavailable — arithmetic equivalence not proved")

    if ce is not None and ver_pair is not None:
        reasons.append(f"semantic disagreement at {ce}: verdict_A={ver_pair[0]} vs verdict_B={ver_pair[1]}")

    status = "AUTO_APPROVED" if not reasons else "DISAGREEMENT"
    return {
        "norm_id": norm_a["norm_id"],
        "unit_slug": norm_a["unit_slug"],
        "status": status,
        "element_map_b_to_a": id_map,
        "counterexample": ce,
        "reasons": reasons,
    }


def compare_packs(pack_a: dict[str, Any], pack_b: dict[str, Any]) -> dict[str, Any]:
    b_by_unit = {(x["norm_id"], tuple(sorted(x["scope"].get("covered_absaetze") or []))): x for x in pack_b["norms"]}
    b_by_norm: dict[str, list[dict[str, Any]]] = {}
    for x in pack_b["norms"]:
        b_by_norm.setdefault(x["norm_id"], []).append(x)

    results = []
    for na in pack_a["norms"]:
        key = (na["norm_id"], tuple(sorted(na["scope"].get("covered_absaetze") or [])))
        nb = b_by_unit.get(key)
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


def render_blind_review_prompt(pack: dict[str, Any]) -> str:
    """Emit ONLY verbatim XML slices + norm list (ZERO Pack A spec) to eliminate confirmation bias."""
    law = pack["law_slug"]
    sha = pack["xml_sha256"]
    xml_path = ensure_xml(law, sha)
    if xml_path is None:
        raise RuntimeError(f"could not fetch pinned XML for {law}")
    xml_bytes = xml_path.read_bytes()

    lines = [
        f"# BLIND INDEPENDENT LEGAL FORMALIZATION REVIEW ({pack['jurabk']} / {law})",
        "",
        "Write an independent `normvm.pack.v1` JSON (`blind.pack.json`) directly from the verbatim statutory text below.",
        "You are intentionally NOT shown the author's elements, formulas, or seats.",
        "Requirements: `xml_sha256` = `" + sha + "`, `pinned_commit` = `" + pack["pinned_commit"] + "`, `law_slug` = `" + law + "`.",
        "Set `scope.verdict_polarity` strictly to `\"positive_consequence\"` (claim/duty/power holds) or `\"bar_or_exclusion\"` (inadmissible/barred/excluded/void).",
        "Use `COUNT` + integer cross-multiplication for ratios/quorums, `MONTHS`/`YEARS`/`DAYS`/`EUR_CENTS` for thresholds,",
        "and tag EVERY open-textured predicate (`wichtiger Grund`, `erforderlich`, `unbefugt`, `verschulden`, ...) as `epistemic: \"tier2_penumbra\"`.",
        "Then compare with: `./normvm diff-review <author.pack.json> blind.pack.json`.",
        "",
    ]
    for idx, item in enumerate(pack["norms"], 1):
        bs, be = int(item["byte_start"]), int(item["byte_end"])
        slice_txt = xml_bytes[bs:be].decode("utf-8", errors="strict")
        lines += [
            f"## {idx}. {item['citation']} (`norm_id={item['norm_id']}`, `unit_slug={item['unit_slug']}`, bytes `{bs}..{be}`)",
            f"```xml-slice\n{slice_txt}\n```",
            "",
        ]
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

    print(json.dumps({
        "status": "DIFF_REVIEW_PACK_SELFTEST_PASS",
        "equivalent_auto_approved": cmp_ok["agreed"],
        "mutant_counterexample": cmp_bad["results"][1]["counterexample"],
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

    args = ap.parse_args(argv)
    if args.cmd == "review-prompt":
        pack = json.loads(args.pack.read_text(encoding="utf-8"))
        print(render_blind_review_prompt(pack))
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
