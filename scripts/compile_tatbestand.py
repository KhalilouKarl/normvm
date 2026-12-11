#!/usr/bin/env python3
"""Canonical Deterministic Tatbestand Compiler (normvm.tatbestand.v1 / normvm.pack.v1 -> Lean 4 & Clusters).

One shared, fuzz-tested compiler in the repo so external agents NEVER write ad-hoc generators:
  1. Compiles a `normvm.pack.v1` pack into ONE batched Lean 4 verification file
     (all norms + universal biconditional soundness theorems + Rust<->Lean vector checks).
  2. Materializes/verifies full 7-file cluster folders (`--emit-clusters` / `--verify-clusters`)
     with byte-exact pinned @ref XML slices and schema-compliant manifest/seats/tests.
  3. Runs a 75-spec randomized fuzz test against Rust `normvm-cli` and `lake env lean` (`--fuzz 75`).

Usage:
    python3 scripts/compile_tatbestand.py --fuzz 75
    python3 scripts/compile_tatbestand.py --emit-pack-lean packs/bgb/bgb_p01.pack.json /tmp/check.lean
    python3 scripts/compile_tatbestand.py --emit-clusters packs/bgb/bgb_p01.pack.json --out-root .
    python3 scripts/compile_tatbestand.py --verify-clusters packs/bgb/bgb_p01.pack.json --out-root .
"""
from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import random
import re
import subprocess
import sys
import tempfile
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from audit_tatbestand_semantic import eval_spec_python, validate_ast_structure  # noqa: E402
from verify_tatbestand import INT_KINDS, VERDICT_LEAN, generate_vectors, run_kernel  # noqa: E402
from xml_pins import ensure_xml, load_pins  # noqa: E402

FORBIDDEN_LEAN_RX = re.compile(r"\b(sorry|Float|axiom|admit|native_decide)\b")
LEAN_KEYWORDS = frozenset({
    "end", "match", "in", "do", "let", "with", "if", "then", "else", "true", "false",
    "type", "class", "where", "by", "at", "def", "theorem", "lemma", "example",
    "structure", "inductive", "namespace", "open", "import", "fun", "return", "have",
    "show", "from", "rec", "mut", "partial", "unsafe", "noncomputable", "private", "protected",
})

DOMAIN_DEFAULT_BY_LAW = {
    "bgb": "civil_commercial", "hgb": "civil_commercial", "gmbhg": "civil_commercial",
    "aktg": "civil_commercial", "inso": "civil_commercial", "umwg_1995": "civil_commercial",
    "famfg": "procedure_courts", "zpo": "procedure_courts", "vwgo": "procedure_courts",
    "sgg": "procedure_courts", "fgo": "procedure_courts", "arbgg": "procedure_courts", "gvg": "procedure_courts",
    "estg": "tax_fiscal", "kstg_1977": "tax_fiscal", "ustg_1980": "tax_fiscal",
    "ao_1977": "tax_fiscal", "gewstg": "tax_fiscal", "erbstg_1974": "tax_fiscal",
    "stgb": "criminal_misdemeanor", "stpo": "criminal_misdemeanor", "owig_1968": "criminal_misdemeanor", "jgg": "criminal_misdemeanor",
    "sgb_2": "social_labor", "sgb_5": "social_labor", "sgb_6": "social_labor",
    "betrvg": "social_labor", "kschg": "social_labor", "arbzg": "social_labor", "tzbfg": "social_labor", "milog": "social_labor",
    "vwvfg": "constitutional_state", "gg": "constitutional_state",
    "gwb": "banking_markets_econ", "kwg": "banking_markets_econ", "wphg": "banking_markets_econ",
    "ifsg": "transport_health_misc", "stvg": "transport_health_misc",
}


def to_pascal(s: str) -> str:
    parts = [p for p in re.split(r"[^A-Za-z0-9]+", s) if p]
    res = "".join(p[:1].upper() + p[1:] for p in parts)
    if not res or res[0].isdigit():
        res = "N" + res
    return res


def to_lean_ident(s: str) -> str:
    parts = [p for p in re.split(r"[^A-Za-z0-9]+", s) if p]
    if not parts:
        return "vField"
    out = parts[0].lower() + "".join(p[:1].upper() + p[1:] for p in parts[1:])
    if out[0].isdigit() or out in LEAN_KEYWORDS:
        out = "v_" + out
    return out


