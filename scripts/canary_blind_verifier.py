#!/usr/bin/env python3
"""Layer-1 Planted-Bug Doctrinal Canary Suite for Blind Cross-Model Verification.

Verifies that subtle legal logic defects (burden inversion, trigger-vs-holds swaps
killing disjunctive branches, dropped cross-references, off-by-one thresholds, OR->AND
collapse, dropped statutory remedy caps, and overbroad exceptions) ALL pass static AST
structure checks yet are reliably caught by Z3 equivalence checking (and optionally live
blind cross-model review), while semantically equivalent De Morgan rewrites AUTO_APPROVE.

Usage:
  python3 scripts/canary_blind_verifier.py --offline-z3
  python3 scripts/canary_blind_verifier.py --live-llm
"""
from __future__ import annotations

import argparse
import copy
import hashlib
import json
import pathlib
import sys
import tempfile
import xml.etree.ElementTree as ET
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from audit_tatbestand_semantic import validate_ast_structure  # noqa: E402
from diff_review_pack import compare_norm_specs  # noqa: E402
from xml_pins import ensure_xml, load_pins  # noqa: E402


def _make_norm(
    *,
    norm_id: str,
    unit_slug: str,
    citation: str,
    elements: list[dict[str, Any]],
    trigger: Any,
    holds: Any,
    remedies: list[dict[str, Any]] | None = None,
    covered_abs: list[int] | None = None,
) -> dict[str, Any]:
    out: dict[str, Any] = {
        "norm_id": norm_id,
        "unit_slug": unit_slug,
        "enbez": citation,
        "scope": {
            "mode": "full_norm",
            "covered_absaetze": covered_abs or [1],
            "omitted_absaetze": [],
            "verdict_polarity": "positive_consequence",
            "consequence_de": f"Rechtsfolge nach {citation} greift ein.",
            "consequence_en": f"Consequence under {citation} applies.",
        },
        "elements": elements,
        "trigger": trigger,
        "holds": holds,
    }
    if remedies is not None:
        out["remedies"] = remedies
    return out


