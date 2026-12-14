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
import concurrent.futures
import hashlib
import json
import os
import pathlib
import random
import re
import signal
import subprocess
import sys
import tempfile
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from audit_tatbestand_semantic import (  # noqa: E402
    eval_int_python,
    eval_spec_python,
    supervaluate_penumbra_python,
    validate_ast_structure,
)
from verify_tatbestand import INT_KINDS, VERDICT_LEAN, generate_vectors, run_kernel  # noqa: E402
from xml_pins import ensure_xml, jurisdiction_for, load_pins  # noqa: E402

FORBIDDEN_LEAN_RX = re.compile(
    r"(?:#(?:eval|check|reduce|print)\b|"
    r"\b(?:sorry|Float|axiom|admit|native_decide|sorryAx|"
    r"IO|unsafe|extern|implemented_by|macro|elab|syntax|"
    r"ofReduceBool|ofReduceNat)\b)"
)
SINGLE_LINE_CONTROL_RX = re.compile(r"[\x00-\x1f\x7f-\x9f\u2028\u2029]")
LEAN_KEYWORDS = frozenset({
    "end", "match", "nomatch", "in", "do", "let", "with", "if", "then", "else",
    "true", "false", "type", "Type", "Prop", "Sort", "class", "where", "by", "at",
    "def", "theorem", "lemma", "example", "structure", "inductive", "coinductive",
    "namespace", "open", "import", "export", "section", "variable", "variables",
    "universe", "universes", "axiom", "opaque", "abbrev", "instance", "mutual",
    "local", "scoped", "attribute", "deriving", "extends", "notation", "prefix",
    "postfix", "infix", "infixl", "infixr", "macro", "macro_rules", "elab",
    "elab_rules", "syntax", "set_option", "calc", "fun", "forall", "exists",
    "return", "have", "show", "from", "rec", "mut", "partial", "unsafe",
    "noncomputable", "private", "protected", "for", "unless", "until", "while",
    "repeat", "matches", "seal", "unseal", "termination_by", "decreasing_by",
    "partial_fixpoint", "initialize", "builtin_initialize", "register_simp_attr",
    "declare_syntax_cat", "try", "catch",
    "finally", "break", "continue", "yield", "sorry", "admit", "extern",
    "implemented_by", "sorryAx", "native_decide", "Float", "IO",
    "mk", "recOn", "casesOn", "noConfusion", "trig", "cond", "verdict", "evalVerdict",
})


def sanitize_single_line_comment(text: str, *, field_name: str = "header_comment") -> str:
    """Validate that a comment/heading string is single-line without control characters."""
    if not isinstance(text, str):
        raise ValueError(f"{field_name} must be a string")
    if SINGLE_LINE_CONTROL_RX.search(text):
        raise ValueError(
            f"{field_name} must be a single-line string without line breaks or control characters: {text!r}"
        )
    return text

PACK_LEAN_HELPERS = """import NormVM.DeonticCore
import NormVM.TatbestandV2
import NormVM.HortyPrecedent
set_option linter.unusedVariables false
open NormVM.DeonticCore
open NormVM.TatbestandV2
open NormVM.HortyPrecedent

private def iEq (x y : Int) : Bool := match x, y with
  | .ofNat a, .ofNat b => Nat.beq a b
  | .negSucc a, .negSucc b => Nat.beq a b
  | _, _ => false

private def iNe (x y : Int) : Bool := !(iEq x y)

private def iLe (x y : Int) : Bool := match x, y with
  | .ofNat a, .ofNat b => Nat.ble a b
  | .negSucc _, .ofNat _ => true
  | .ofNat _, .negSucc _ => false
  | .negSucc a, .negSucc b => Nat.ble b a

private def iLt (x y : Int) : Bool := match x, y with
  | .ofNat a, .ofNat b => Nat.ble (Nat.succ a) b
  | .negSucc _, .ofNat _ => true
  | .ofNat _, .negSucc _ => false
  | .negSucc a, .negSucc b => Nat.ble (Nat.succ b) a

private def iGe (x y : Int) : Bool := iLe y x
private def iGt (x y : Int) : Bool := iLt y x

private def iNeg : Int → Bool
  | .negSucc _ => true
  | .ofNat _ => false

private def iDivFloor (a b : Int) : Int :=
  if iEq b 0 then 0 else Int.ediv a b

private def iDivHalfUp (a b : Int) : Int :=
  let da := Int.natAbs b
  if Nat.beq da 0 then 0
  else
    let na := Int.natAbs a
    let q0 := na / da
    let r := na % da
    let mag : Nat := if Nat.ble da (2 * r) then q0 + 1 else q0
    let neg : Bool := iNeg a != iNeg b
    if neg then -Int.ofNat mag else Int.ofNat mag

private def iMin (a b : Int) : Int := if iLe a b then a else b
private def iMax (a b : Int) : Int := if iLe a b then b else a

private def svEq : StatutoryVerdict → StatutoryVerdict → Bool
  | .holds, .holds => true
  | .negated, .negated => true
  | .silent, .silent => true
  | _, _ => false

private def bNot : Bool → Bool
  | true => false
  | false => true

private def bAnd : Bool → Bool → Bool
  | true, true => true
  | _, _ => false

private def bOr : Bool → Bool → Bool
  | false, false => false
  | _, _ => true

private def c16 (a1 a2 a3 a4 a5 a6 a7 a8 a9 a10 a11 a12 a13 a14 a15 a16 : Bool) : Bool :=
  a1 && a2 && a3 && a4 && a5 && a6 && a7 && a8 && a9 && a10 && a11 && a12 && a13 && a14 && a15 && a16

private theorem gen_holds_iff (t c : Bool) :
    (if t then (if c then StatutoryVerdict.holds else StatutoryVerdict.negated) else StatutoryVerdict.silent) = StatutoryVerdict.holds ↔
    t = true ∧ c = true := by
  cases t <;> cases c <;> simp

private theorem gen_negated_iff (t c : Bool) :
    (if t then (if c then StatutoryVerdict.holds else StatutoryVerdict.negated) else StatutoryVerdict.silent) = StatutoryVerdict.negated ↔
    t = true ∧ c = false := by
  cases t <;> cases c <;> simp

private theorem gen_silent_iff (t c : Bool) :
    (if t then (if c then StatutoryVerdict.holds else StatutoryVerdict.negated) else StatutoryVerdict.silent) = StatutoryVerdict.silent ↔
    t = false := by
  cases t <;> cases c <;> simp

private def H := StatutoryVerdict.holds
private def N := StatutoryVerdict.negated
private def S := StatutoryVerdict.silent
"""

_LEAN_ENV_CACHE: dict[str, tuple[str, str]] = {}


def resolve_lean_env(lean_dir: pathlib.Path) -> tuple[str, str]:
    key = str(lean_dir.resolve())
    cached = _LEAN_ENV_CACHE.get(key)
    if cached is not None:
        return cached
    proc = subprocess.run(
        ["lake", "env", "sh", "-c", 'which lean; printf "%s" "$LEAN_PATH"'],
        cwd=lean_dir,
        capture_output=True,
        text=True,
        check=True,
    )
    lines = proc.stdout.splitlines()
    if len(lines) < 2:
        raise RuntimeError(f"unexpected lake env output: {proc.stdout!r}")
    res = (lines[0].strip(), lines[1].strip())
    _LEAN_ENV_CACHE[key] = res
    return res