def lean_int_lit(v: int) -> str:
    return f"({v} : Int)" if v >= 0 else f"(({v}) : Int)"


def lean_val(el: dict[str, Any], v: Any) -> str:
    if el["kind"] == "BOOL":
        return "true" if v else "false"
    return lean_int_lit(int(v))


def int_expr_to_lean(expr: Any, field_ref: dict[str, str]) -> str:
    k, a = next(iter(expr.items()))
    if k == "var":
        return field_ref[a]
    if k == "int":
        return lean_int_lit(int(a))
    if k in ("add", "sub", "mul"):
        op = {"add": "+", "sub": "-", "mul": "*"}[k]
        return f"({int_expr_to_lean(a[0], field_ref)} {op} {int_expr_to_lean(a[1], field_ref)})"
    raise ValueError(f"unknown int operator '{k}'")


def bool_expr_to_lean(expr: Any, field_ref: dict[str, str]) -> str:
    if isinstance(expr, bool):
        return "true" if expr else "false"
    k, a = next(iter(expr.items()))
    if k == "var":
        return field_ref[a]
    if k == "not":
        return f"(!({bool_expr_to_lean(a, field_ref)}))"
    if k in ("all", "any"):
        op = " && " if k == "all" else " || "
        return "(" + op.join(f"({bool_expr_to_lean(x, field_ref)})" for x in a) + ")"
    if k in ("lt", "le", "eq", "ne", "ge", "gt"):
        sym = {"lt": "<", "le": "≤", "eq": "=", "ne": "≠", "ge": "≥", "gt": ">"}[k]
        lhs = int_expr_to_lean(a[0], field_ref)
        rhs = int_expr_to_lean(a[1], field_ref)
        return f"(decide ({lhs} {sym} {rhs}))"
    raise ValueError(f"unknown bool operator '{k}'")


def find_witnesses(spec: dict[str, Any], vectors: list[dict[str, Any]]) -> dict[str, Any]:
    elems = spec["elements"]
    evaluated = [(v, eval_spec_python(spec, v)) for v in vectors]
    holds_vec = next((v for v, out in evaluated if out == "Holds"), None)
    neg_vec = next((v for v, out in evaluated if out == "Negated"), None)
    silent_vec = next((v for v, out in evaluated if out == "Silent"), None)
    if holds_vec is None or neg_vec is None:
        raise ValueError("cannot find both Holds and Negated witnesses in boundary sweep")

    # Find minimal 1-element boundary transition between Holds and Negated
    b_holds, b_neg = None, None
    best_dist = None
    vec_lookup = {tuple(v[el["id"]] for el in elems): out for v, out in evaluated}
    for i, el in enumerate(elems):
        eid = el["id"]
        dom = sorted({v[eid] for v in vectors})
        for v, out in evaluated:
            if out != "Holds":
                continue
            for alt in dom:
                if alt == v[eid]:
                    continue
                v2 = dict(v)
                v2[eid] = alt
                out2 = vec_lookup.get(tuple(v2[x["id"]] for x in elems)) or eval_spec_python(spec, v2)
                if out2 == "Negated":
                    dist = 0 if el["kind"] == "BOOL" else abs(int(v[eid]) - int(alt))
                    if best_dist is None or dist < best_dist:
                        best_dist = dist
                        b_holds, b_neg = v, v2
    if b_holds is None:
        b_holds, b_neg = holds_vec, neg_vec

    # Also build up to 12 diverse mirror cases (Holds, Negated, Silent + single-element flips)
    cases: list[tuple[str, str, dict[str, Any]]] = [
        ("C1-HOLDS", "Holds", b_holds),
        ("C2-NEGATED-BOUNDARY", "Negated", b_neg),
    ]
    if silent_vec is not None:
        cases.append(("C3-SILENT", "Silent", silent_vec))
    # Try flipping each element from b_holds to diversify cases up to >= 6
    seen_inputs = {tuple(c[2][e["id"]] for e in elems) for c in cases}
    idx = 4
    for el in elems:
        eid = el["id"]
        dom = sorted({v[eid] for v in vectors})
        for alt in dom:
            if alt == b_holds[eid]:
                continue
            cand = dict(b_holds)
            cand[eid] = alt
            key = tuple(cand[e["id"]] for e in elems)
            if key in seen_inputs:
                continue
            seen_inputs.add(key)
            cases.append((f"C{idx}-FLIP-{eid.upper()}", eval_spec_python(spec, cand), cand))
            idx += 1
            if len(cases) >= 8:
                break
        if len(cases) >= 8:
            break
    # Top up from remaining vectors if needed to guarantee >= 6 cases
    for v, out in evaluated:
        if len(cases) >= 6:
            break
        key = tuple(v[e["id"]] for e in elems)
        if key not in seen_inputs:
            seen_inputs.add(key)
            cases.append((f"C{len(cases) + 1}-{out.upper()}", out, v))

    return {
        "holds": holds_vec,
        "negated": neg_vec,
        "silent": silent_vec,
        "boundary_holds": b_holds,
        "boundary_negated": b_neg,
        "mirror_cases": cases,
    }