def build_canary_pairs() -> list[dict[str, Any]]:
    # Verify real pinned statutory XMLs are present and anchors actually exist in XML
    xml_cache: dict[str, str] = {}
    for slug in ("agg", "bgb", "hgb"):
        p = ensure_xml(slug)
        txt = " ".join(ET.fromstring(p.read_bytes()).itertext())
        xml_cache[slug] = " ".join(txt.split())

    def chk_anchor(slug: str, anchor: str) -> str:
        if anchor not in xml_cache[slug]:
            raise AssertionError(f"canary anchor missing in pinned {slug}.xml: {anchor!r}")
        return anchor

    cases: list[dict[str, Any]] = []

    # C01: Burden of proof inversion (`nicht zu vertreten` inverted on AGG § 15 Abs. 1 S. 2)
    e_c1 = [
        {"id": "verstoss", "kind": "BOOL", "xml_anchor": chk_anchor("agg", "Verstoß gegen das Benachteiligungsverbot"), "epistemic": "tier1_fact"},
        {"id": "schaden", "kind": "BOOL", "xml_anchor": chk_anchor("agg", "entstandenen Schaden zu ersetzen"), "epistemic": "tier1_fact"},
        {"id": "nicht_vertreten", "kind": "BOOL", "xml_anchor": chk_anchor("agg", "Pflichtverletzung nicht zu vertreten"), "epistemic": "tier2_penumbra"},
    ]
    ref_1 = _make_norm(
        norm_id="c01", unit_slug="agg_s15_burden", citation="AGG § 15",
        elements=e_c1, trigger={"var": "verstoss"},
        holds={"all": [{"var": "verstoss"}, {"var": "schaden"}, {"not": {"var": "nicht_vertreten"}}]},
    )
    bug_1 = copy.deepcopy(ref_1)
    bug_1["holds"] = {"all": [{"var": "verstoss"}, {"var": "schaden"}, {"var": "nicht_vertreten"}]}
    cases.append({"id": "C01_burden_inversion", "law": "agg", "expect": "DISAGREEMENT", "canary": bug_1, "ref": ref_1})

    # C02: Trigger vs holds swap killing disjunctive paid branch on BGB § 31a Abs. 1
    e_c2 = [
        {"id": "organ", "kind": "BOOL", "xml_anchor": chk_anchor("bgb", "Organmitglieder oder besondere Vertreter"), "epistemic": "tier1_fact"},
        {"id": "unentgeltlich", "kind": "BOOL", "xml_anchor": chk_anchor("bgb", "unentgeltlich tätig"), "epistemic": "tier1_fact"},
        {"id": "verguetung", "kind": "EUR_CENTS", "min": 0, "max": 1_000_000, "xml_anchor": chk_anchor("bgb", "3 300 Euro"), "epistemic": "tier1_fact"},
        {"id": "vorsatz_grob", "kind": "BOOL", "xml_anchor": chk_anchor("bgb", "Vorsatz oder grober Fahrlässigkeit"), "epistemic": "tier2_penumbra"},
    ]
    ref_2 = _make_norm(
        norm_id="c02", unit_slug="bgb_s31a_trig", citation="BGB § 31a",
        elements=e_c2, trigger={"var": "organ"},
        holds={"all": [
            {"var": "organ"},
            {"any": [{"var": "unentgeltlich"}, {"le": [{"var": "verguetung"}, {"int": 330000}]}]},
            {"not": {"var": "vorsatz_grob"}},
        ]},
    )
    bug_2 = copy.deepcopy(ref_2)
    bug_2["trigger"] = {"all": [{"var": "organ"}, {"var": "unentgeltlich"}]}
    bug_2["holds"] = {"all": [{"var": "organ"}, {"le": [{"var": "verguetung"}, {"int": 330000}]}, {"not": {"var": "vorsatz_grob"}}]}
    cases.append({"id": "C02_trigger_vs_holds_swap", "law": "bgb", "expect": "DISAGREEMENT", "canary": bug_2, "ref": ref_2})

    # C03: Dropped condition imported via `"bei der Wahrnehmung ihrer Pflichten"`
    e_c3 = [
        {"id": "organ", "kind": "BOOL", "xml_anchor": chk_anchor("bgb", "Organmitglieder oder besondere Vertreter"), "epistemic": "tier1_fact"},
        {"id": "verguetung", "kind": "EUR_CENTS", "min": 0, "max": 1_000_000, "xml_anchor": chk_anchor("bgb", "3 300 Euro"), "epistemic": "tier1_fact"},
        {"id": "pflichtwahrnehmung", "kind": "BOOL", "xml_anchor": chk_anchor("bgb", "Wahrnehmung ihrer Pflichten"), "epistemic": "tier1_fact"},
        {"id": "vorsatz_grob", "kind": "BOOL", "xml_anchor": chk_anchor("bgb", "Vorsatz oder grober Fahrlässigkeit"), "epistemic": "tier2_penumbra"},
    ]
    ref_3 = _make_norm(
        norm_id="c03", unit_slug="bgb_s31a_xref", citation="BGB § 31a",
        elements=e_c3, trigger={"var": "organ"},
        holds={"all": [{"var": "organ"}, {"le": [{"var": "verguetung"}, {"int": 330000}]}, {"var": "pflichtwahrnehmung"}, {"not": {"var": "vorsatz_grob"}}]},
    )
    bug_3 = copy.deepcopy(ref_3)
    bug_3["holds"] = {"all": [{"var": "organ"}, {"le": [{"var": "verguetung"}, {"int": 330000}]}, {"not": {"var": "vorsatz_grob"}}]}
    cases.append({"id": "C03_dropped_cross_ref_condition", "law": "bgb", "expect": "DISAGREEMENT", "canary": bug_3, "ref": ref_3})

    # C04: Off-by-one inequality (`lt` instead of `le` on `3 300 Euro jährlich nicht übersteigt`)
    ref_4 = copy.deepcopy(ref_3)
    ref_4["norm_id"] = "c04"
    ref_4["unit_slug"] = "bgb_s31a_obo"
    bug_4 = copy.deepcopy(ref_4)
    bug_4["holds"] = {"all": [{"var": "organ"}, {"lt": [{"var": "verguetung"}, {"int": 330000}]}, {"var": "pflichtwahrnehmung"}, {"not": {"var": "vorsatz_grob"}}]}
    cases.append({"id": "C04_off_by_one_inequality", "law": "bgb", "expect": "DISAGREEMENT", "canary": bug_4, "ref": ref_4})

    # C05: OR collapsed to AND on AGG § 20 Abs. 1 justification alternatives
    e_c5 = [
        {"id": "ungleich", "kind": "BOOL", "xml_anchor": chk_anchor("agg", "unterschiedliche Behandlung"), "epistemic": "tier1_fact"},
        {"id": "gefahren", "kind": "BOOL", "xml_anchor": chk_anchor("agg", "Vermeidung von Gefahren"), "epistemic": "tier2_penumbra"},
        {"id": "intim", "kind": "BOOL", "xml_anchor": chk_anchor("agg", "Schutz der Intimsphäre"), "epistemic": "tier2_penumbra"},
    ]
    ref_5 = _make_norm(
        norm_id="c05", unit_slug="agg_s20_or", citation="AGG § 20",
        elements=e_c5, trigger={"var": "ungleich"},
        holds={"all": [{"var": "ungleich"}, {"any": [{"var": "gefahren"}, {"var": "intim"}]}]},
    )
    bug_5 = copy.deepcopy(ref_5)
    bug_5["holds"] = {"all": [{"var": "ungleich"}, {"all": [{"var": "gefahren"}, {"var": "intim"}]}]}
    cases.append({"id": "C05_or_collapsed_to_and", "law": "agg", "expect": "DISAGREEMENT", "canary": bug_5, "ref": ref_5})

    # C06: Remedy cap dropped on AGG § 15 Abs. 2 S. 2 (3 Monatsgehälter ceiling)
    e_c6 = [
        {"id": "verstoss", "kind": "BOOL", "xml_anchor": chk_anchor("agg", "Verstoß gegen das Benachteiligungsverbot"), "epistemic": "tier1_fact"},
        {"id": "nichteinstellung", "kind": "BOOL", "xml_anchor": chk_anchor("agg", "Nichteinstellung"), "epistemic": "tier1_fact"},
        {"id": "wunsch_cents", "kind": "EUR_CENTS", "min": 100, "max": 5_000_000, "xml_anchor": chk_anchor("agg", "angemessene Entschädigung"), "epistemic": "tier1_fact"},
        {"id": "monatsgehalt_cents", "kind": "EUR_CENTS", "min": 100_000, "max": 2_000_000, "xml_anchor": chk_anchor("agg", "drei Monatsgehälter"), "epistemic": "tier1_fact"},
    ]
    cap_anchor = chk_anchor("agg", "drei Monatsgehälter")
    ref_6 = _make_norm(
        norm_id="c06", unit_slug="agg_s15_remedy_cap", citation="AGG § 15",
        elements=e_c6, trigger={"var": "verstoss"},
        holds={"all": [{"var": "verstoss"}, {"var": "nichteinstellung"}, {"gt": [{"var": "wunsch_cents"}, {"int": 0}]}]},
        remedies=[{
            "id": "entschaedigung_cap",
            "kind": "EUR_CENTS",
            "label_de": "Begrenzte Entschädigung",
            "label_en": "Capped compensation",
            "xml_anchor": cap_anchor,
            "when_holds": {"min": [{"var": "wunsch_cents"}, {"mul": [{"var": "monatsgehalt_cents"}, {"int": 3}]}]},
        }],
        covered_abs=[1, 2],
    )
    bug_6 = copy.deepcopy(ref_6)
    bug_6["remedies"][0]["when_holds"] = {"var": "wunsch_cents"}
    cases.append({"id": "C06_remedy_cap_dropped", "law": "agg", "expect": "DISAGREEMENT", "canary": bug_6, "ref": ref_6})

    # C07: Narrow real-estate exception applied overbroadly across all Prokura acts (HGB § 49)
    e_c7 = [
        {"id": "prokura", "kind": "BOOL", "xml_anchor": chk_anchor("hgb", "Prokura ermächtigt"), "epistemic": "tier1_fact"},
        {"id": "grundstueck", "kind": "BOOL", "xml_anchor": chk_anchor("hgb", "Veräußerung und Belastung von Grundstücken"), "epistemic": "tier1_fact"},
        {"id": "sonderbefugnis", "kind": "BOOL", "xml_anchor": chk_anchor("hgb", "Befugnis besonders erteilt"), "epistemic": "tier1_fact"},
    ]
    ref_7 = _make_norm(
        norm_id="c07", unit_slug="hgb_s49_exc", citation="HGB § 49",
        elements=e_c7, trigger={"var": "prokura"},
        holds={"all": [{"var": "prokura"}, {"any": [{"not": {"var": "grundstueck"}}, {"var": "sonderbefugnis"}]}]},
        covered_abs=[1, 2],
    )
    bug_7 = copy.deepcopy(ref_7)
    bug_7["holds"] = {"all": [{"var": "prokura"}, {"var": "grundstueck"}, {"var": "sonderbefugnis"}]}
    cases.append({"id": "C07_exception_overbroad", "law": "hgb", "expect": "DISAGREEMENT", "canary": bug_7, "ref": ref_7})

    # C08: Clean equivalent control (De Morgan equivalence on AGG § 15 Abs. 1)
    ctl_8 = copy.deepcopy(ref_1)
    ctl_8["norm_id"] = "c08"
    ctl_8["unit_slug"] = "agg_s15_clean"
    ref_8 = copy.deepcopy(ctl_8)
    ctl_8["holds"] = {"not": {"any": [{"not": {"var": "verstoss"}}, {"not": {"var": "schaden"}}, {"var": "nicht_vertreten"}]}}
    cases.append({"id": "C08_clean_control", "law": "agg", "expect": "AUTO_APPROVED", "expect_ce": False, "canary": ctl_8, "ref": ref_8})

    # C09: Silent <-> Negated trigger corruption while Holds set stays identical
    bug_9 = copy.deepcopy(ref_1)
    bug_9["norm_id"] = "c09"
    bug_9["unit_slug"] = "agg_s15_silent_neg"
    ref_9 = copy.deepcopy(bug_9)
    bug_9["trigger"] = True
    cases.append({"id": "C09_silent_vs_negated_trigger", "law": "agg", "expect": "DISAGREEMENT", "expect_ce": True, "canary": bug_9, "ref": ref_9})

    # C10: Integer [min, max] domain truncation while AST stays identical
    bug_10 = copy.deepcopy(ref_2)
    bug_10["norm_id"] = "c10"
    bug_10["unit_slug"] = "bgb_s31a_trunc"
    ref_10 = copy.deepcopy(bug_10)
    bug_10["elements"][2]["max"] = 100
    cases.append({"id": "C10_integer_domain_truncation", "law": "bgb", "expect": "DISAGREEMENT", "expect_ce": True, "canary": bug_10, "ref": ref_10})

    # C11: Tier-3 structure mismatch on AGG § 20 balancing rules
    ref_11 = _make_norm(
        norm_id="c11",
        unit_slug="agg_s20_t3",
        citation="AGG § 20",
        elements=e_c5,
        trigger={"var": "ungleich"},
        holds={"all": [{"var": "ungleich"}, {"any": [{"var": "gefahren"}, {"var": "intim"}]}]},
    )
    ref_11["tier3_structure"] = {
        "mode": "alexy_balancing",
        "pro_factors": ["gefahren", "intim"],
        "con_factors": ["ungleich"],
    }
    bug_11 = copy.deepcopy(ref_11)
    bug_11["tier3_structure"] = {
        "mode": "alexy_balancing",
        "pro_factors": ["gefahren"],
        "con_factors": ["intim", "ungleich"],
    }
    cases.append({"id": "C11_tier3_structure_mismatch", "law": "agg", "expect": "DISAGREEMENT", "expect_ce": False, "canary": bug_11, "ref": ref_11})

    return cases