def run_lean_sources(sources: list[str], lean_dir: pathlib.Path, label: str = "pack", timeout: int = 120) -> None:
    if not sources:
        return
    lean_bin, lean_path = resolve_lean_env(lean_dir)
    lean_env = dict(os.environ)
    lean_env["LEAN_PATH"] = lean_path

    def _run_one(code: str) -> tuple[int, str]:
        with tempfile.NamedTemporaryFile("w", suffix=".lean", dir=lean_dir, delete=False, encoding="utf-8") as fh:
            fh.write(code)
            tmp = pathlib.Path(fh.name)
        try:
            proc = subprocess.Popen(
                [lean_bin, tmp.name],
                cwd=lean_dir,
                env=lean_env,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
                start_new_session=True,
            )
            try:
                out, err = proc.communicate(timeout=timeout)
            except BaseException:
                try:
                    os.killpg(proc.pid, signal.SIGKILL)
                except ProcessLookupError:
                    pass
                proc.wait()
                raise
            return proc.returncode, (out + err).strip()
        finally:
            tmp.unlink(missing_ok=True)

    workers = min(len(sources), max(1, os.cpu_count() or 2))
    if workers == 1:
        rc, msg = _run_one(sources[0])
        if rc != 0:
            raise AssertionError(f"{label}: batched Lean check failed:\n  " + "\n  ".join(msg.splitlines()[:30]))
        return

    with concurrent.futures.ThreadPoolExecutor(max_workers=workers) as ex:
        results = list(ex.map(_run_one, sources))
    for rc, msg in results:
        if rc != 0:
            raise AssertionError(f"{label}: batched Lean check failed:\n  " + "\n  ".join(msg.splitlines()[:30]))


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
    if not res or res[0].isdigit() or res in {"Float", "IO", "Prop", "Type", "Sort", "Int", "Nat", "Bool", "Facts"}:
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


def lean_int_lit_fast(v: int) -> str:
    return f"(Int.ofNat (nat_lit {v}))" if v >= 0 else f"(Int.negSucc (nat_lit {-v - 1}))"


def lean_val(el: dict[str, Any], v: Any, *, fast: bool = False) -> str:
    if el["kind"] == "BOOL":
        return "true" if v else "false"
    iv = int(v)
    return lean_int_lit_fast(iv) if fast else lean_int_lit(iv)


def int_expr_to_lean(expr: Any, field_ref: dict[str, str], *, fast: bool = False) -> str:
    k, a = next(iter(expr.items()))
    if k == "var":
        return field_ref[a]
    if k == "int":
        iv = int(a)
        return lean_int_lit_fast(iv) if fast else lean_int_lit(iv)
    if k in ("add", "sub", "mul"):
        op = {"add": "+", "sub": "-", "mul": "*"}[k]
        return f"({int_expr_to_lean(a[0], field_ref, fast=fast)} {op} {int_expr_to_lean(a[1], field_ref, fast=fast)})"
    if k in ("div_floor", "div_half_up", "min", "max"):
        fn = {"div_floor": "iDivFloor", "div_half_up": "iDivHalfUp", "min": "iMin", "max": "iMax"}[k]
        if not fast and k in ("min", "max"):
            fn = k
        elif not fast and k == "div_floor":
            lhs = int_expr_to_lean(a[0], field_ref, fast=False)
            rhs = int_expr_to_lean(a[1], field_ref, fast=False)
            return f"(if {rhs} = 0 then 0 else Int.ediv {lhs} {rhs})"
        return f"({fn} {int_expr_to_lean(a[0], field_ref, fast=fast)} {int_expr_to_lean(a[1], field_ref, fast=fast)})"
    raise ValueError(f"unknown int operator '{k}'")


def bool_expr_to_lean(expr: Any, field_ref: dict[str, str], *, fast_cmp: bool = False) -> str:
    if isinstance(expr, bool):
        return "true" if expr else "false"
    k, a = next(iter(expr.items()))
    if k == "var":
        return field_ref[a]
    if k == "not":
        inner = bool_expr_to_lean(a, field_ref, fast_cmp=fast_cmp)
        return f"(bNot {inner})" if fast_cmp else f"(!({inner}))"
    if k in ("all", "any"):
        if fast_cmp:
            if not a:
                return "true" if k == "all" else "false"
            fn = "bAnd" if k == "all" else "bOr"
            cur = bool_expr_to_lean(a[0], field_ref, fast_cmp=True)
            for x in a[1:]:
                cur = f"({fn} {cur} {bool_expr_to_lean(x, field_ref, fast_cmp=True)})"
            return cur
        op = " && " if k == "all" else " || "
        return "(" + op.join(f"({bool_expr_to_lean(x, field_ref, fast_cmp=fast_cmp)})" for x in a) + ")"
    if k in ("lt", "le", "eq", "ne", "ge", "gt"):
        lhs = int_expr_to_lean(a[0], field_ref, fast=fast_cmp)
        rhs = int_expr_to_lean(a[1], field_ref, fast=fast_cmp)
        if fast_cmp:
            fn = {"lt": "iLt", "le": "iLe", "eq": "iEq", "ne": "iNe", "ge": "iGe", "gt": "iGt"}[k]
            return f"({fn} {lhs} {rhs})"
        sym = {"lt": "<", "le": "≤", "eq": "=", "ne": "≠", "ge": "≥", "gt": ">"}[k]
        return f"(decide ({lhs} {sym} {rhs}))"
    raise ValueError(f"unknown bool operator '{k}'")


_V2_INT_CTOR = {
    "add": "add",
    "sub": "sub",
    "mul": "mul",
    "div_floor": "divFloor",
    "div_half_up": "divHalfUp",
    "min": "min",
    "max": "max",
}
_V2_CMP_CTOR = {"lt": "lt", "le": "le", "eq": "eq", "ne": "ne", "ge": "ge", "gt": "gt"}


def _int_expr_to_v2_lean(expr: Any, int_idx: dict[str, int]) -> str:
    k, a = next(iter(expr.items()))
    if k == "var":
        return f"(IntExprV2.var (nat_lit {int_idx[a]}))"
    if k == "int":
        return f"(IntExprV2.const {lean_int_lit_fast(int(a))})"
    ctor = _V2_INT_CTOR[k]
    return f"(IntExprV2.{ctor} {_int_expr_to_v2_lean(a[0], int_idx)} {_int_expr_to_v2_lean(a[1], int_idx)})"


def _bool_expr_to_v2_lean(expr: Any, bool_idx: dict[str, int], int_idx: dict[str, int]) -> str:
    if isinstance(expr, bool):
        return f"(BoolExprV2.const {'true' if expr else 'false'})"
    k, a = next(iter(expr.items()))
    if k == "var":
        return f"(BoolExprV2.var (nat_lit {bool_idx[a]}))"
    if k == "not":
        return f"(BoolExprV2.not {_bool_expr_to_v2_lean(a, bool_idx, int_idx)})"
    if k in ("all", "any"):
        items = ", ".join(_bool_expr_to_v2_lean(x, bool_idx, int_idx) for x in a)
        return f"(BoolExprV2.{k} [{items}])"
    if k in _V2_CMP_CTOR:
        return f"(BoolExprV2.cmp CmpOp.{_V2_CMP_CTOR[k]} {_int_expr_to_v2_lean(a[0], int_idx)} {_int_expr_to_v2_lean(a[1], int_idx)})"
    raise ValueError(f"unknown bool operator '{k}'")