def render_norm_lean_block(
    *,
    namespace: str,
    spec: dict[str, Any],
    header_comment: str,
    vectors_and_verdicts: list[tuple[dict[str, Any], str]] | None = None,
    export_only: bool = False,
) -> str:
    validate_ast_structure(spec)
    elems = spec["elements"]
    vectors = [v for v, _ in vectors_and_verdicts] if vectors_and_verdicts else generate_vectors(spec)
    w = find_witnesses(spec, vectors)

    field_names = {el["id"]: to_lean_ident(el["id"]) for el in elems}
    field_ref = {el["id"]: f"f.{field_names[el['id']]}" for el in elems}
    param_names = {el["id"]: f"p_{field_names[el['id']]}" for el in elems}
    param_ref = {el["id"]: param_names[el["id"]] for el in elems}

    trig_expr = spec.get("trigger")
    trig_f_lean = bool_expr_to_lean(trig_expr, field_ref) if trig_expr is not None else "true"
    cond_f_lean = bool_expr_to_lean(spec["holds"], field_ref)
    trig_p_lean = bool_expr_to_lean(trig_expr, param_ref) if trig_expr is not None else "true"
    cond_p_lean = bool_expr_to_lean(spec["holds"], param_ref)

    params_sig = " ".join(
        f"({param_names[el['id']]} : {'Bool' if el['kind'] == 'BOOL' else 'Int'})" for el in elems
    )

    if export_only:
        h_args = " ".join(lean_val(el, w["holds"][el["id"]]) for el in elems)
        n_args = " ".join(lean_val(el, w["negated"][el["id"]]) for el in elems)
        lines = [
            "import NormVM.DeonticCore",
            "",
            f"-- Public verified interface: {header_comment}",
            "-- Research artifact. Provides no legal or tax advice.",
            "",
            f"namespace {namespace}",
            "",
            "open NormVM.DeonticCore",
            "",
            f"def evalVerdict {params_sig} : StatutoryVerdict :=",
            f"  if {trig_p_lean} then",
            f"    (if {cond_p_lean} then StatutoryVerdict.holds else StatutoryVerdict.negated)",
            "  else StatutoryVerdict.silent",
            "",
            f"theorem export_holds_witness : evalVerdict {h_args} = StatutoryVerdict.holds := by",
            "  decide",
            "",
            f"theorem export_negated_witness : evalVerdict {n_args} = StatutoryVerdict.negated := by",
            "  decide",
            "",
        ]
        if w["silent"] is not None:
            s_args = " ".join(lean_val(el, w["silent"][el["id"]]) for el in elems)
            lines += [
                f"theorem export_silent_witness : evalVerdict {s_args} = StatutoryVerdict.silent := by",
                "  decide",
                "",
            ]
        lines.append(f"end {namespace}")
        out = "\n".join(lines) + "\n"
        assert not FORBIDDEN_LEAN_RX.search(out), f"forbidden token in generated Lean {namespace}"
        return out

    def struct_lit(vec: dict[str, Any]) -> str:
        fields = ", ".join(f"{field_names[el['id']]} := {lean_val(el, vec[el['id']])}" for el in elems)
        return "{ " + fields + " }"

    lines = [
        f"-- {header_comment}",
        "-- Research artifact (NormVM canonical compiler). Provides no legal or tax advice.",
        f"namespace {namespace}",
        "open NormVM.DeonticCore",
        "",
        "structure Facts where",
    ]
    for el in elems:
        ty = "Bool" if el["kind"] == "BOOL" else "Int"
        lines.append(f"  {field_names[el['id']]} : {ty}")
    lines += [
        "  deriving DecidableEq, Repr",
        "",
        "def trig (f : Facts) : Bool :=",
        f"  {trig_f_lean}",
        "",
        "def cond (f : Facts) : Bool :=",
        f"  {cond_f_lean}",
        "",
        "def verdict (f : Facts) : StatutoryVerdict :=",
        "  if trig f then",
        "    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)",
        "  else StatutoryVerdict.silent",
        "",
        f"def evalVerdict {params_sig} : StatutoryVerdict :=",
        "  verdict { " + ", ".join(f"{field_names[el['id']]} := {param_names[el['id']]}" for el in elems) + " }",
        "",
        f"def factsHolds : Facts := {struct_lit(w['holds'])}",
        f"def factsNegated : Facts := {struct_lit(w['negated'])}",
        f"def factsBoundaryHolds : Facts := {struct_lit(w['boundary_holds'])}",
        f"def factsBoundaryNegated : Facts := {struct_lit(w['boundary_negated'])}",
        "",
        "theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := by",
        "  decide",
        "",
        "theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := by",
        "  decide",
        "",
    ]
    if w["silent"] is not None:
        lines += [
            f"def factsSilent : Facts := {struct_lit(w['silent'])}",
            "",
            "theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by",
            "  decide",
            "",
        ]
    lines += [
        "theorem boundary_witness :",
        "    verdict factsBoundaryHolds = StatutoryVerdict.holds ∧",
        "    verdict factsBoundaryNegated = StatutoryVerdict.negated := by",
        "  decide",
        "",
        "theorem holds_iff (f : Facts) :",
        "    verdict f = StatutoryVerdict.holds ↔ trig f = true ∧ cond f = true := by",
        "  unfold verdict",
        "  cases trig f <;> cases cond f <;> simp",
        "",
        "theorem negated_iff (f : Facts) :",
        "    verdict f = StatutoryVerdict.negated ↔ trig f = true ∧ cond f = false := by",
        "  unfold verdict",
        "  cases trig f <;> cases cond f <;> simp",
        "",
        "theorem silent_iff (f : Facts) :",
        "    verdict f = StatutoryVerdict.silent ↔ trig f = false := by",
        "  unfold verdict",
        "  cases trig f <;> cases cond f <;> simp",
        "",
    ]
    if vectors_and_verdicts:
        lines.append("-- Rust <-> Lean kernel equivalence examples")
        for vec, verd in vectors_and_verdicts:
            args = " ".join(lean_val(el, vec[el["id"]]) for el in elems)
            lines.append(
                f"example : evalVerdict {args} = NormVM.DeonticCore.StatutoryVerdict.{VERDICT_LEAN[verd]} := by decide"
            )
        lines.append("")
    lines.append(f"end {namespace}")
    out = "\n".join(lines) + "\n"
    assert not FORBIDDEN_LEAN_RX.search(out), f"forbidden token in generated Lean {namespace}"
    return out