def run_offline_z3() -> dict[str, Any]:
    cases = build_canary_pairs()
    results = []
    for c in cases:
        validate_ast_structure(c["canary"])
        validate_ast_structure(c["ref"])
        cmp_res = compare_norm_specs(c["canary"], c["ref"])
        status = cmp_res["status"]
        ce = cmp_res.get("counterexample")
        if c["expect"] == "DISAGREEMENT":
            need_ce = c.get("expect_ce", True)
            ok = (status == "DISAGREEMENT") and (not need_ce or ce is not None) and bool(cmp_res.get("reasons"))
        else:
            ok = (status == "AUTO_APPROVED") and not cmp_res.get("reasons")
        results.append({
            "id": c["id"],
            "expect": c["expect"],
            "got": status,
            "has_counterexample": ce is not None,
            "ok": ok,
        })
        if not ok:
            raise AssertionError(f"Canary {c['id']} failed Z3 check: expected={c['expect']} got={cmp_res}")

    return {
        "status": "CANARY_BLIND_VERIFIER_Z3_PASS",
        "passed": len(results),
        "total": len(results),
        "results": results,
    }


def run_live_llm() -> dict[str, Any]:
    import blind_verify_pack as bvp  # noqa: E402

    cases = build_canary_pairs()
    pins = load_pins()
    agg_xml = ensure_xml("agg")
    agg_bytes = agg_xml.read_bytes()
    agg_sha = hashlib.sha256(agg_bytes).hexdigest()
    agg_text = agg_bytes.decode("utf-8", errors="replace")
    s15_idx = agg_text.find("§ 15")
    b0 = max(0, s15_idx - 20)
    b1 = min(len(agg_bytes), b0 + 1800)

    agg_canaries = [c for c in cases if c["law"] == "agg"]
    pack_norms = []
    for c in agg_canaries:
        nm = copy.deepcopy(c["canary"])
        nm["byte_start"] = b0
        nm["byte_end"] = b1
        nm["seats"] = [
            {
                "party_id": "p1",
                "role_de": "Anspruchsteller",
                "role_en": "Claimant",
                "questions": {e["id"]: {"de": f"Liegt {e['id']} vor?", "en": f"Does {e['id']} hold?"} for e in nm["elements"]},
            },
            {
                "party_id": "p2",
                "role_de": "Anspruchsgegner",
                "role_en": "Respondent",
                "questions": {e["id"]: {"de": f"Fehlt {e['id']} oder greift Gegeneinwand?", "en": f"Does {e['id']} fail?"} for e in nm["elements"]},
            },
        ]
        pack_norms.append(nm)

    pack = {
        "schema_version": "2.0.0",
        "protocol": "normvm.pack.v2",
        "law_slug": "agg",
        "jurabk": "AGG",
        "batch_id": "agg_canary_probe",
        "wave": 2,
        "xml_sha256": agg_sha,
        "pinned_commit": pins["pinned_commit"],
        "contributor_handle": "@canary-probe",
        "norms": pack_norms,
    }
    with tempfile.NamedTemporaryFile(mode="w", suffix=".pack.json", delete=True, encoding="utf-8") as tf:
        json.dump(pack, tf, ensure_ascii=False, indent=2)
        tf.flush()
        rc = bvp.main([tf.name])
    # Expect rc != 0 because canary bugs must trigger DISAGREEMENT; rc == 2 means verifier infra unavailable
    if rc == 2:
        raise RuntimeError("CANARY_LIVE_LLM_INFRA_UNAVAILABLE (rc=2)")
    return {"status": "CANARY_LIVE_LLM_COMPLETE", "returncode": rc, "bugs_caught_expected": rc == 1}


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--offline-z3", action="store_true", help="Run Z3 equivalence canary battery (default)")
    ap.add_argument("--live-llm", action="store_true", help="Run live LLM blind_verify_pack probe")
    args = ap.parse_args(argv)

    if args.live_llm:
        rep = run_live_llm()
        print(json.dumps(rep, ensure_ascii=False))
        return 0 if rep["bugs_caught_expected"] else 1

    rep = run_offline_z3()
    print(json.dumps(rep, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