def find_witnesses(
    spec: dict[str, Any],
    vectors: list[dict[str, Any]],
    *,
    verdicts: list[str] | None = None,
) -> dict[str, Any]:
    elems = spec["elements"]
    if verdicts is not None and len(verdicts) == len(vectors):
        evaluated = list(zip(vectors, verdicts))
    else:
        evaluated = [(v, eval_spec_python(spec, v)) for v in vectors]
    holds_vec = next((v for v, out in evaluated if out == "Holds"), None)
    neg_vec = next((v for v, out in evaluated if out == "Negated"), None)
    silent_vec = next((v for v, out in evaluated if out == "Silent"), None)
    if holds_vec is None or neg_vec is None:
        raise ValueError("cannot find both Holds and Negated witnesses in boundary sweep")

    # Find minimal 1-element boundary transition between Holds and Negated
    b_holds, b_neg = None, None
    best_dist = None
    eids = [e["id"] for e in elems]
    idx_by_eid = {eid: idx for idx, eid in enumerate(eids)}
    vec_lookup = {tuple(v[eid] for eid in eids): out for v, out in evaluated}
    ordered_elems = [e for e in elems if e["kind"] == "BOOL"] + [e for e in elems if e["kind"] != "BOOL"]
    holds_rows = [(v, tuple(v[eid] for eid in eids)) for v, out in evaluated if out == "Holds"]
    for el in ordered_elems:
        if best_dist == 0:
            break
        eid = el["id"]
        is_bool = el["kind"] == "BOOL"
        orig_pos = idx_by_eid[eid]
        dom = sorted({v[eid] for v in vectors})
        for v, key_t in holds_rows:
            if best_dist == 0:
                break
            cur_val = v[eid]
            for alt in dom:
                if alt == cur_val:
                    continue
                dist = 0 if is_bool else abs(int(cur_val) - int(alt))
                if best_dist is not None and dist >= best_dist:
                    continue
                key_list = list(key_t)
                key_list[orig_pos] = alt
                out2 = vec_lookup.get(tuple(key_list))
                v2: dict[str, Any] | None = None
                if out2 is None:
                    v2 = dict(v)
                    v2[eid] = alt
                    out2 = eval_spec_python(spec, v2)
                if out2 == "Negated":
                    if v2 is None:
                        v2 = dict(v)
                        v2[eid] = alt
                    best_dist = dist
                    b_holds, b_neg = v, v2
                    if best_dist == 0:
                        break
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
            out_c = vec_lookup.get(key) or eval_spec_python(spec, cand)
            cases.append((f"C{idx}-FLIP-{eid.upper()}", out_c, cand))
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
    fast_pack: bool = False,
    v2_checks: dict[str, Any] | None = None,
) -> str:
    validate_ast_structure(spec)
    safe_header = sanitize_single_line_comment(header_comment, field_name="header_comment")
    elems = spec["elements"]
    t3_struct = spec.get("tier3_structure")
    atyp_id = (
        str(t3_struct["atypik_ventil_id"])
        if isinstance(t3_struct, dict)
        and t3_struct.get("mode") == "atypik_ventil"
        and t3_struct.get("atypik_ventil_id")
        else None
    )
    if vectors_and_verdicts:
        vectors = [v for v, _ in vectors_and_verdicts]
        verdicts = [vd for _, vd in vectors_and_verdicts]
    else:
        vectors = generate_vectors(spec)
        verdicts = (
            [("Silent" if v.get(atyp_id) else eval_spec_python(spec, v)) for v in vectors]
            if atyp_id
            else None
        )
    w = find_witnesses(spec, vectors, verdicts=verdicts)

    field_names: dict[str, str] = {}
    used_fnames: set[str] = set()
    for el in elems:
        cand = to_lean_ident(el["id"])
        if cand in used_fnames:
            sfx = 2
            while f"{cand}_{sfx}" in used_fnames:
                sfx += 1
            cand = f"{cand}_{sfx}"
        used_fnames.add(cand)
        field_names[el["id"]] = cand
    field_ref = {el["id"]: f"f.{field_names[el['id']]}" for el in elems}
    param_names = {el["id"]: f"p_{field_names[el['id']]}" for el in elems}
    param_ref = {el["id"]: param_names[el['id']] for el in elems}

    trig_expr = spec.get("trigger")
    trig_f_lean = bool_expr_to_lean(trig_expr, field_ref, fast_cmp=fast_pack) if trig_expr is not None else "true"
    cond_f_lean = bool_expr_to_lean(spec["holds"], field_ref, fast_cmp=fast_pack)
    trig_p_lean = bool_expr_to_lean(trig_expr, param_ref, fast_cmp=fast_pack) if trig_expr is not None else "true"
    cond_p_lean = bool_expr_to_lean(spec["holds"], param_ref, fast_cmp=fast_pack)
    if atyp_id:
        if fast_pack:
            nf = f"(bNot {field_ref[atyp_id]})"
            np = f"(bNot {param_ref[atyp_id]})"
            trig_f_lean = f"(bAnd {nf} {trig_f_lean})" if trig_expr is not None else nf
            trig_p_lean = f"(bAnd {np} {trig_p_lean})" if trig_expr is not None else np
        else:
            trig_f_lean = f"((!({field_ref[atyp_id]})) && ({trig_f_lean}))" if trig_expr is not None else f"(!({field_ref[atyp_id]}))"
            trig_p_lean = f"((!({param_ref[atyp_id]})) && ({trig_p_lean}))" if trig_expr is not None else f"(!({param_ref[atyp_id]}))"

    params_sig = " ".join(
        f"({param_names[el['id']]} : {'Bool' if el['kind'] == 'BOOL' else 'Int'})" for el in elems
    )

    if export_only:
        h_args = " ".join(lean_val(el, w["holds"][el["id"]]) for el in elems)
        n_args = " ".join(lean_val(el, w["negated"][el["id"]]) for el in elems)
        lines = [
            "import NormVM.DeonticCore",
            "",
            f"-- Public verified interface: {safe_header}",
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

    if fast_pack:
        def mk_lit(vec: dict[str, Any]) -> str:
            return "(Facts.mk " + " ".join(lean_val(el, vec[el["id"]], fast=True) for el in elems) + ")"

        lines = [
            f"-- {safe_header}",
            f"namespace {namespace}",
            "structure Facts where",
        ]
        for el in elems:
            lines.append(f"  {field_names[el['id']]} : {'Bool' if el['kind'] == 'BOOL' else 'Int'}")
        lines += [
            f"def trig (f : Facts) : Bool := {trig_f_lean}",
            f"def cond (f : Facts) : Bool := {cond_f_lean}",
            "def verdict (f : Facts) : StatutoryVerdict :=",
            "  if trig f then (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated) else StatutoryVerdict.silent",
            f"def evalVerdict {params_sig} : StatutoryVerdict :=",
            f"  if {trig_p_lean} then (if {cond_p_lean} then StatutoryVerdict.holds else StatutoryVerdict.negated) else StatutoryVerdict.silent",
        ]
        rems = spec.get("remedies") or []
        for rem in rems:
            r_ident = to_lean_ident(rem["id"])
            lines.append(
                f"def remedy_{r_ident} (f : Facts) : Int := {int_expr_to_lean(rem['when_holds'], field_ref, fast=True)}"
            )
            if rem.get("when_negated") is not None:
                lines.append(
                    f"def remedy_{r_ident}_neg (f : Facts) : Int := {int_expr_to_lean(rem['when_negated'], field_ref, fast=True)}"
                )
        lines += [
            f"def factsHolds : Facts := {mk_lit(w['holds'])}",
            f"def factsNegated : Facts := {mk_lit(w['negated'])}",
            f"def factsBoundaryHolds : Facts := {mk_lit(w['boundary_holds'])}",
            f"def factsBoundaryNegated : Facts := {mk_lit(w['boundary_negated'])}",
            "theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := rfl",
            "theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := rfl",
        ]
        if w["silent"] is not None:
            lines += [
                f"def factsSilent : Facts := {mk_lit(w['silent'])}",
                "theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := rfl",
            ]
        lines += [
            "theorem boundary_witness : verdict factsBoundaryHolds = StatutoryVerdict.holds ∧ verdict factsBoundaryNegated = StatutoryVerdict.negated := ⟨rfl, rfl⟩",
            "theorem holds_iff (f : Facts) : verdict f = StatutoryVerdict.holds ↔ trig f = true ∧ cond f = true := gen_holds_iff (trig f) (cond f)",
            "theorem negated_iff (f : Facts) : verdict f = StatutoryVerdict.negated ↔ trig f = true ∧ cond f = false := gen_negated_iff (trig f) (cond f)",
            "theorem silent_iff (f : Facts) : verdict f = StatutoryVerdict.silent ↔ trig f = false := gen_silent_iff (trig f) (cond f)",
        ]
        if vectors_and_verdicts:
            bool_els = [el for el in elems if el["kind"] == "BOOL"]
            int_els = [el for el in elems if el["kind"] != "BOOL"]
            nonneg_ids = {
                el["id"] for el in int_els
                if el.get("min") is not None and int(el["min"]) >= 0
                and all(int(vec[el["id"]]) >= 0 for vec, _ in vectors_and_verdicts)
            }
            ck_sig_parts = (["(bm : Nat)"] if bool_els else []) + [
                f"({param_names[el['id']]} : {'Nat' if el['id'] in nonneg_ids else 'Int'})" for el in int_els
            ] + ["(e : StatutoryVerdict)"]
            b_map = {
                el["id"]: f"(Nat.beq (Nat.land bm (nat_lit {1 << bi})) (nat_lit {1 << bi}))"
                for bi, el in enumerate(bool_els)
            }
            fwd_args = []
            for el in elems:
                if el["kind"] == "BOOL":
                    fwd_args.append(b_map[el["id"]])
                elif el["id"] in nonneg_ids:
                    fwd_args.append(f"(Int.ofNat {param_names[el['id']]})")
                else:
                    fwd_args.append(param_names[el["id"]])
            lines.append(
                f"private def ck {' '.join(ck_sig_parts)} : Bool := svEq (evalVerdict {' '.join(fwd_args)}) e"
            )
            vtag = {"Holds": "H", "Negated": "N", "Silent": "S"}
            bool_idx = [(1 << bi, el["id"]) for bi, el in enumerate(bool_els)]
            for ci in range(0, len(vectors_and_verdicts), 16):
                sub = vectors_and_verdicts[ci : ci + 16]
                cks: list[str] = []
                for vec, verd in sub:
                    parts: list[str] = []
                    if bool_idx:
                        bm = 0
                        for bit, bid in bool_idx:
                            if vec[bid]:
                                bm |= bit
                        parts.append(f"(nat_lit {bm})")
                    for el in int_els:
                        iv = int(vec[el["id"]])
                        if el["id"] in nonneg_ids:
                            parts.append(f"(nat_lit {iv})")
                        else:
                            parts.append(lean_int_lit_fast(iv))
                    parts.append(vtag[verd])
                    cks.append(f"(ck {' '.join(parts)})")
                if len(sub) == 16:
                    lines.append(f"theorem vectors_equiv_{ci // 16} : c16 {' '.join(cks)} = true := rfl")
                else:
                    lines.append(f"theorem vectors_equiv_{ci // 16} : ({' && '.join(cks)}) = true := rfl")

        # RT-03: Lean rfl theorems proving remedy arithmetic matches Rust/spec
        if rems:
            rem_checks_in = (v2_checks or {}).get("remedy_checks") or {}
            eval_pairs = (
                vectors_and_verdicts
                if vectors_and_verdicts
                else [(v, ("Silent" if (atyp_id and v.get(atyp_id)) else eval_spec_python(spec, v))) for v in vectors]
            )
            for r_idx, rem in enumerate(rems):
                rid = rem["id"]
                r_ident = to_lean_ident(rid)
                terms: list[str] = []
                rows = rem_checks_in.get(rid)
                if rows is None:
                    rows = []
                    seen_r: set[tuple] = set()
                    holds_cands = [w["holds"], w["boundary_holds"]] + [v for v, vd in eval_pairs if vd == "Holds"]
                    for hv in holds_cands:
                        hk = tuple(hv[el["id"]] for el in elems)
                        if hk in seen_r:
                            continue
                        seen_r.add(hk)
                        try:
                            exp_h = eval_int_python(rem["when_holds"], hv)
                            rows.append(("when_holds", hv, exp_h))
                        except Exception:
                            continue
                        if len(rows) >= 6:
                            break
                    if rem.get("when_negated") is not None:
                        neg_cands = [w["negated"], w["boundary_negated"]] + [v for v, vd in eval_pairs if vd == "Negated"]
                        neg_added = 0
                        for nv in neg_cands:
                            nk = tuple(nv[el["id"]] for el in elems)
                            if ("neg", nk) in seen_r:
                                continue
                            seen_r.add(("neg", nk))
                            try:
                                exp_n = eval_int_python(rem["when_negated"], nv)
                                rows.append(("when_negated", nv, exp_n))
                                neg_added += 1
                            except Exception:
                                continue
                            if neg_added >= 4:
                                break
                for kind_r, rvec, exp_val in rows[:12]:
                    fn_r = f"remedy_{r_ident}_neg" if kind_r == "when_negated" else f"remedy_{r_ident}"
                    terms.append(f"(iEq ({fn_r} {mk_lit(rvec)}) {lean_int_lit_fast(int(exp_val))})")
                if terms:
                    lines.append(f"theorem remedy_{r_ident}_equiv : ({' && '.join(terms)}) = true := rfl")

        # RT-03 / RT-05: Lean NormVM.TatbestandV2 supervaluation (K <= 8), penumbra remedy & atypik_ventil theorems
        pen_els_all = [el for el in elems if el["kind"] == "BOOL" and el.get("epistemic") == "tier2_penumbra"]
        pen_els = [el for el in pen_els_all if el["id"] != atyp_id]
        pen_ids = [el["id"] for el in pen_els]
        pen_checks = (v2_checks or {}).get("penumbra_checks")
        if pen_checks is None and 1 <= len(pen_els) <= 8:
            synth_pen: list[tuple[dict[str, Any], list[str]]] = []
            for base_v in (w["holds"], w["negated"]):
                if atyp_id and base_v.get(atyp_id):
                    continue
                sv_in = {el["id"]: ("penumbra" if el["id"] in pen_ids else base_v[el["id"]]) for el in elems}
                try:
                    sv_set = supervaluate_penumbra_python(spec, sv_in, pen_ids)
                except Exception:
                    continue
                ordered = [vd for vd in ("Holds", "Negated", "Silent") if vd in sv_set]
                if ordered:
                    synth_pen.append((sv_in, ordered))
            pen_checks = synth_pen

        need_v2_defs = bool(atyp_id or (pen_checks and 1 <= len(pen_els) <= 8))
        if need_v2_defs:
            bool_els_v2 = [el for el in elems if el["kind"] == "BOOL"]
            int_els_v2 = [el for el in elems if el["kind"] != "BOOL"]
            b_idx_v2 = {el["id"]: bi for bi, el in enumerate(bool_els_v2)}
            i_idx_v2 = {el["id"]: ii for ii, el in enumerate(int_els_v2)}
            if trig_expr is None:
                v2_trig_str = "none"
            else:
                v2_trig_str = f"some {_bool_expr_to_v2_lean(trig_expr, b_idx_v2, i_idx_v2)}"
            atyp_opt_str = f"(some (nat_lit {b_idx_v2[atyp_id]}))" if atyp_id else "none"
            v2_holds_str = _bool_expr_to_v2_lean(spec["holds"], b_idx_v2, i_idx_v2)
            lines.append(f"def v2Trig? : Option BoolExprV2 := {v2_trig_str}")
            lines.append(f"def v2Holds : BoolExprV2 := {v2_holds_str}")

            def _v2_env_args(sv_map: dict[str, Any]) -> tuple[str, str]:
                bvals = ", ".join(
                    "KleeneVal.penumbra" if sv_map[el["id"]] == "penumbra"
                    else ("KleeneVal.coreTrue" if sv_map[el["id"]] else "KleeneVal.coreFalse")
                    for el in bool_els_v2
                )
                if int_els_v2:
                    arms = " ".join(
                        f"| {ii} => {lean_int_lit_fast(int(sv_map[el['id']]))}"
                        for ii, el in enumerate(int_els_v2)
                    )
                    fint = f"(fun idx => match idx with {arms} | _ => 0)"
                else:
                    fint = "(fun _ => 0)"
                return bvals, fint

            if pen_checks and 1 <= len(pen_els) <= 8:
                max_pen_thms = 2 if len(pen_els) >= 7 else 3
                kept_pen: list[tuple[int, dict[str, Any], list[str]]] = []
                for sv_in, exp_env in pen_checks:
                    if atyp_id and sv_in.get(atyp_id) is not False:
                        continue
                    pi = len(kept_pen)
                    if pi >= max_pen_thms:
                        break
                    kept_pen.append((pi, sv_in, exp_env))
                    bvals_str, fint_str = _v2_env_args(sv_in)
                    exp_list_str = "[" + ", ".join(f"StatutoryVerdict.{VERDICT_LEAN[vd]}" for vd in exp_env) + "]"
                    lines.append(
                        f"theorem v2_penumbra_envelope_{pi} : evalTatbestandV2 v2Trig? v2Holds {atyp_opt_str} [{bvals_str}] {fint_str} = {exp_list_str} := rfl"
                    )

                if rems:
                    pen_rem_checks = (v2_checks or {}).get("penumbra_remedy_checks")
                    if pen_rem_checks is None:
                        import itertools
                        pen_rem_checks = []
                        for pi, sv_in, _ in kept_pen[:2]:
                            vals_by_r: list[list[int]] = [[] for _ in rems]
                            for bits in itertools.product((False, True), repeat=len(pen_ids)):
                                v_c = dict(sv_in)
                                if atyp_id:
                                    v_c[atyp_id] = False
                                for pid_k, bval in zip(pen_ids, bits):
                                    v_c[pid_k] = bval
                                vd_c = eval_spec_python(spec, v_c)
                                for r_i, rem in enumerate(rems):
                                    if vd_c == "Holds":
                                        vals_by_r[r_i].append(eval_int_python(rem["when_holds"], v_c))
                                    elif vd_c == "Negated" and rem.get("when_negated") is not None:
                                        vals_by_r[r_i].append(eval_int_python(rem["when_negated"], v_c))
                                    else:
                                        vals_by_r[r_i].append(0)
                            for r_i, rem in enumerate(rems):
                                pen_rem_checks.append((pi, rem["id"], sv_in, min(vals_by_r[r_i]), max(vals_by_r[r_i])))
                    emitted_rem_cnt: dict[str, int] = {}
                    rem_by_id = {rem["id"]: rem for rem in rems}
                    for pi, rid, sv_in, exp_lo, exp_hi in pen_rem_checks:
                        rem = rem_by_id.get(rid)
                        if rem is None or emitted_rem_cnt.get(rid, 0) >= 2:
                            continue
                        emitted_rem_cnt[rid] = emitted_rem_cnt.get(rid, 0) + 1
                        r_ident = to_lean_ident(rid)
                        bvals_str, fint_str = _v2_env_args(sv_in)
                        wh_v2 = _int_expr_to_v2_lean(rem["when_holds"], i_idx_v2)
                        if rem.get("when_negated") is not None:
                            wn_v2 = _int_expr_to_v2_lean(rem["when_negated"], i_idx_v2)
                            wn_arm = f"evalIntV2 {fint_str} {wn_v2}"
                        else:
                            wn_arm = "(0 : Int)"
                        lines.append(
                            f"theorem v2_penumbra_remedy_{r_ident}_{pi} : "
                            f"(let env := evalTatbestandV2 v2Trig? v2Holds {atyp_opt_str} [{bvals_str}] {fint_str}; "
                            f"let vals := env.map (fun v => match v with | StatutoryVerdict.holds => evalIntV2 {fint_str} {wh_v2} | StatutoryVerdict.negated => {wn_arm} | StatutoryVerdict.silent => (0 : Int)); "
                            f"match vals with | [] => ((0 : Int), (0 : Int)) | x :: xs => (xs.foldl min x, xs.foldl max x)) = "
                            f"(({lean_int_lit_fast(int(exp_lo))} : Int), ({lean_int_lit_fast(int(exp_hi))} : Int)) := rfl"
                        )

            if atyp_id:
                base_atyp = {
                    el["id"]: (False if el["id"] == atyp_id else w["holds"][el["id"]])
                    for el in elems
                }
                base_true = dict(base_atyp)
                base_true[atyp_id] = True
                base_pen = dict(base_atyp)
                base_pen[atyp_id] = "penumbra"
                bvals_true, fint_base = _v2_env_args(base_true)
                bvals_pen, _ = _v2_env_args(base_pen)
                bvals_false, _ = _v2_env_args(base_atyp)
                lines.append(
                    f"theorem v2_atypik_ventil_check : "
                    f"evalTatbestandV2 v2Trig? v2Holds {atyp_opt_str} [{bvals_true}] {fint_base} = [StatutoryVerdict.silent] ∧ "
                    f"evalTatbestandV2 v2Trig? v2Holds {atyp_opt_str} [{bvals_pen}] {fint_base} = [StatutoryVerdict.silent] ∧ "
                    f"evalTatbestandV2 v2Trig? v2Holds {atyp_opt_str} [{bvals_false}] {fint_base} = [StatutoryVerdict.holds] := ⟨rfl, rfl, rfl⟩"
                )

        # RT-03: Lean rfl equivalence checks for rosenberg_burden & horty_precedent/alexy_balancing
        if isinstance(t3_struct, dict) and t3_struct.get("mode") == "rosenberg_burden" and isinstance(t3_struct.get("rosenberg"), dict):
            rb = t3_struct["rosenberg"]
            c_id, p_id, r_id = str(rb["claim"]), str(rb["presumption"]), str(rb["rebuttal"])
            ros_rows = (v2_checks or {}).get("rosenberg_checks")
            if not ros_rows:
                ros_rows = []
                for vec in (w["holds"], w["negated"]):
                    vc, vp, vr = bool(vec.get(c_id)), bool(vec.get(p_id)), bool(vec.get(r_id))
                    exp_r = "Negated" if vr else ("Holds" if (vp or vc) else "Negated")
                    ros_rows.append((vc, vp, vr, exp_r))
            ros_terms = []
            for vc, vp, vr, exp_r in ros_rows[:4]:
                kc = "KleeneVal.coreTrue" if vc else "KleeneVal.coreFalse"
                kp = "KleeneVal.coreTrue" if vp else "KleeneVal.coreFalse"
                kr = "KleeneVal.coreTrue" if vr else "KleeneVal.coreFalse"
                ros_terms.append(f"(evalRosenbergV2 {kc} {kp} {kr} == StatutoryVerdict.{VERDICT_LEAN[exp_r]})")
            if ros_terms:
                lines.append(f"theorem v2_rosenberg_equiv : ({' && '.join(ros_terms)}) = true := rfl")

        if isinstance(t3_struct, dict) and t3_struct.get("mode") in ("horty_precedent", "alexy_balancing"):
            if isinstance(t3_struct.get("horty"), dict):
                hk = t3_struct["horty"]
                h_cases = list(hk.get("cases") or [])
                h_pros = [(str(x["element_id"]), int(x["bit"])) for x in (hk.get("pro_factors") or [])]
                h_cons = [(str(x["element_id"]), int(x["bit"])) for x in (hk.get("con_factors") or [])]
            else:
                bool_ids = {e["id"] for e in elems if e.get("kind") == "BOOL"}
                pro_ids = [str(eid) for eid in (t3_struct.get("pro_factors") or []) if eid in bool_ids]
                con_ids = [str(eid) for eid in (t3_struct.get("con_factors") or []) if eid in bool_ids]
                h_cases = []
                if pro_ids and len(pro_ids) < 30:
                    h_cases.append({"case_id": 1, "pro_mask": (1 << len(pro_ids)) - 1, "con_mask": 0, "verdict": 0})
                if con_ids and len(con_ids) < 30:
                    h_cases.append({"case_id": 2, "pro_mask": 0, "con_mask": (1 << len(con_ids)) - 1, "verdict": 1})
                h_pros = [(eid, i) for i, eid in enumerate(pro_ids)]
                h_cons = [(eid, i) for i, eid in enumerate(con_ids)]
            if h_cases and all(0 <= bit < 30 for _, bit in h_pros + h_cons):
                horty_rows = (v2_checks or {}).get("horty_checks")
                if not horty_rows:
                    horty_rows = []
                    for vec in (w["holds"], w["negated"]):
                        pm = 0
                        cm = 0
                        for eid, bit in h_pros:
                            if vec.get(eid) is True:
                                pm |= (1 << bit)
                        for eid, bit in h_cons:
                            if vec.get(eid) is True:
                                cm |= (1 << bit)
                        sc = sum(
                            1 for c in h_cases
                            if int(c["verdict"]) == 0
                            and (int(c["pro_mask"]) & pm) == int(c["pro_mask"])
                            and (cm & int(c["con_mask"])) == cm
                        )
                        lc = sum(
                            1 for c in h_cases
                            if int(c["verdict"]) == 1
                            and (pm & int(c["pro_mask"])) == pm
                            and (int(c["con_mask"]) & cm) == int(c["con_mask"])
                        )
                        cls_h = 0 if (sc > 0 and lc == 0) else (1 if (sc == 0 and lc > 0) else (2 if (sc > 0 and lc > 0) else 3))
                        horty_rows.append((pm, cm, cls_h))
                cases_lean = "[ " + ", ".join(
                    f"{{ caseId := {int(c['case_id'])}, proMask := {int(c['pro_mask'])}, conMask := {int(c['con_mask'])}, verdict := PrecedentVerdict.{'safe' if int(c['verdict']) == 0 else 'liable'} }}"
                    for c in h_cases
                ) + " ]"
                horty_terms = [
                    f"((evalHortyQuery {cases_lean} (nat_lit {int(pm)}) (nat_lit {int(cm)})).classification.toInt == ({int(exp_cls)} : Int))"
                    for pm, cm, exp_cls in horty_rows[:4]
                ]
                if horty_terms:
                    lines.append(f"theorem v2_horty_equiv : ({' && '.join(horty_terms)}) = true := rfl")

        lines.append(f"end {namespace}")
        out = "\n".join(lines) + "\n"
        assert not FORBIDDEN_LEAN_RX.search(out), f"forbidden token in generated Lean {namespace}"
        return out

    def struct_lit(vec: dict[str, Any]) -> str:
        fields = ", ".join(f"{field_names[el['id']]} := {lean_val(el, vec[el['id']])}" for el in elems)
        return "{ " + fields + " }"

    lines = [
        f"-- {safe_header}",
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


def render_pack_lean_shards(
    pack_items: list[tuple[str, dict[str, Any], list[tuple[dict[str, Any], str]] | None]],
    *,
    num_shards: int = 1,
    v2_checks_by_key: dict[tuple[str, str], dict[str, Any]] | None = None,
) -> list[str]:
    """Render `(law_slug, item, vlist)` norms across `num_shards` load-balanced Lean sources."""
    if not pack_items:
        return []
    n_shards = max(1, min(num_shards, len(pack_items)))
    # Render each norm block, then balance across shards by vector count
    rendered: list[tuple[int, str]] = []
    for law, item, vlist in pack_items:
        uid = item["unit_slug"]
        ns = f"NormVM.Pack.{to_pascal(law)}.{to_pascal(uid)}"
        spec: dict[str, Any] = {"elements": item["elements"], "trigger": item.get("trigger"), "holds": item["holds"]}
        if item.get("remedies"):
            spec["remedies"] = item["remedies"]
        if item.get("tier3_structure"):
            spec["tier3_structure"] = item["tier3_structure"]
        v2c = (v2_checks_by_key or {}).get((law, uid))
        block = render_norm_lean_block(
            namespace=ns,
            spec=spec,
            header_comment=item["citation"],
            vectors_and_verdicts=vlist,
            export_only=False,
            fast_pack=True,
            v2_checks=v2c,
        )
        rendered.append((len(vlist) if vlist else 1, block))

    if n_shards == 1:
        text = PACK_LEAN_HELPERS + "\n" + "\n".join(blk for _, blk in rendered)
        assert not FORBIDDEN_LEAN_RX.search(text), "forbidden Lean token in pack Lean output"
        return [text]

    rendered.sort(key=lambda x: x[0], reverse=True)
    buckets: list[list[str]] = [[] for _ in range(n_shards)]
    loads = [0] * n_shards
    for weight, blk in rendered:
        bi = min(range(n_shards), key=lambda idx: loads[idx])
        buckets[bi].append(blk)
        loads[bi] += weight
    out_sources: list[str] = []
    for b in buckets:
        if not b:
            continue
        text = PACK_LEAN_HELPERS + "\n" + "\n".join(b)
        assert not FORBIDDEN_LEAN_RX.search(text), "forbidden Lean token in pack Lean output"
        out_sources.append(text)
    return out_sources


def emit_pack_lean(
    pack: dict[str, Any],
    out_lean: pathlib.Path,
    verdicts_by_unit: dict[str, list[tuple[dict[str, Any], str]]] | None = None,
    v2_checks_by_key: dict[tuple[str, str], dict[str, Any]] | None = None,
) -> pathlib.Path:
    law = pack["law_slug"]
    items = [
        (law, item, (verdicts_by_unit or {}).get(item["unit_slug"]))
        for item in pack["norms"]
    ]
    text = render_pack_lean_shards(items, num_shards=1, v2_checks_by_key=v2_checks_by_key)[0]
    out_lean.parent.mkdir(parents=True, exist_ok=True)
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
    safe_citation = sanitize_single_line_comment(item["citation"], field_name="citation")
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
        "statutory_citation": safe_citation,
        "jurisdiction": jurisdiction_for(law),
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
            "title_en": safe_citation,
            "title_de": safe_citation,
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
            namespace=ns_base, spec=spec, header_comment=safe_citation, export_only=False
        ),
        "export.lean": render_norm_lean_block(
            namespace=f"{ns_base}.Export", spec=spec, header_comment=safe_citation, export_only=True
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
        f"# {safe_citation}\n\n"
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
        elif kind == "ISO_DATE":
            lo = rng.choice([20000101, 20200101, 20240101])
            hi = rng.choice([20261231, 20301231, 20351231])
            elems.append({"id": eid, "kind": kind, "min": lo, "max": hi, "label_de": f"Wert {j}", "label_en": f"Value {j}"})
            int_ids.append(eid)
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

    lean_chunks = [PACK_LEAN_HELPERS, ""]
    total_vecs = 0
    for i, sp in enumerate(specs):
        vecs = generate_vectors(sp, cap=32, seed=1000 + i)
        res = run_kernel(cli_bin, sp, vecs)
        verds = [r["statutory_verdict"] for r in res]
        total_vecs += len(vecs)
        try:
            # Ensure holds and negated are both present before witness emission; fall back safely for random tautologies
            _ = find_witnesses(sp, vecs, verdicts=verds)
            lean_chunks.append(render_norm_lean_block(
                namespace=f"NormVM.Fuzz.Spec{i}",
                spec=sp,
                header_comment=f"Fuzz spec {i}",
                vectors_and_verdicts=list(zip(vecs, verds)),
                export_only=False,
                fast_pack=True,
            ))
        except ValueError:
            # Random AST may happen to be tautological/contradictory; still test Lean equivalence directly
            elems = sp["elements"]
            fmap = {e["id"]: to_lean_ident(e["id"]) for e in elems}
            pref = {e["id"]: f"p_{fmap[e['id']]}" for e in elems}
            psig = " ".join(f"({pref[e['id']]} : {'Bool' if e['kind'] == 'BOOL' else 'Int'})" for e in elems)
            trig_l = bool_expr_to_lean(sp["trigger"], pref, fast_cmp=True) if sp.get("trigger") is not None else "true"
            cond_l = bool_expr_to_lean(sp["holds"], pref, fast_cmp=True)
            vtag = {"Holds": "H", "Negated": "N", "Silent": "S"}
            block = [
                f"namespace NormVM.Fuzz.Spec{i}",
                f"def evalVerdict {psig} : StatutoryVerdict := if {trig_l} then (if {cond_l} then H else N) else S",
            ]
            vlist = list(zip(vecs, verds))
            for ci in range(0, len(vlist), 16):
                sub = vlist[ci : ci + 16]
                cks = [
                    f"(svEq (evalVerdict {' '.join(lean_val(el, vec[el['id']], fast=True) for el in elems)}) {vtag[verd]})"
                    for vec, verd in sub
                ]
                if len(sub) == 16:
                    block.append(f"theorem v_{ci // 16} : c16 {' '.join(cks)} = true := rfl")
                else:
                    block.append(f"theorem v_{ci // 16} : ({' && '.join(cks)}) = true := rfl")
            block.append(f"end NormVM.Fuzz.Spec{i}\n")
            lean_chunks.append("\n".join(block))

    v2_spec = {
        "protocol": "normvm.tatbestand.v2",
        "elements": [
            {"id": "claim_ok", "kind": "BOOL", "min": None, "max": None},
            {"id": "num", "kind": "EUR_CENTS", "min": -50, "max": 50},
            {"id": "den", "kind": "COUNT", "min": -10, "max": 10},
        ],
        "trigger": {"var": "claim_ok"},
        "holds": {
            "all": [
                {"var": "claim_ok"},
                {"ne": [{"var": "den"}, {"int": 0}]},
                {"le": [{"min": [{"var": "num"}, {"int": 40}]}, {"int": 40}]},
            ]
        },
        "remedies": [
            {
                "id": "flr",
                "when_holds": {"div_floor": [{"var": "num"}, {"var": "den"}]},
            },
            {
                "id": "hu",
                "when_holds": {"max": [{"div_half_up": [{"var": "num"}, {"var": "den"}]}, {"int": -100}]},
            },
        ],
    }
    v2_vecs = [
        {"claim_ok": True, "num": 5, "den": 2},
        {"claim_ok": True, "num": -5, "den": 2},
        {"claim_ok": True, "num": 5, "den": -2},
        {"claim_ok": True, "num": -5, "den": -2},
        {"claim_ok": True, "num": -3, "den": 2},
        {"claim_ok": True, "num": 3, "den": -2},
        {"claim_ok": True, "num": 15, "den": 4},
        {"claim_ok": True, "num": 14, "den": 4},
        {"claim_ok": False, "num": 5, "den": 2},
    ]
    v2_req = "\n".join(
        json.dumps({"tool": "eval_tatbestand_v2", "arguments": {"spec": v2_spec, "input": vec}}, separators=(",", ":"))
        for vec in v2_vecs
    ) + "\n"
    v2_proc = subprocess.run([str(cli_bin), "--json"], input=v2_req, text=True, capture_output=True, check=True)
    v2_outs = [json.loads(ln)["result"] for ln in v2_proc.stdout.splitlines() if ln.strip()]
    assert len(v2_outs) == len(v2_vecs)
    v2_lean_lines = [
        "namespace NormVM.Fuzz.SpecV2Check",
        "structure Facts where",
        "  claim_ok : Bool",
        "  num : Int",
        "  den : Int",
        "def rem_flr (f : Facts) : Int := (iDivFloor f.num f.den)",
        "def rem_hu (f : Facts) : Int := (iMax (iDivHalfUp f.num f.den) (Int.negSucc 99))",
    ]
    for vi, (vec, out) in enumerate(zip(v2_vecs, v2_outs)):
        flr_lo = int(out["remedy_envelopes"][0]["lo"])
        hu_lo = int(out["remedy_envelopes"][1]["lo"])
        if out["verdict_envelope"] != ["Holds"]:
            assert flr_lo == 0 and hu_lo == 0, f"Expected 0 remedy envelope when not ['Holds'], got {out}"
            continue
        f_lit = f"(Facts.mk {'true' if vec['claim_ok'] else 'false'} {lean_int_lit_fast(vec['num'])} {lean_int_lit_fast(vec['den'])})"
        v2_lean_lines.append(
            f"theorem v2_rem_{vi} : (iEq (rem_flr {f_lit}) {lean_int_lit_fast(flr_lo)} && iEq (rem_hu {f_lit}) {lean_int_lit_fast(hu_lo)}) = true := rfl"
        )
    v2_lean_lines.append("end NormVM.Fuzz.SpecV2Check\n")
    lean_chunks.append("\n".join(v2_lean_lines))

    code = "\n".join(lean_chunks)
    assert not FORBIDDEN_LEAN_RX.search(code), "forbidden token in fuzz Lean"
    run_lean_sources([code], lean_dir, label="fuzz")
    print(json.dumps({"status": "COMPILE_TATBESTAND_FUZZ_PASS", "specs": len(specs), "vectors": total_vecs, "v2_remedy_vectors": len(v2_vecs)}))
    return 0


def self_test() -> int:
    import copy
    import shutil
    from audit_tatbestand_semantic import _make_self_test_pack

    # Valid Unicode statutory citations must pass sanitization
    for ok_cit in (
        "BGB § 37 Abs. 1",
        "BGB § 12 Satz 1 – Namensrecht (Übersicht, ÄÖÜäöüß)",
    ):
        assert sanitize_single_line_comment(ok_cit) == ok_cit

    # Forbidden Lean directives, IO, metaprogramming, and proof-escape tokens must match
    for bad_tok in (
        "#eval IO.Process.output",
        "#check (0 : Nat)",
        "#reduce 0",
        "#print Nat",
        "def x : IO Unit := pure ()",
        "unsafe def u : Nat := 0",
        '@[extern "c_fn"] opaque e : Nat',
        "@[implemented_by u] def i : Nat := 1",
        "macro \"foo\" : term => `(0)",
        "elab \"bar\" : term => pure default",
        "syntax \"baz\" : term",
        "def s : True := sorryAx True false",
        "def rb := Lean.ofReduceBool",
        "def rn := Lean.ofReduceNat",
    ):
        assert FORBIDDEN_LEAN_RX.search(bad_tok), f"FORBIDDEN_LEAN_RX failed to match {bad_tok!r}"

    # Clean pack renders valid Lean shards and cluster files
    clean_pack, xml_bytes = _make_self_test_pack()
    clean_shards = render_pack_lean_shards([(clean_pack["law_slug"], clean_pack["norms"][0], None)], num_shards=1)
    assert len(clean_shards) == 1 and "-- BGB § 37 Abs. 1" in clean_shards[0]
    clean_cluster = render_cluster_files(clean_pack, clean_pack["norms"][0], xml_bytes)
    assert "# BGB § 37 Abs. 1" in clean_cluster["literate.norm.md"]

    # Injected citations with CR, LF, CRLF, NEL, LS, PS, or ASCII control chars must be rejected
    injected_citations = [
        "BGB § 37 Abs. 1\n#check (0 : Nat)",
        "BGB § 37 Abs. 1\r#eval (0 : Nat)",
        "BGB § 37 Abs. 1\r\n#print Nat",
        "BGB § 37 Abs. 1\u0085#reduce 0",
        "BGB § 37 Abs. 1\u2028#check (0 : Nat)",
        "BGB § 37 Abs. 1\u2029axiom bad : False",
        "BGB § 37 Abs. 1\x00null",
    ]
    for bad_cit in injected_citations:
        bad_pack = copy.deepcopy(clean_pack)
        bad_pack["norms"][0]["citation"] = bad_cit
        try:
            render_pack_lean_shards([(bad_pack["law_slug"], bad_pack["norms"][0], None)], num_shards=1)
        except ValueError:
            pass
        else:
            raise AssertionError(f"render_pack_lean_shards accepted injected citation {bad_cit!r}")

        try:
            render_cluster_files(bad_pack, bad_pack["norms"][0], xml_bytes)
        except ValueError:
            pass
        else:
            raise AssertionError(f"render_cluster_files accepted injected citation {bad_cit!r}")

    # Reserved Lean 4 keywords/modifiers/projections as element IDs must escape cleanly via to_lean_ident
    kw_ids = [
        "local", "exists", "section", "variable", "instance", "export",
        "mutual", "notation", "prefix", "macro", "unsafe",
        "matches", "repeat", "seal", "until",
    ]
    for kw in kw_ids:
        esc = to_lean_ident(kw)
        assert esc == f"v_{kw}", f"Expected v_{kw}, got {esc}"
    kw_pack = copy.deepcopy(clean_pack)
    kw_n = copy.deepcopy(kw_pack["norms"][0])
    kw_n["norm_id"] = "s_kw_test"
    kw_n["unit_slug"] = "s_kw_test"
    kw_n["elements"] = [
        {"id": kw, "kind": "BOOL", "label_de": kw, "label_en": kw, "xml_anchor": kw_n["elements"][0]["xml_anchor"], "epistemic": "tier1_fact"}
        for kw in kw_ids
    ]
    kw_n["trigger"] = {"var": "local"}
    kw_n["holds"] = {"all": [{"var": kw} for kw in kw_ids]}
    kw_shards = render_pack_lean_shards([(kw_pack["law_slug"], kw_n, None)], num_shards=1)
    assert len(kw_shards) == 1 and "  v_local : Bool" in kw_shards[0] and "  v_exists : Bool" in kw_shards[0]
    if shutil.which("lake") or (pathlib.Path.home() / ".elan" / "bin" / "lake").is_file():
        old_path = os.environ.get("PATH", "")
        elan_dir = str(pathlib.Path.home() / ".elan" / "bin")
        if elan_dir not in old_path:
            os.environ["PATH"] = f"{elan_dir}:{old_path}"
        run_lean_sources(kw_shards, ROOT / "lean", label="<selftest-lean-keywords>")

    print(
        json.dumps(
            {
                "status": "COMPILE_TATBESTAND_SELFTEST_PASS",
                "injected_citations_rejected": len(injected_citations),
                "lean_keywords_escaped": len(kw_ids),
            }
        )
    )
    return 0


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--self-test", action="store_true", help="Run built-in citation sanitization and Lean emission checks")
    ap.add_argument("--fuzz", type=int, default=0, help="Run N randomized specs against Rust + Lean")
    ap.add_argument("--emit-pack-lean", nargs=2, metavar=("PACK_JSON", "OUT_LEAN"))
    ap.add_argument("--emit-clusters", type=pathlib.Path, help="Materialize 7-file cluster folders from pack")
    ap.add_argument("--verify-clusters", type=pathlib.Path, help="Verify materialized cluster folders match pack byte-for-byte")
    ap.add_argument("--out-root", type=pathlib.Path, default=ROOT)
    ap.add_argument("--cli-bin", type=pathlib.Path, default=ROOT / "crates" / "target" / "release" / "normvm-cli")
    ap.add_argument("--lean-dir", type=pathlib.Path, default=ROOT / "lean")
    args = ap.parse_args(argv)

    if args.self_test:
        return self_test()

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