def emit_pack_lean(
    pack: dict[str, Any],
    out_lean: pathlib.Path,
    verdicts_by_unit: dict[str, list[tuple[dict[str, Any], str]]] | None = None,
) -> pathlib.Path:
    law = pack["law_slug"]
    law_ns = to_pascal(law)
    chunks = ["import NormVM.DeonticCore", ""]
    for item in pack["norms"]:
        uid = item["unit_slug"]
        ns = f"NormVM.Pack.{law_ns}.{to_pascal(uid)}"
        spec = {"elements": item["elements"], "trigger": item.get("trigger"), "holds": item["holds"]}
        vlist = (verdicts_by_unit or {}).get(uid)
        chunks.append(
            render_norm_lean_block(
                namespace=ns,
                spec=spec,
                header_comment=item["citation"],
                vectors_and_verdicts=vlist,
                export_only=False,
            )
        )
    out_lean.parent.mkdir(parents=True, exist_ok=True)
    text = "\n".join(chunks)
    assert not FORBIDDEN_LEAN_RX.search(text), "forbidden Lean token in pack Lean output"
    out_lean.write_text(text, encoding="utf-8")
    return out_lean


def render_cluster_files(
    pack: dict[str, Any],
    item: dict[str, Any],
    xml_bytes: bytes,
) -> dict[str, str]:
    """Deterministically materialize all 7 files of clusters/<law>/<unit>/ from one pack item."""
    law = pack["law_slug"]
    uid = item["unit_slug"]
    cluster_id = f"{law}_{uid}"
    ns_base = f"NormVM.Clusters.{to_pascal(law)}{to_pascal(uid)}"
    sha = pack["xml_sha256"]
    pinned_commit = pack["pinned_commit"]
    bs, be = int(item["byte_start"]), int(item["byte_end"])
    xml_slice = xml_bytes[bs:be].decode("utf-8", errors="strict")

    spec = {"elements": item["elements"], "trigger": item.get("trigger"), "holds": item["holds"]}
    vectors = generate_vectors(spec)
    w = find_witnesses(spec, vectors)

    domain_id = pack.get("domain_id") or DOMAIN_DEFAULT_BY_LAW.get(law, "civil_commercial")
    calc_inputs = []
    tb_elements = []
    for el in item["elements"]:
        ci: dict[str, Any] = {
            "name": el["id"],
            "unit_kind": el["kind"],
            "label_en": el["label_en"],
            "label_de": el["label_de"],
        }
        te: dict[str, Any] = {
            "id": el["id"],
            "kind": el["kind"],
            "label_de": el["label_de"],
            "label_en": el["label_en"],
            "xml_anchor": el["xml_anchor"],
            "epistemic": el["epistemic"],
        }
        if el.get("fallgruppe_hint"):
            te["fallgruppe_hint"] = el["fallgruppe_hint"]
        if el["kind"] != "BOOL":
            ci["min"] = int(el["min"])
            ci["max"] = int(el["max"])
            te["min"] = int(el["min"])
            te["max"] = int(el["max"])
            ci["default"] = int(w["holds"][el["id"]])
        else:
            ci["default"] = bool(w["holds"][el["id"]])
        calc_inputs.append(ci)
        tb_elements.append(te)

    tatbestand_obj: dict[str, Any] = {
        "protocol": "normvm.tatbestand.v1",
        "lean_verdict_fn": f"{ns_base}.Export.evalVerdict",
        "lean_file": "export.lean",
        "elements": tb_elements,
        "holds": item["holds"],
    }
    if item.get("trigger") is not None:
        tatbestand_obj["trigger"] = item["trigger"]

    manifest: dict[str, Any] = {
        "schema_version": "1.0.0",
        "cluster_id": cluster_id,
        "law_slug": law,
        "sinneinheit_slug": uid,
        "statutory_citation": item["citation"],
        "jurisdiction": "Bund",
        "domain_id": domain_id,
        "xml_sha256": sha,
        "pinned_commit": pinned_commit,
        "units_policy": "EUR_CENTS_AND_ISO8601_ONLY",
        "verdict_type": "StatutoryVerdict",
        "verdict_states": ["Silent", "Holds", "Negated"],
        "status": "verified-auto",
        "verdict_outcome": "emerald",
        "contributor_handle": pack["contributor_handle"],
        "agent_badge": pack["agent_badge"],
        "seats": [{"party_id": s["party_id"], "path": f"seats/{s['party_id']}.json"} for s in item["seats"]],
        "rdg_banner_required": True,
        "ui_calculator": {
            "title_en": item["citation"],
            "title_de": item["citation"],
            "cli_tool": "eval_tatbestand_v1",
            "output_verdict": "StatutoryVerdict",
            "showcase_anchor": "#" + re.sub(r"[^a-z0-9_-]+", "-", uid)[:40].strip("-"),
            "inputs": calc_inputs,
        },
        "tatbestand": tatbestand_obj,
    }
    if item.get("fork_ids"):
        manifest["fork_ids"] = item["fork_ids"]

    files: dict[str, str] = {
        "manifest.json": json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        "core.lean": "import NormVM.DeonticCore\n\n" + render_norm_lean_block(
            namespace=ns_base, spec=spec, header_comment=item["citation"], export_only=False
        ),
        "export.lean": render_norm_lean_block(
            namespace=f"{ns_base}.Export", spec=spec, header_comment=item["citation"], export_only=True
        ),
    }

    for s in item["seats"]:
        pid = s["party_id"]
        fmaps = []
        for el in item["elements"]:
            q = s["questions"][el["id"]]
            fmaps.append({
                "seat_field": f"{pid}_{el['id']}",
                "core_field": el["id"],
                "unit_kind": el["kind"],
                "@desc_de": q["de"],
                "@desc_en": q["en"],
            })
        seat_doc = {
            "schema_version": "1.0.0",
            "cluster_id": cluster_id,
            "party_id": pid,
            "party_label_de": s["role_de"],
            "party_label_en": s["role_en"],
            "cli_tool": "eval_tatbestand_v1",
            "rdg_notice_ref": "NormCore/rdg_banner.json",
            "field_mappings": fmaps,
        }
        files[f"seats/{pid}.json"] = json.dumps(seat_doc, ensure_ascii=False, indent=2) + "\n"

    mc_list = item.get("mirror_cases") or [
        {"id": f"{cluster_id.upper()}-{cid}", "expected_verdict": out, "input": vec}
        for cid, out, vec in w["mirror_cases"]
    ]
    files["tests/mirror_cases.json"] = json.dumps(
        {"schema_version": "1.0.0", "cluster_id": cluster_id, "cli_tool": "eval_tatbestand_v1", "cases": mc_list},
        ensure_ascii=False, indent=2,
    ) + "\n"

    scope = item["scope"]
    rows = "\n".join(
        f"| `{el['id']}` | `{el['kind']}` | `{el['epistemic']}` | {el['xml_anchor']} |"
        for el in item["elements"]
    )
    lit = (
        f"# {item['citation']}\n\n"
        "> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB).\n\n"
        "## Verbatim source (byte-exact, pinned)\n\n"
        f"<!-- @ref({law}, {item['enbez']}, {bs}, {be}, {sha}) -->\n"
        f"```xml-slice\n{xml_slice}\n```\n\n"
        f"## Scope & Tatbestand\n\n"
        f"- Mode: `{scope['mode']}` (Absätze: `{scope['covered_absaetze']}`, Polarity: `{scope.get('verdict_polarity', 'positive_consequence')}`)\n"
        f"- Legal consequence: {scope['consequence_de']}\n\n"
        "| Element | Kind | Epistemic | Verbatim XML anchor |\n|---|---|---|---|\n"
        f"{rows}\n\n"
        "> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung). Verbatim statutory slice quoted under § 5 UrhG.\n"
    )
    files["literate.norm.md"] = lit
    return files


def _random_spec(rng: random.Random, idx: int) -> dict[str, Any]:
    """Generate a valid randomized tatbestand spec covering all unit kinds & AST ops."""
    all_kinds = ["BOOL", "EUR_CENTS", "BPS", "DAYS", "MONTHS", "YEARS", "COUNT", "ISO_DATE", "ENUM"]
    n_elems = rng.randint(2, 6)
    elems: list[dict[str, Any]] = [{"id": "trig_flag", "kind": "BOOL", "label_de": "Auslöser", "label_en": "Trigger"}]
    int_ids: list[str] = []
    bool_ids: list[str] = ["trig_flag"]
    for j in range(1, n_elems):
        kind = all_kinds[0] if j == 1 and rng.random() < 0.4 else rng.choice(all_kinds)
        eid = f"f_{j}"
        if kind == "BOOL":
            elems.append({"id": eid, "kind": "BOOL", "label_de": f"Feld {j}", "label_en": f"Field {j}"})
            bool_ids.append(eid)
        else:
            lo = rng.choice([-50, 0, 1])
            hi = lo + rng.randint(20, 500)
            elems.append({"id": eid, "kind": kind, "min": lo, "max": hi, "label_de": f"Wert {j}", "label_en": f"Value {j}"})
            int_ids.append(eid)

    def mk_int(depth: int) -> Any:
        if depth >= 2 or not int_ids or rng.random() < 0.55:
            return {"var": rng.choice(int_ids)} if rng.random() < 0.6 else {"int": rng.randint(-15, 250)}
        op = rng.choice(["add", "sub", "mul"])
        if op == "mul":
            return {"mul": [{"var": rng.choice(int_ids)}, {"int": rng.choice([2, 3, 4, 10])}]}
        return {op: [mk_int(depth + 1), {"int": rng.randint(-10, 40)}]}

    def mk_bool(depth: int) -> Any:
        choices = ["var", "not"] + (["cmp"] if int_ids else []) + (["all", "any"] if depth < 2 else [])
        pick = rng.choice(choices)
        if pick == "var":
            return {"var": rng.choice(bool_ids)}
        if pick == "not":
            return {"not": mk_bool(depth + 1)}
        if pick == "cmp":
            op = rng.choice(["lt", "le", "eq", "ne", "ge", "gt"])
            lhs = {"var": rng.choice(int_ids)}
            rhs = mk_int(depth + 1)
            return {op: [lhs, rhs]}
        return {pick: [mk_bool(depth + 1) for _ in range(rng.randint(2, 3))]}

    holds_parts = [mk_bool(0) for _ in range(rng.randint(1, 3))]
    holds = holds_parts[0] if len(holds_parts) == 1 else {"all": holds_parts}
    return {
        "protocol": "normvm.tatbestand.v1",
        "lean_verdict_fn": f"NormVM.Fuzz.Spec{idx}.evalVerdict",
        "lean_file": "export.lean",
        "elements": elems,
        "trigger": {"var": "trig_flag"} if rng.random() < 0.8 else None,
        "holds": holds,
    }


def fuzz_test(count: int, cli_bin: pathlib.Path, lean_dir: pathlib.Path) -> int:
    rng = random.Random(20261211 + count)
    specs = [_random_spec(rng, i) for i in range(count)]
    # Add two deterministic stress specs: COUNT cross-multiplication & negative bounds
    specs[0] = {
        "protocol": "normvm.tatbestand.v1", "lean_verdict_fn": "NormVM.Fuzz.Spec0.evalVerdict", "lean_file": "export.lean",
        "elements": [
            {"id": "req", "kind": "BOOL", "label_de": "Antrag", "label_en": "Request"},
            {"id": "yes_votes", "kind": "COUNT", "min": 0, "max": 200, "label_de": "Ja", "label_en": "Yes"},
            {"id": "total_votes", "kind": "COUNT", "min": 1, "max": 200, "label_de": "Gesamt", "label_en": "Total"},
            {"id": "months_wait", "kind": "MONTHS", "min": 0, "max": 36, "label_de": "Monate", "label_en": "Months"},
            {"id": "years_max", "kind": "YEARS", "min": 1, "max": 10, "label_de": "Jahre", "label_en": "Years"},
        ],
        "trigger": {"var": "req"},
        "holds": {"all": [
            {"var": "req"},
            {"ge": [{"mul": [{"int": 4}, {"var": "yes_votes"}]}, {"mul": [{"int": 3}, {"var": "total_votes"}]}]},
            {"ge": [{"var": "months_wait"}, {"int": 3}]},
            {"le": [{"var": "years_max"}, {"int": 5}]},
        ]},
    }

    lean_chunks = ["import NormVM.DeonticCore", ""]
    total_vecs = 0
    for i, sp in enumerate(specs):
        vecs = generate_vectors(sp, cap=32, seed=1000 + i)
        res = run_kernel(cli_bin, sp, vecs)
        verds = [r["statutory_verdict"] for r in res]
        total_vecs += len(vecs)
        try:
            # Ensure holds and negated are both present before witness emission; fall back safely for random tautologies
            _ = find_witnesses(sp, vecs)
            lean_chunks.append(render_norm_lean_block(
                namespace=f"NormVM.Fuzz.Spec{i}",
                spec=sp,
                header_comment=f"Fuzz spec {i}",
                vectors_and_verdicts=list(zip(vecs, verds)),
                export_only=False,
            ))
        except ValueError:
            # Random AST may happen to be tautological/contradictory; still test Lean equivalence directly
            elems = sp["elements"]
            fmap = {e["id"]: to_lean_ident(e["id"]) for e in elems}
            pref = {e["id"]: f"p_{fmap[e['id']]}" for e in elems}
            psig = " ".join(f"({pref[e['id']]} : {'Bool' if e['kind'] == 'BOOL' else 'Int'})" for e in elems)
            trig_l = bool_expr_to_lean(sp["trigger"], pref) if sp.get("trigger") is not None else "true"
            cond_l = bool_expr_to_lean(sp["holds"], pref)
            block = [
                f"namespace NormVM.Fuzz.Spec{i}",
                "open NormVM.DeonticCore",
                f"def evalVerdict {psig} : StatutoryVerdict := if {trig_l} then (if {cond_l} then .holds else .negated) else .silent",
            ]
            for vec, verd in zip(vecs, verds):
                args = " ".join(lean_val(el, vec[el["id"]]) for el in elems)
                block.append(f"example : evalVerdict {args} = StatutoryVerdict.{VERDICT_LEAN[verd]} := by decide")
            block.append(f"end NormVM.Fuzz.Spec{i}\n")
            lean_chunks.append("\n".join(block))

    code = "\n".join(lean_chunks)
    assert not FORBIDDEN_LEAN_RX.search(code), "forbidden token in fuzz Lean"
    with tempfile.NamedTemporaryFile("w", suffix=".lean", dir=lean_dir, delete=False, encoding="utf-8") as fh:
        fh.write(code)
        tmp = pathlib.Path(fh.name)
    try:
        proc = subprocess.run(["lake", "env", "lean", tmp.name], cwd=lean_dir, capture_output=True, text=True)
        if proc.returncode != 0:
            raise AssertionError("Fuzz Lean compile failed:\n" + "\n".join((proc.stdout + proc.stderr).splitlines()[:30]))
    finally:
        tmp.unlink(missing_ok=True)
    print(json.dumps({"status": "COMPILE_TATBESTAND_FUZZ_PASS", "specs": len(specs), "vectors": total_vecs}))
    return 0


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--fuzz", type=int, default=0, help="Run N randomized specs against Rust + Lean")
    ap.add_argument("--emit-pack-lean", nargs=2, metavar=("PACK_JSON", "OUT_LEAN"))
    ap.add_argument("--emit-clusters", type=pathlib.Path, help="Materialize 7-file cluster folders from pack")
    ap.add_argument("--verify-clusters", type=pathlib.Path, help="Verify materialized cluster folders match pack byte-for-byte")
    ap.add_argument("--out-root", type=pathlib.Path, default=ROOT)
    ap.add_argument("--cli-bin", type=pathlib.Path, default=ROOT / "crates" / "target" / "release" / "normvm-cli")
    ap.add_argument("--lean-dir", type=pathlib.Path, default=ROOT / "lean")
    args = ap.parse_args(argv)

    if args.fuzz:
        return fuzz_test(args.fuzz, args.cli_bin, args.lean_dir)

    if args.emit_pack_lean:
        pack = json.loads(pathlib.Path(args.emit_pack_lean[0]).read_text(encoding="utf-8"))
        out = emit_pack_lean(pack, pathlib.Path(args.emit_pack_lean[1]))
        print(f"EMIT_PACK_LEAN_OK {out}")
        return 0

    if args.emit_clusters or args.verify_clusters:
        pack_path = args.emit_clusters or args.verify_clusters
        pack = json.loads(pack_path.read_text(encoding="utf-8"))
        xml_path = ensure_xml(pack["law_slug"], pack["xml_sha256"])
        if xml_path is None:
            raise RuntimeError(f"failed to fetch pinned XML for {pack['law_slug']}")
        xml_bytes = xml_path.read_bytes()
        assert hashlib.sha256(xml_bytes).hexdigest() == pack["xml_sha256"]
        count = 0
        for item in pack["norms"]:
            cdir = args.out_root / "clusters" / pack["law_slug"] / item["unit_slug"]
            rendered = render_cluster_files(pack, item, xml_bytes)
            for rel, content in rendered.items():
                dest = cdir / rel
                if args.verify_clusters:
                    assert dest.is_file(), f"missing materialized file {dest}"
                    assert dest.read_text(encoding="utf-8") == content, f"drift in materialized file {dest}"
                else:
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    dest.write_text(content, encoding="utf-8")
            count += 1
        mode = "VERIFY_CLUSTERS_PASS" if args.verify_clusters else "EMIT_CLUSTERS_OK"
        print(f"{mode} norms={count} law={pack['law_slug']}")
        return 0

    ap.print_help()
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
