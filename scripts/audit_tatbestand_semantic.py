#!/usr/bin/env python3
"""12-Gate Deterministic Semantic Faithfulness Auditor for NormVM Tatbestand Specs & Packs.

Closes the semantic loopholes in LLM-authored formalizations without LLM calls:
  1. Pinned XML & Byte-Span Integrity (SHA-256 + byte slice match)
  2. Exact xml_anchor Grounding (verbatim substring of normalized XML slice)
  3. Numeric / Duration / Count / Rational-Fraction Coverage (blocks silent drops & BPS rounding)
  4. Defeater / Exception Coverage (es sei denn / gilt nicht / ausgenommen)
  5. `soweit`-Qualified List Inversion Guard (blocks mandatory flat-all on conditional items)
  6. Scope-Laundering & Operative-Rule Absatz Accounting (blocks dropping numeric/operative Absätze)
  7. Tier-2 Open-Texture Honesty (requires explicit epistemic='tier2_penumbra')
  8. Element Sensitivity, Non-Vacuity & 3-Verdict Reachability (pure-Python kernel mirror)
  9. Opposing-Seat Distinctness & RDG Compliance (blocks copy-pasted seats)
 10. Batch Anti-Slop Duplicate Fingerprinting (catches templated/duplicate norms in a pack)
 11. Verdict Polarity Consistency (blocks bar_or_exclusion / positive_consequence inversions)
 12. Anti-Triviality Guard (blocks empty 2-BOOL wrappers with zero statutory logic or counts)

Usage:
    python3 scripts/audit_tatbestand_semantic.py --pack packs/bgb/bgb_p01.pack.json
    python3 scripts/audit_tatbestand_semantic.py --cluster clusters/ifsg/s28_schutzmassnahmen
    python3 scripts/audit_tatbestand_semantic.py --self-test
"""
from __future__ import annotations

import argparse
import functools
import hashlib
import html
import json
import math
import pathlib
import re
import sys
import unicodedata
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from verify_tatbestand import INT_KINDS, generate_vectors  # noqa: E402
from xml_pins import ensure_xml, load_pins, pin_for  # noqa: E402

I64_MIN = -(2**63)
I64_MAX = 2**63 - 1
MAX_DEPTH = 48
MAX_NODES = 4096
MAX_ELEMENTS = 64
CMP_OPS = {
    "lt": lambda a, b: a < b,
    "le": lambda a, b: a <= b,
    "eq": lambda a, b: a == b,
    "ne": lambda a, b: a != b,
    "ge": lambda a, b: a >= b,
    "gt": lambda a, b: a > b,
}

TAG_RX = re.compile(r"<[^>]+>")
SUP_REC_RX = re.compile(r"<SUP[^>]*>.*?</SUP>", re.S | re.I)
SUP_UNICODE_RX = re.compile(r"[¹²³⁴⁵⁶⁷⁸⁹⁰]+")
MD_ESC_RX = re.compile(r"\\([.\-()[\]])")
MD_BULLET_RX = re.compile(r"(?:^|\n)\s*[-*]\s+")
MD_EMPH_RX = re.compile(r"\*\*|__")
WS_RX = re.compile(r"\s+")
P_ABS_RX = re.compile(r"<P>\s*(?:<SUP[^>]*>.*?</SUP>\s*)?\((\d+[a-z]?)\)", re.I)
DT_RX = re.compile(
    r"(?:<DT>\s*1\.\s*</DT>.*?<DT>\s*2\.\s*</DT>|(?:^|\n)\s*(?:[-*]\s*)?1\\?\.\s+.*?\n\s*(?:[-*]\s*)?2\\?\.\s+)",
    re.S | re.I,
)

# Concrete statutory numeric thresholds (never matches bare citation markers like "§ 14 Abs. 2")
NUM_MONEY_PCT_RX = re.compile(
    r"\b\d{1,3}(?:\.\d{3})*(?:,\d{1,2})?\s*(?:Euro|EUR|Deutsche\s+Mark|DM|Prozent|%)\b",
    re.I,
)
NUM_DURATION_RX = re.compile(
    r"(?:\b(?:zwei|drei|vier|fünf|sechs|sieben|acht|neun|zehn|elf|zwölf|fünfzehn|zwanzig|dreißig|\d+(?:[.,]\d+)?)"
    r"\s+(?:Tag(?:e|en|es)?|Woche(?:n)?|Monat(?:e|en|s)?|Jahr(?:e|en|es)?|Stunde(?:n)?)\b"
    r"|\b(?:mindestens|höchstens|spätestens|frühestens|binnen|innerhalb|länger\s+als|weniger\s+als|bis\s+zu|nach\s+Ablauf|vor\s+Ablauf|auf\s+höchstens)\s+"
    r"ein(?:e[mnrs]?)?\s+(?:Tag(?:e|es)?|Woche|Monat(?:s)?|Jahr(?:es)?|Stunde)\b)",
    re.I,
)
NUM_COUNT_RX = re.compile(
    r"(?:\b(?:zwei|drei|vier|fünf|sechs|sieben|acht|neun|zehn|elf|zwölf|fünfzehn|zwanzig|dreißig|fünfzig|hundert|\d+)"
    r"\s+(?:Personen|Mitglieder(?:n)?|Arbeitnehmer(?:n|innen)?|Beschäftigte(?:n)?|Beteiligte(?:n)?|Gläubiger(?:n)?|"
    r"Gesellschafter(?:n)?|Aktionäre(?:n)?|Stimmen|Vertreter(?:n)?|Richter(?:n)?|Beisitzer(?:n)?|Kinder(?:n)?|"
    r"Zeugen|Fälle(?:n)?|Anteile(?:n)?|Aktien|Einwohner(?:n)?|Plätze(?:n)?|Wohnungen|Quadratmeter|Meter|Kilometer|Kilogramm|Tonnen)\b"
    r"|\b(?:mehr|weniger)\s+als\s+(?:ein(?:e[mnrs]?)?|zwei|drei|vier|fünf|sechs|sieben|acht|neun|zehn|elf|zwölf|fünfzehn|zwanzig|\d+)\b"
    r"|\b(?:mindestens|höchstens)\s+(?:zwei|drei|vier|fünf|sechs|sieben|acht|neun|zehn|elf|zwölf|fünfzehn|zwanzig|\d+)\b)",
    re.I,
)
FRACTION_RX = re.compile(
    r"\b(?:Hälfte|Dritteln?|Vierteln?|Zehnteln?|Fünfteln?|Sechsteln?|Achteln?|Zweidrittel|Dreiviertel|"
    r"(?:dritten?|vierten?|fünften?|sechsten?|zehnten?)\s+Teils?)\b",
    re.I,
)

DEFEATER_RX = re.compile(
    r"\b(?:es\s+sei\s+denn|sofern\s+nicht|außer\s+wenn|findet\s+keine\s+Anwendung|nicht\s+anwendbar|"
    r"gilt\s+(?:dies\s+)?nicht|gelten\s+nicht|ausgenommen\s+(?:sind|ist)|soweit\s+nicht|"
    r"es\s+wäre\s+denn|tritt\s+nicht\s+ein|nicht\s+entgegenzusetzen|"
    r"braucht\b[^.]{0,60}\bnicht\b[^.]{0,40}\bgelten\s+zu\s+lassen)\b",
    re.I,
)
DELEGATION_ABS_RX = re.compile(
    r"(?:Rechtsverordnung|wird\s+ermächtigt|durch\s+Rechtsverordnung|Bundesministerium)",
    re.I,
)
OPERATIVE_ABS_RX = re.compile(
    r"(?:ist\s+anzunehmen,\s+wenn|gilt\s+(?:auch|entsprechend),?\s+wenn|"
    r"kann\s+[^.]{0,120}\bbegehrt\s+werden,\s+wenn|hat\s+(?:einen\s+)?Anspruch|"
    r"ist\s+verpflichtet,\s+wenn|haftet\s+[^.]{0,60}\bwenn)",
    re.I,
)
BAR_CONSEQUENCE_RX = re.compile(
    r"(?:\bnicht\s+begehrt\s+werden\b|\bausgeschlossen\b|\bunzulässig\b|\bzu\s+verwerfen\b|"
    r"\bverboten\b|\bnichtig\b|\bunwirksam\b|\bentfällt\b|\berlischt\b|\bgesperrt\b|\bversagt\b|"
    r"\bbar(?:red)?\b|\binadmissible\b|\bdismissed\b|\bprohibited\b|\bvoid\b)",
    re.I,
)

# Open-textured legal predicates (Unbestimmte Rechtsbegriffe) that must never be silently
# passed off as Tier-1 deterministic booleans.
OPEN_TEXTURE_RX = re.compile(
    r"(?:"
    r"wichtig\w*\s*grund|wichtiger_?grund"
    r"|erforderlich|verhinderung_erforderlich|oral_hearing_not_required"
    r"|angemessen|unangemessen"
    r"|zumutbar|unzumutbar"
    r"|unbillig|billig\w*"
    r"|treu\w*[\s_]+(?:und[\s_]+)?glauben|treuwidrig"
    r"|sittenwidrig|verwerflich|arglistig|böswillig|unredlich"
    r"|geeignet|gleich_?geeignet"
    r"|unbefugt"
    r"|fahrlässig|fahrlaessig|verschulden|sorgfalt"
    r"|gefährdet|gefaehrdet|not_endangered"
    r"|unverzüglich|unverzueglich"
    r"|offenbar[\s_]+unsachlich"
    r"|erheblich|schwerwiegend|dringend\w*"
    r"|wesentlich"
    r"|besonder\w*[\s_]+härte|haerte"
    r"|sittlich\w*.*reife|geistig\w*.*entwicklung"
    r"|zuverlässig|zuverlaessig|trust_?worthy|reliab"
    r"|prognose"
    r"|berechtigt\w*[\s_]+interesse|schutzwürdig|schutzwuerdig"
    r"|verhältnismäßig|verhaeltnismaessig"
    r"|missbräuchlich|missbraeuchlich|missbrauch"
    r"|sachlich[\s_]+gerechtfertigt"
    r"|sachdienlich"
    r"|ordnungsgemäß\w*|ordnungsgemaess\w*|proper_conduct_impaired"
    r"|beeinträchtigt|beeintraechtigt"
    r"|überwiegend\w*|ueberwiegend\w*"
    r"|ausreichend|hinreichend"
    r"|wichtige\w*\s+belange|gemeinwohl|öffentliche\w*\s+interesse"
    r"|glaubhaft|offensichtlich|ernstliche\w*\s+zweifel|grundsätzliche\w*\s+bedeutung"
    r"|vertretbar|unvertretbar|unreasonable|notwendig"
    r")",
    re.I,
)


@functools.lru_cache(maxsize=512)
def strip_xml_variants(xml_text: str) -> tuple[str, str]:
    """Return two whitespace-normalized plain-text views (keeping & dropping <SUP> markers)."""
    t_pre = SUP_UNICODE_RX.sub(" ", xml_text)
    t = html.unescape(unicodedata.normalize("NFKC", t_pre)).replace("\xa0", " ")
    t = MD_EMPH_RX.sub("", MD_BULLET_RX.sub(" ", MD_ESC_RX.sub(r"\1", t)))
    no_sup = SUP_REC_RX.sub(" ", t)
    plain_space = WS_RX.sub(" ", TAG_RX.sub(" ", no_sup)).strip()
    plain_tight = WS_RX.sub(" ", TAG_RX.sub("", no_sup)).strip()
    return plain_space, plain_tight


@functools.lru_cache(maxsize=2048)
def normalize_for_anchor(text: str) -> str:
    t = SUP_UNICODE_RX.sub(" ", text)
    t = html.unescape(unicodedata.normalize("NFKC", t)).replace("\xa0", " ")
    t = MD_BULLET_RX.sub(" ", MD_EMPH_RX.sub("", MD_ESC_RX.sub(r"\1", t)))
    t = re.sub(r"[„“\"‚‘'»«]", "", t)
    return WS_RX.sub(" ", t).strip().lower()


@functools.lru_cache(maxsize=512)
def extract_absaetze(xml_slice: str) -> dict[int, str]:
    """Map Absatz number -> substring inside <Content> or Markdown norm (empty if unnumbered)."""
    matches = list(re.finditer(r"<P>\s*(?:<SUP[^>]*>.*?</SUP>\s*)?\((\d+)\)", xml_slice, re.I))
    if not matches:
        matches = list(re.finditer(r"(?:^|\n)\s*\((\d+)\)\s+", xml_slice))
    if not matches:
        return {}
    out: dict[int, str] = {}
    for i, m in enumerate(matches):
        num = int(m.group(1))
        start = m.start()
        end = matches[i + 1].start() if i + 1 < len(matches) else len(xml_slice)
        out[num] = xml_slice[start:end]
    return out


def extract_numeric_signals(plain_text: str) -> dict[str, list[str]]:
    money_pct = NUM_MONEY_PCT_RX.findall(plain_text)
    durations = NUM_DURATION_RX.findall(plain_text)
    counts = NUM_COUNT_RX.findall(plain_text)
    fractions = FRACTION_RX.findall(plain_text)
    return {
        "money_pct": [WS_RX.sub(" ", x).strip() for x in money_pct],
        "durations": [WS_RX.sub(" ", x).strip() for x in durations],
        "counts": [WS_RX.sub(" ", x).strip() for x in counts],
        "fractions": [WS_RX.sub(" ", x).strip() for x in fractions],
    }


def _single_key(obj: Any) -> tuple[str, Any]:
    if not isinstance(obj, dict) or len(obj) != 1:
        raise ValueError(f"expression object must have exactly one key, got {obj!r}")
    return next(iter(obj.items()))


def validate_ast_structure(spec: dict[str, Any]) -> None:
    elems = spec["elements"]
    if not (1 <= len(elems) <= MAX_ELEMENTS):
        raise ValueError(f"element count must be 1..{MAX_ELEMENTS}")
    kinds = {e["id"]: e["kind"] for e in elems}
    if len(kinds) != len(elems):
        raise ValueError("duplicate element ids")
    nodes = [0]

    def chk_int(e: Any, d: int) -> None:
        if d > MAX_DEPTH:
            raise ValueError("AST depth > MAX_DEPTH")
        nodes[0] += 1
        if nodes[0] > MAX_NODES:
            raise ValueError("AST nodes > MAX_NODES")
        k, a = _single_key(e)
        if k == "var":
            if not isinstance(a, str) or a not in kinds:
                raise ValueError(f"unknown int element '{a}'")
            if kinds[a] == "BOOL":
                raise ValueError(f"BOOL element '{a}' used as integer")
        elif k == "int":
            if not isinstance(a, int) or isinstance(a, bool) or not (I64_MIN <= a <= I64_MAX):
                raise ValueError(f"bad integer literal {a!r}")
        elif k in ("add", "sub", "mul"):
            if not isinstance(a, list) or len(a) != 2:
                raise ValueError(f"'{k}' expects 2 operands")
            chk_int(a[0], d + 1)
            chk_int(a[1], d + 1)
        else:
            raise ValueError(f"unknown int operator '{k}'")

    def chk_bool(e: Any, d: int) -> None:
        if d > MAX_DEPTH:
            raise ValueError("AST depth > MAX_DEPTH")
        nodes[0] += 1
        if nodes[0] > MAX_NODES:
            raise ValueError("AST nodes > MAX_NODES")
        if isinstance(e, bool):
            return
        k, a = _single_key(e)
        if k == "var":
            if not isinstance(a, str) or a not in kinds:
                raise ValueError(f"unknown bool element '{a}'")
            if kinds[a] != "BOOL":
                raise ValueError(f"integer element '{a}' used directly as BOOL")
        elif k == "not":
            chk_bool(a, d + 1)
        elif k in ("all", "any"):
            if not isinstance(a, list) or not a:
                raise ValueError(f"'{k}' must be non-empty list")
            for sub in a:
                chk_bool(sub, d + 1)
        elif k in CMP_OPS:
            if not isinstance(a, list) or len(a) != 2:
                raise ValueError(f"'{k}' expects 2 operands")
            chk_int(a[0], d + 1)
            chk_int(a[1], d + 1)
        else:
            raise ValueError(f"unknown bool operator '{k}'")

    if spec.get("trigger") is not None:
        chk_bool(spec["trigger"], 0)
    chk_bool(spec["holds"], 0)


def _chk_int_val(v: Any, name: str) -> int:
    if type(v) is int:
        return v
    if isinstance(v, bool) or not isinstance(v, int):
        raise ValueError(f"'{name}' must be int")
    return v


def _chk_i64(v: int) -> int:
    if I64_MIN <= v <= I64_MAX:
        return v
    raise ValueError("i64 overflow in kernel mirror")


_PY_CMP = {"lt": "<", "le": "<=", "eq": "==", "ne": "!=", "ge": ">=", "gt": ">"}
_PY_ARITH = {"add": "+", "sub": "-", "mul": "*"}


def compile_spec_evaluator(spec: dict[str, Any]):
    """Compile a Tatbestand spec once into a fast Python evaluator equivalent to eval_spec_python."""

    def comp_int(e: Any) -> str:
        k, a = _single_key(e)
        if k == "var":
            return f"_vi(env[{a!r}], {a!r})"
        if k == "int":
            return repr(int(a))
        if k in _PY_ARITH:
            op = _PY_ARITH[k]
            return f"_i64(({comp_int(a[0])}) {op} ({comp_int(a[1])}))"
        raise ValueError(f"unknown int operator '{k}'")

    def comp_bool(e: Any) -> str:
        if isinstance(e, bool):
            return "True" if e else "False"
        k, a = _single_key(e)
        if k == "var":
            return f"_b(env[{a!r}])"
        if k == "not":
            return f"(not ({comp_bool(a)}))"
        if k == "all":
            if len(a) == 1:
                return f"_b({comp_bool(a[0])})"
            return "(" + " & ".join(f"({comp_bool(sub)})" for sub in a) + ")"
        if k == "any":
            if len(a) == 1:
                return f"_b({comp_bool(a[0])})"
            return "(" + " | ".join(f"({comp_bool(sub)})" for sub in a) + ")"
        if k in _PY_CMP:
            return f"(({comp_int(a[0])}) {_PY_CMP[k]} ({comp_int(a[1])}))"
        raise ValueError(f"unknown bool operator '{k}'")

    trig = spec.get("trigger")
    trig_src = "True" if trig is None else comp_bool(trig)
    holds_src = comp_bool(spec["holds"])
    code = compile(
        f"lambda env, _vi=_vi, _i64=_i64, _b=_b: ('Holds' if ({holds_src}) else 'Negated') if ({trig_src}) else 'Silent'",
        "<tatbestand_spec>",
        "eval",
    )
    # Note: still evaluate holds when trigger is False so invalid int/overflow parity matches eval_spec_python
    if trig is not None:
        code = compile(
            f"lambda env, _vi=_vi, _i64=_i64, _b=_b: (lambda _eng, _hld: ('Holds' if _hld else 'Negated') if _eng else 'Silent')({trig_src}, {holds_src})",
            "<tatbestand_spec>",
            "eval",
        )
    return eval(code, {"__builtins__": {}}, {"_vi": _chk_int_val, "_i64": _chk_i64, "_b": bool})


def eval_spec_python(spec: dict[str, Any], env: dict[str, Any]) -> str:
    """Pure-Python exact mirror of crates/normvm-core/src/tatbestand.rs."""
    kinds = {e["id"]: e["kind"] for e in spec["elements"]}

    def ev_int(e: Any) -> int:
        k, a = _single_key(e)
        if k == "var":
            v = env[a]
            if isinstance(v, bool) or not isinstance(v, int):
                raise ValueError(f"'{a}' must be int")
            return v
        if k == "int":
            return a
        x, y = ev_int(a[0]), ev_int(a[1])
        v = x + y if k == "add" else x - y if k == "sub" else x * y
        if not (I64_MIN <= v <= I64_MAX):
            raise ValueError("i64 overflow in kernel mirror")
        return v

    def ev_bool(e: Any) -> bool:
        if isinstance(e, bool):
            return e
        k, a = _single_key(e)
        if k == "var":
            return bool(env[a])
        if k == "not":
            return not ev_bool(a)
        if k == "all":
            acc = True
            for sub in a:
                acc = ev_bool(sub) and acc
            return acc
        if k == "any":
            acc = False
            for sub in a:
                acc = ev_bool(sub) or acc
            return acc
        return CMP_OPS[k](ev_int(a[0]), ev_int(a[1]))

    trig = spec.get("trigger")
    engaged = True if trig is None else ev_bool(trig)
    holds = ev_bool(spec["holds"])
    if not engaged:
        return "Silent"
    return "Holds" if holds else "Negated"


def ast_ops(expr: Any) -> set[str]:
    ops: set[str] = set()
    if isinstance(expr, dict):
        for k, v in expr.items():
            ops.add(k)
            ast_ops_rec(v, ops)
    elif isinstance(expr, list):
        for x in expr:
            ops |= ast_ops(x)
    return ops


def ast_ops_rec(expr: Any, ops: set[str]) -> None:
    if isinstance(expr, dict):
        for k, v in expr.items():
            ops.add(k)
            ast_ops_rec(v, ops)
    elif isinstance(expr, list):
        for x in expr:
            ast_ops_rec(x, ops)


def check_element_sensitivity(spec: dict[str, Any]) -> tuple[list[str], set[str], list[dict[str, Any]]]:
    """Verify AST + check 3-verdict reachability and non-vacuity of EVERY declared element."""
    errors: list[str] = []
    validate_ast_structure(spec)
    ev = compile_spec_evaluator(spec)
    vectors = generate_vectors(spec)
    elems = spec["elements"]
    ids = [e["id"] for e in elems]
    vals_list = [tuple(v[eid] for eid in ids) for v in vectors]
    verdicts = [ev(v) for v in vectors]
    seen_verdicts = set(verdicts)
    if "Holds" not in seen_verdicts:
        errors.append("Gate 8: 'Holds' verdict is unreachable across sweep")
    if "Negated" not in seen_verdicts:
        errors.append("Gate 8: 'Negated' verdict is unreachable across sweep")
    if spec.get("trigger") is not None and "Silent" not in seen_verdicts:
        errors.append("Gate 8: trigger is declared but 'Silent' verdict is unreachable")

    # Fast exact sensitivity check on sampled/exhaustive vectors + single-variable probes
    probe_indices: list[int] = []
    for want in ("Holds", "Negated", "Silent"):
        taken = 0
        for vi, vd in enumerate(verdicts):
            if vd == want:
                probe_indices.append(vi)
                taken += 1
                if taken >= 32:
                    break
    for idx, e in enumerate(elems):
        eid = e["id"]
        dom = sorted({vals[idx] for vals in vals_list})
        if len(dom) < 2:
            errors.append(f"Gate 8: element '{eid}' has fewer than 2 distinct sweep values")
            continue
        found = False
        first_seen: dict[tuple, str] = {}
        for vi, vals in enumerate(vals_list):
            rest = vals[:idx] + vals[idx + 1 :]
            verd = verdicts[vi]
            prev = first_seen.get(rest)
            if prev is None:
                first_seen[rest] = verd
            elif prev != verd:
                found = True
                break
        if not found:
            for vi in probe_indices:
                v = vectors[vi]
                v0 = verdicts[vi]
                probe = dict(v)
                orig = probe[eid]
                for alt in dom:
                    if alt == orig:
                        continue
                    probe[eid] = alt
                    if ev(probe) != v0:
                        found = True
                        break
                if found:
                    break
        if not found:
            probe_set = set(probe_indices)
            for vi, v in enumerate(vectors):
                if vi in probe_set:
                    continue
                v0 = verdicts[vi]
                probe = dict(v)
                orig = probe[eid]
                for alt in dom:
                    if alt == orig:
                        continue
                    probe[eid] = alt
                    if ev(probe) != v0:
                        found = True
                        break
                if found:
                    break
        if not found:
            try:
                import z3  # type: ignore

                def _z3_eval(expr: Any, syms: dict[str, Any]) -> Any:
                    if isinstance(expr, bool):
                        return z3.BoolVal(expr)
                    k, a = _single_key(expr)
                    if k == "var":
                        return syms[a]
                    if k == "int":
                        return z3.IntVal(int(a))
                    if k == "not":
                        return z3.Not(_z3_eval(a, syms))
                    if k == "all":
                        return z3.And(*[_z3_eval(sub, syms) for sub in a])
                    if k == "any":
                        return z3.Or(*[_z3_eval(sub, syms) for sub in a])
                    x, y = _z3_eval(a[0], syms), _z3_eval(a[1], syms)
                    if k == "add":
                        return x + y
                    if k == "sub":
                        return x - y
                    if k == "mul":
                        return x * y
                    return {
                        "eq": x == y,
                        "ne": x != y,
                        "lt": x < y,
                        "le": x <= y,
                        "gt": x > y,
                        "ge": x >= y,
                    }[k]

                solver = z3.Solver()
                solver.set("timeout", 1000)
                s1: dict[str, Any] = {}
                s2: dict[str, Any] = {}
                target_sym2 = None
                for el in elems:
                    name = el["id"]
                    if el["kind"] == "BOOL":
                        sym1 = z3.Bool(f"{name}_1")
                        sym2 = z3.Bool(f"{name}_2") if name == eid else sym1
                    else:
                        lo, hi = int(el["min"]), int(el["max"])
                        sym1 = z3.Int(f"{name}_1")
                        solver.add(sym1 >= lo, sym1 <= hi)
                        if name == eid:
                            sym2 = z3.Int(f"{name}_2")
                            solver.add(sym2 >= lo, sym2 <= hi)
                        else:
                            sym2 = sym1
                    if name == eid:
                        target_sym2 = sym2
                    s1[name] = sym1
                    s2[name] = sym2

                trig = spec.get("trigger")
                t1 = z3.BoolVal(True) if trig is None else _z3_eval(trig, s1)
                t2 = z3.BoolVal(True) if trig is None else _z3_eval(trig, s2)
                h1 = _z3_eval(spec["holds"], s1)
                h2 = _z3_eval(spec["holds"], s2)
                if target_sym2 is not None:
                    solver.add(s1[eid] != target_sym2)
                solver.add(z3.Or(t1 != t2, z3.And(t1, h1 != h2)))
                if solver.check() == z3.sat:
                    model = solver.model()
                    env1: dict[str, Any] = {}
                    env2: dict[str, Any] = {}
                    for el in elems:
                        name = el["id"]
                        if el["kind"] == "BOOL":
                            env1[name] = bool(z3.is_true(model.eval(s1[name], model_completion=True)))
                            env2[name] = bool(z3.is_true(model.eval(s2[name], model_completion=True)))
                        else:
                            env1[name] = int(model.eval(s1[name], model_completion=True).as_long())
                            env2[name] = int(model.eval(s2[name], model_completion=True).as_long())
                    if ev(env1) != ev(env2):
                        found = True
            except Exception:
                pass
        if not found:
            errors.append(f"Gate 8: element '{eid}' is vacuous/insensitive (flipping it never changes the verdict)")

    return errors, seen_verdicts, vectors


def normalize_text_for_dup(s: str) -> str:
    return re.sub(r"[^a-z0-9äöüß]+", " ", s.lower()).strip()


def canonical_ast_fingerprint(spec: dict[str, Any]) -> str:
    idx_map = {e["id"]: f"e{i}" for i, e in enumerate(spec["elements"])}
    kinds = [e["kind"] for e in spec["elements"]]

    def norm(e: Any) -> Any:
        if isinstance(e, bool) or isinstance(e, int):
            return e
        if isinstance(e, str):
            return idx_map.get(e, e)
        if isinstance(e, list):
            return [norm(x) for x in e]
        if isinstance(e, dict):
            return {k: norm(v) for k, v in sorted(e.items())}
        return e

    return json.dumps({"k": kinds, "t": norm(spec.get("trigger")), "h": norm(spec["holds"])}, sort_keys=True)


def _is_flat_bool_all(holds: Any) -> bool:
    if not isinstance(holds, dict) or list(holds.keys()) != ["all"]:
        return False
    return all(isinstance(x, dict) and list(x.keys()) == ["var"] for x in holds["all"])


def audit_single_spec(
    *,
    label: str,
    spec: dict[str, Any],
    xml_slice: str,
    scope: dict[str, Any] | None,
    seats_texts: list[tuple[str, dict[str, str]]],
    forbidden_terms: list[str],
    require_anchors: bool,
    require_epistemic: bool,
    sibling_covered_absaetze: set[int] | None = None,
    non_numeric_reason: str = "",
    defeater_note: str = "",
    soweit_verified: bool = False,
) -> list[str]:
    """Run gates 2..9 on one norm/unit once its XML slice has already been SHA-verified."""
    errors: list[str] = []
    full_space, full_tight = strip_xml_variants(xml_slice)
    full_norm = normalize_for_anchor(full_space)
    full_norm_tight = normalize_for_anchor(full_tight)

    # Determine modelled substring(s) from covered_absaetze when subsections are selected
    abs_map = extract_absaetze(xml_slice)
    if scope and scope.get("mode") == "subsections" and abs_map:
        cov = scope.get("covered_absaetze") or []
        modelled_xml = "\n".join(abs_map[k] for k in cov if k in abs_map) or xml_slice
    else:
        modelled_xml = xml_slice
    mod_space, _ = strip_xml_variants(modelled_xml)

    # Gate 2: Exact xml_anchor grounding
    for el in spec["elements"]:
        anc = el.get("xml_anchor")
        if require_anchors and not (isinstance(anc, str) and len(anc.strip()) >= 3):
            errors.append(f"{label} Gate 2: element '{el['id']}' missing xml_anchor")
        elif isinstance(anc, str) and anc.strip():
            na = normalize_for_anchor(anc)
            if na not in full_norm and na not in full_norm_tight:
                errors.append(f"{label} Gate 2: element '{el['id']}' xml_anchor not found verbatim in slice: {anc!r}")

    # Gate 3: Numeric / duration / count / rational-fraction coverage
    sigs = extract_numeric_signals(mod_space)
    kinds = [e["kind"] for e in spec["elements"]]
    int_count = sum(1 for k in kinds if k != "BOOL")
    all_num_hits = sigs["money_pct"] + sigs["durations"] + sigs["counts"] + sigs["fractions"]
    if all_num_hits and int_count == 0:
        if not non_numeric_reason.strip():
            errors.append(
                f"{label} Gate 3: modelled slice contains concrete numbers/durations/counts {all_num_hits[:5]} "
                f"but all elements are BOOL (encode them with EUR_CENTS/DAYS/MONTHS/YEARS/COUNT or justify non_numeric_reason)"
            )
    if sigs["fractions"] and "BPS" in kinds and "COUNT" not in kinds:
        errors.append(
            f"{label} Gate 3: rational fraction {sigs['fractions'][:3]} encoded with rounded BPS instead of exact COUNT cross-multiplication"
        )

    # Gate 4: Defeater / exception coverage
    defs_found = DEFEATER_RX.findall(mod_space)
    ops = ast_ops(spec.get("trigger")) | ast_ops(spec["holds"])
    if defs_found and "not" not in ops and "any" not in ops and not any(c in ops for c in CMP_OPS):
        if not defeater_note.strip():
            errors.append(
                f"{label} Gate 4: defeater clause {defs_found[:3]} in modelled text, "
                f"but holds/trigger has no 'not', 'any', or numeric guard (and no defeater_note)"
            )

    # Gate 5: `soweit`-qualified list inversion guard
    if DT_RX.search(modelled_xml) and re.search(r"\b(?:soweit|oder)\b", mod_space, re.I):
        if _is_flat_bool_all(spec["holds"]) and not soweit_verified:
            errors.append(
                f"{label} Gate 5: numbered items with 'soweit'/'oder' collapsed into flat unconditional 'all' "
                f"(model conditional/disjunctive branches or set soweit_verified=true)"
            )

    # Gate 6: Scope laundering & operative-rule Absatz accounting
    if abs_map:
        all_abs = sorted(abs_map)
        covered_set = set(scope.get("covered_absaetze") or []) if scope else set(all_abs)
        omitted_map = {int(o["abs"]): o for o in (scope.get("omitted_absaetze") or [])} if scope else {}
        sib = sibling_covered_absaetze or set()
        if scope:
            if scope.get("mode") == "full_norm":
                missing = [a for a in all_abs if a not in covered_set]
                if missing:
                    errors.append(f"{label} Gate 6: scope.mode='full_norm' omits Absätze {missing}")
            else:
                if not covered_set:
                    errors.append(f"{label} Gate 6: scope.covered_absaetze is empty")
                unaccounted = [a for a in all_abs if a not in covered_set and a not in sib and a not in omitted_map]
                if unaccounted:
                    errors.append(
                        f"{label} Gate 6: Absätze {unaccounted} neither covered nor explained in scope.omitted_absaetze"
                    )
            # Check omitted Absätze for dropped Tier-1 numbers OR omitted operative Absätze (scope laundering / inversion)
            for abs_no, abs_xml in abs_map.items():
                if abs_no in covered_set or abs_no in sib:
                    continue
                om = omitted_map.get(abs_no)
                reason = om.get("reason") if om else ""
                if reason in ("delegation_verordnung", "transitional", "separate_unit_in_pack", "definition_only"):
                    continue
                abs_plain, _ = strip_xml_variants(abs_xml)
                abs_nums = extract_numeric_signals(abs_plain)
                num_hits = abs_nums["money_pct"] + abs_nums["durations"] + abs_nums["counts"] + abs_nums["fractions"]
                if num_hits and not DELEGATION_ABS_RX.search(abs_plain):
                    errors.append(
                        f"{label} Gate 6: scope laundering — Abs. ({abs_no}) has computable Tier-1 thresholds {num_hits[:4]} "
                        f"but was omitted ({reason or 'unaccounted'})"
                    )
                elif (abs_no == 1 or OPERATIVE_ABS_RX.search(abs_plain)) and not DELEGATION_ABS_RX.search(abs_plain):
                    errors.append(
                        f"{label} Gate 6: operative rule in Abs. ({abs_no}) omitted under '{reason or 'unaccounted'}' "
                        f"(model it in holds or split as separate_unit_in_pack)"
                    )
        else:
            # Cluster mode without structured scope block: block BOOL-only stub if any <P>(k) has Tier-1 numbers/counts
            if int_count == 0 and not non_numeric_reason.strip():
                laundered = []
                for abs_no, abs_xml in abs_map.items():
                    abs_plain, _ = strip_xml_variants(abs_xml)
                    if DELEGATION_ABS_RX.search(abs_plain):
                        continue
                    anums = extract_numeric_signals(abs_plain)
                    hits = anums["money_pct"] + anums["durations"] + anums["counts"] + anums["fractions"]
                    if hits:
                        laundered.append((abs_no, hits[:2]))
                if laundered:
                    errors.append(
                        f"{label} Gate 6: BOOL-only cluster omits numeric/duration/count thresholds in norm Absätze {laundered[:4]}"
                    )

    # Gate 7: Tier-2 open-texture honesty
    for el in spec["elements"]:
        if el["kind"] != "BOOL":
            continue
        blob = " ".join(str(el.get(k, "")) for k in ("id", "label_de", "xml_anchor"))
        hit = OPEN_TEXTURE_RX.search(blob)
        if hit:
            if el.get("epistemic") != "tier2_penumbra" and (require_epistemic or el.get("epistemic") == "tier1_fact"):
                errors.append(
                    f"{label} Gate 7: open-textured BOOL element '{el['id']}' matches '{hit.group(0)}' "
                    f"but lacks epistemic='tier2_penumbra'"
                )

    # Gate 8: AST validity, 3-verdict reachability, element sensitivity
    try:
        sens_errs, _, _ = check_element_sensitivity(spec)
        errors.extend(f"{label} {e}" for e in sens_errs)
    except Exception as exc:
        errors.append(f"{label} Gate 8: invalid AST/evaluation: {exc}")

    # Gate 9: Opposing-seat distinctness & RDG compliance
    elem_ids = [e["id"] for e in spec["elements"]]
    if len(seats_texts) < 2:
        errors.append(f"{label} Gate 9: fewer than 2 opposing seats")
    else:
        p0, q0 = seats_texts[0]
        p1, q1 = seats_texts[1]
        if p0 == p1:
            errors.append(f"{label} Gate 9: duplicate seat party_id '{p0}'")
        for pid, qmap in seats_texts:
            if set(qmap.keys()) != set(elem_ids):
                errors.append(f"{label} Gate 9: seat '{pid}' keys mismatch elements {elem_ids}")
            for txt in qmap.values():
                low = txt.lower()
                for term in forbidden_terms:
                    if term.lower() in low:
                        errors.append(f"{label} Gate 9: seat '{pid}' contains forbidden phrase '{term}'")
        common = [eid for eid in elem_ids if eid in q0 and eid in q1]
        diff_count = sum(1 for eid in common if normalize_text_for_dup(q0[eid]) != normalize_text_for_dup(q1[eid]))
        needed = max(1, math.ceil(len(elem_ids) / 2))
        if common and diff_count < needed:
            errors.append(
                f"{label} Gate 9: opposing seats only differ on {diff_count}/{len(common)} questions (need >= {needed})"
            )

    # Gate 11: Verdict polarity consistency (prevents bar/exclusion rules masquerading as positive_consequence)
    if scope is not None:
        pol = scope.get("verdict_polarity")
        if pol not in ("positive_consequence", "bar_or_exclusion"):
            errors.append(f"{label} Gate 11: scope.verdict_polarity must be 'positive_consequence' or 'bar_or_exclusion'")
        else:
            conseq = f"{scope.get('consequence_de', '')} {scope.get('consequence_en', '')}"
            has_bar = bool(BAR_CONSEQUENCE_RX.search(conseq))
            if has_bar and pol != "bar_or_exclusion":
                errors.append(
                    f"{label} Gate 11: consequence describes a bar/exclusion/inadmissibility but verdict_polarity='{pol}' (expected 'bar_or_exclusion')"
                )
            elif pol == "bar_or_exclusion" and not has_bar:
                errors.append(
                    f"{label} Gate 11: verdict_polarity='bar_or_exclusion' but consequence text does not state an exclusion/bar/dismissal"
                )

    # Gate 12: Anti-triviality guard (blocks shallow 2-BOOL wrappers with zero branching or integer logic)
    if len(spec["elements"]) <= 2 and int_count == 0 and "not" not in ops and "any" not in ops:
        errors.append(
            f"{label} Gate 12: trivial <=2-BOOL wrapper without exceptions ('not'), disjunction ('any'), or integer constraints"
        )

    return errors


@functools.lru_cache(maxsize=1)
def _load_rdg_terms() -> tuple[str, ...]:
    rdg = json.loads((ROOT / "NormCore" / "rdg_banner.json").read_text(encoding="utf-8"))
    return tuple(rdg.get("forbidden_advice_terms", []))


@functools.lru_cache(maxsize=1)
def _load_rdg_rx() -> re.Pattern[str] | None:
    terms = _load_rdg_terms()
    if not terms:
        return None
    return re.compile("|".join(re.escape(t.lower()) for t in terms))


_XML_BYTES_CACHE: dict[tuple[str, str], tuple[int, int, bytes]] = {}


def audit_pack_data(
    pack: dict[str, Any],
    *,
    strict: bool = True,
    xml_bytes: bytes | None = None,
) -> dict[str, Any]:
    """Audit an in-memory normvm.pack.v1 dict across all 10 gates."""
    forbidden = list(_load_rdg_terms())
    rdg_rx = _load_rdg_rx()
    errors: list[str] = []
    law = pack["law_slug"]
    sha = pack["xml_sha256"]

    pin = pin_for(law)
    if not pin:
        return {"ok": False, "law_slug": law, "norms": 0, "errors": [f"Gate 1: unknown law_slug '{law}'"]}
    if pin["sha256"] != sha:
        return {"ok": False, "law_slug": law, "norms": 0, "errors": [f"Gate 1: pack xml_sha256 != pinned sha256"]}

    if xml_bytes is None:
        xml_path = ensure_xml(law, sha, quiet=True)
        if xml_path is None:
            return {"ok": False, "law_slug": law, "norms": 0, "errors": [f"Gate 1: failed to fetch pinned XML for '{law}'"]}
        st = xml_path.stat()
        ckey = (law, sha)
        cached = _XML_BYTES_CACHE.get(ckey)
        if cached and cached[0] == st.st_mtime_ns and cached[1] == st.st_size:
            xml_bytes = cached[2]
        else:
            xml_bytes = xml_path.read_bytes()
            if hashlib.sha256(xml_bytes).hexdigest() != sha:
                return {"ok": False, "law_slug": law, "norms": 0, "errors": [f"Gate 1: disk XML sha mismatch"]}
            _XML_BYTES_CACHE[ckey] = (st.st_mtime_ns, st.st_size, xml_bytes)
    else:
        actual_sha = hashlib.sha256(xml_bytes).hexdigest()
        if actual_sha != sha:
            return {"ok": False, "law_slug": law, "norms": 0, "errors": [f"Gate 1: disk XML sha mismatch"]}

    norms = pack.get("norms", [])
    skip_norms = pack.get("skip_norms") or []
    if rdg_rx is not None and skip_norms:
        skip_blob = json.dumps(skip_norms, ensure_ascii=False).lower()
        m_skip_rdg = rdg_rx.search(skip_blob)
        if m_skip_rdg is not None:
            errors.append(f"{law} Gate 9: skip_norms contains forbidden RDG/StBerG phrase '{m_skip_rdg.group(0)}'")
    if not norms:
        if pack.get("wave") not in (3, 4):
            return {"ok": False, "law_slug": law, "norms": 0, "errors": ["pack has 0 norms (only wave 3/4 completeness packs may be skip-only)"]}
        if not skip_norms:
            return {"ok": False, "law_slug": law, "norms": 0, "errors": ["pack has 0 norms and 0 skip_norms"]}
        for s_idx, sk in enumerate(skip_norms):
            if not str(sk.get("enbez", "")).strip():
                errors.append(f"{law} skip_norms[{s_idx}]: missing enbez")
            if len(str(sk.get("note", "")).strip()) < 12:
                errors.append(f"{law} skip_norms[{s_idx}]: missing >=12-char rationale note for {sk.get('norm_id', '?')}")
        return {"ok": len(errors) == 0, "law_slug": law, "norms": 0, "skip_norms": len(skip_norms), "errors": errors}

    # Track sibling unit coverage for norms split across multiple units in the same pack
    covered_by_norm: dict[str, set[int]] = {}
    for item in norms:
        nid = item["norm_id"]
        covered_by_norm.setdefault(nid, set()).update(item["scope"].get("covered_absaetze") or [])

    unit_slugs: set[str] = set()
    ast_fps: list[tuple[str, str, str]] = []
    seat_fps: dict[str, str] = {}

    for item in norms:
        uid = f"{law}/{item['unit_slug']}"
        if item["unit_slug"] in unit_slugs:
            errors.append(f"{uid}: duplicate unit_slug in pack")
        unit_slugs.add(item["unit_slug"])

        bs, be = int(item["byte_start"]), int(item["byte_end"])
        if not (0 <= bs < be <= len(xml_bytes)):
            errors.append(f"{uid} Gate 1: invalid byte span {bs}..{be} (xml len={len(xml_bytes)})")
            continue
        xml_slice = xml_bytes[bs:be].decode("utf-8", errors="strict")

        # Validate pack JSON text against forbidden RDG terms too
        if rdg_rx is not None:
            item_blob = json.dumps(item, ensure_ascii=False).lower()
            m_rdg = rdg_rx.search(item_blob)
            if m_rdg is not None:
                errors.append(f"{uid} Gate 9: forbidden RDG/StBerG phrase '{m_rdg.group(0)}'")

        spec = {"elements": item["elements"], "trigger": item.get("trigger"), "holds": item["holds"]}
        seats_texts = [
            (s["party_id"], {eid: q["de"] for eid, q in s["questions"].items()})
            for s in item["seats"]
        ]
        # Mirror cases if supplied inside pack
        if item.get("mirror_cases"):
            seen_mc = set()
            ids = [e["id"] for e in item["elements"]]
            for mc in item["mirror_cases"]:
                if sorted(mc["input"]) != sorted(ids):
                    errors.append(f"{uid}: mirror_case '{mc['id']}' keys != elements")
                    continue
                try:
                    got = eval_spec_python(spec, mc["input"])
                    if got != mc["expected_verdict"]:
                        errors.append(f"{uid}: mirror_case '{mc['id']}' expected {mc['expected_verdict']} got {got}")
                    seen_mc.add(got)
                except Exception as exc:
                    errors.append(f"{uid}: mirror_case '{mc['id']}' error: {exc}")
            if seen_mc != {"Holds", "Negated", "Silent"} and item.get("trigger") is not None:
                errors.append(f"{uid}: mirror_cases must cover Holds, Negated, Silent (got {sorted(seen_mc)})")

        other_sib = covered_by_norm[item["norm_id"]] - set(item["scope"].get("covered_absaetze") or [])
        errs = audit_single_spec(
            label=uid,
            spec=spec,
            xml_slice=xml_slice,
            scope=item["scope"],
            seats_texts=seats_texts,
            forbidden_terms=forbidden,
            require_anchors=True,
            require_epistemic=strict,
            sibling_covered_absaetze=other_sib,
            non_numeric_reason=item.get("non_numeric_reason", ""),
            defeater_note=item.get("defeater_note", ""),
            soweit_verified=bool(item.get("soweit_verified", False)),
        )
        errors.extend(errs)

        # Collect Gate 10 anti-slop fingerprints
        fp = canonical_ast_fingerprint(spec)
        ast_fps.append((uid, item["norm_id"], fp))
        s0_norm = " | ".join(normalize_text_for_dup(q["de"]) for q in item["seats"][0]["questions"].values())
        if len(norms) >= 3:
            if s0_norm in seat_fps and seat_fps[s0_norm] != item["norm_id"]:
                errors.append(
                    f"{uid} Gate 10: seat questions duplicated verbatim from norm '{seat_fps[s0_norm]}'"
                )
            else:
                seat_fps[s0_norm] = item["norm_id"]

    # Gate 10: Check identical normalized AST + element labels across distinct norm_ids in >=3-norm packs
    if len(norms) >= 3:
        seen_label_sigs: dict[str, str] = {}
        for item in norms:
            uid = f"{law}/{item['unit_slug']}"
            sig = " | ".join(normalize_text_for_dup(e["label_de"]) for e in item["elements"])
            if sig in seen_label_sigs and seen_label_sigs[sig] != item["norm_id"]:
                errors.append(f"{uid} Gate 10: identical German element labels copied from '{seen_label_sigs[sig]}'")
            else:
                seen_label_sigs[sig] = item["norm_id"]

    return {"ok": len(errors) == 0, "law_slug": law, "norms": len(norms), "errors": errors}


REF_RX = re.compile(
    r"<!--\s*@ref\(\s*([^,]+?)\s*,\s*([^,]+?)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*([0-9a-f]{64})\s*\)\s*-->"
    r"\s*\n```(?:xml-slice|quote)\n(.*?)\n```",
    re.S,
)


def audit_cluster_dir(cdir: pathlib.Path, *, strict: bool = True, xml_root: pathlib.Path | None = None) -> dict[str, Any]:
    """Audit one clusters/<law>/<unit>/ directory (no-op PASS for legacy non-protocol clusters)."""
    mpath = cdir / "manifest.json"
    manifest = json.loads(mpath.read_text(encoding="utf-8"))
    tb = manifest.get("tatbestand")
    if not isinstance(tb, dict) or tb.get("protocol") != "normvm.tatbestand.v1":
        return {"ok": True, "cluster_id": manifest.get("cluster_id", cdir.name), "skipped": "legacy", "errors": []}

    forbidden = _load_rdg_terms()
    errors: list[str] = []
    cid = manifest["cluster_id"]
    lit_path = cdir / "literate.norm.md"
    lit_txt = lit_path.read_text(encoding="utf-8") if lit_path.is_file() else ""
    ref_m = REF_RX.search(lit_txt)
    if not ref_m:
        return {"ok": False, "cluster_id": cid, "errors": [f"{cid} Gate 1: missing @ref block in literate.norm.md"]}

    law, _norm, bs_s, be_s, sha, slice_body = ref_m.groups()
    bs, be = int(bs_s), int(be_s)
    xml_path = ensure_xml(law, sha, xml_root=xml_root, quiet=True)
    if xml_path is not None:
        raw = xml_path.read_bytes()
        if hashlib.sha256(raw).hexdigest() != sha:
            errors.append(f"{cid} Gate 1: disk XML sha mismatch")
        elif raw[bs:be].decode("utf-8", errors="replace") != slice_body:
            errors.append(f"{cid} Gate 1: @ref byte slice {bs}..{be} does not match pinned XML")

    seats_texts: list[tuple[str, dict[str, str]]] = []
    for sm in manifest.get("seats", []):
        sdoc = json.loads((cdir / sm["path"]).read_text(encoding="utf-8"))
        seats_texts.append(
            (sdoc["party_id"], {r["core_field"]: r.get("@desc_de", "") for r in sdoc.get("field_mappings", [])})
        )

    has_anchors = all(bool(el.get("xml_anchor")) for el in tb["elements"])
    errs = audit_single_spec(
        label=cid,
        spec=tb,
        xml_slice=slice_body,
        scope=None,
        seats_texts=seats_texts,
        forbidden_terms=forbidden,
        require_anchors=has_anchors,
        require_epistemic=strict,
    )
    errors.extend(errs)
    return {"ok": len(errors) == 0, "cluster_id": cid, "errors": errors}


def _make_self_test_pack() -> tuple[dict[str, Any], bytes]:
    """Build a genuine verified BGB XML subset + clean 2-norm pack (BGB § 37 COUNT & BGB § 12 Tier-2)."""
    xml_path = ensure_xml("bgb", load_pins()["statutes"]["bgb"]["sha256"], quiet=True)
    if xml_path is None:
        raise RuntimeError("self-test requires pinned bgb XML")
    xml_bytes = xml_path.read_bytes()
    sha = hashlib.sha256(xml_bytes).hexdigest()
    pinned_commit = load_pins()["pinned_commit"]

    fed_bgb = json.loads((ROOT / "site" / "federal" / "laws" / "bgb.json").read_text(encoding="utf-8"))
    by_id = {n["norm_id"]: n for n in fed_bgb["norms"]}
    n37, n12 = by_id["s37"], by_id["s12"]

    pack = {
        "schema_version": "1.0.0",
        "protocol": "normvm.pack.v1",
        "law_slug": "bgb",
        "jurabk": "BGB",
        "batch_id": "selftest_bgb",
        "domain_id": "civil_commercial",
        "xml_sha256": sha,
        "pinned_commit": pinned_commit,
        "contributor_handle": "@NormVMSelfTest",
        "agent_badge": "NormVM Semantic Auditor Self-Test",
        "norms": [
            {
                "norm_id": "s37",
                "enbez": "§ 37",
                "unit_slug": "s37_berufung_minderheit",
                "citation": "BGB § 37 Abs. 1",
                "byte_start": n37["byte_start"],
                "byte_end": n37["byte_end"],
                "scope": {
                    "mode": "subsections",
                    "covered_absaetze": [1],
                    "omitted_absaetze": [
                        {"abs": 2, "reason": "procedural_crossref", "note": "Court authorization fallback when board refuses"}
                    ],
                    "verdict_polarity": "positive_consequence",
                    "consequence_de": "Die Mitgliederversammlung ist zu berufen.",
                    "consequence_en": "The general meeting of members must be convened.",
                },
                "elements": [
                    {
                        "id": "verlangen_gestellt",
                        "kind": "BOOL",
                        "label_de": "Ein Verlangen nach Einberufung der Mitgliederversammlung liegt vor",
                        "label_en": "A request to convene the general meeting has been submitted",
                        "xml_anchor": "Die Mitgliederversammlung ist zu berufen",
                        "epistemic": "tier1_fact",
                    },
                    {
                        "id": "mitglieder_gesamt",
                        "kind": "COUNT",
                        "min": 1,
                        "max": 10000,
                        "label_de": "Gesamtzahl der stimmberechtigten Mitglieder",
                        "label_en": "Total number of voting members",
                        "xml_anchor": "der Mitglieder die Berufung",
                        "epistemic": "tier1_fact",
                    },
                    {
                        "id": "verlangende_mitglieder",
                        "kind": "COUNT",
                        "min": 0,
                        "max": 10000,
                        "label_de": "Zahl der die Einberufung verlangenden Mitglieder",
                        "label_en": "Number of members requesting the meeting",
                        "xml_anchor": "der zehnte Teil der Mitglieder",
                        "epistemic": "tier1_fact",
                    },
                    {
                        "id": "satzung_schwelle_bestimmt",
                        "kind": "BOOL",
                        "label_de": "Die Satzung bestimmt einen eigenen Teil",
                        "label_en": "The articles specify a custom fraction",
                        "xml_anchor": "der durch die Satzung bestimmte Teil",
                        "epistemic": "tier1_fact",
                    },
                    {
                        "id": "satzung_schwelle_mitglieder",
                        "kind": "COUNT",
                        "min": 1,
                        "max": 10000,
                        "label_de": "Nach der Satzung erforderliche Mindestzahl verlangender Mitglieder",
                        "label_en": "Minimum requesting members required by the articles",
                        "xml_anchor": "der durch die Satzung bestimmte Teil",
                        "epistemic": "tier1_fact",
                    },
                    {
                        "id": "in_schriftform",
                        "kind": "BOOL",
                        "label_de": "Das Verlangen wird schriftlich gestellt",
                        "label_en": "The request is made in written form",
                        "xml_anchor": "schriftlich unter Angabe des Zweckes",
                        "epistemic": "tier1_fact",
                    },
                    {
                        "id": "zweck_und_gruende",
                        "kind": "BOOL",
                        "label_de": "Zweck und Gründe sind im Verlangen angegeben",
                        "label_en": "Purpose and reasons are stated in the request",
                        "xml_anchor": "Angabe des Zweckes und der Gründe",
                        "epistemic": "tier1_fact",
                    },
                ],
                "trigger": {"var": "verlangen_gestellt"},
                "holds": {
                    "all": [
                        {"var": "verlangen_gestellt"},
                        {
                            "any": [
                                {
                                    "all": [
                                        {"var": "satzung_schwelle_bestimmt"},
                                        {"ge": [{"var": "verlangende_mitglieder"}, {"var": "satzung_schwelle_mitglieder"}]},
                                    ]
                                },
                                {
                                    "all": [
                                        {"not": {"var": "satzung_schwelle_bestimmt"}},
                                        {"ge": [{"mul": [{"var": "verlangende_mitglieder"}, {"int": 10}]}, {"var": "mitglieder_gesamt"}]},
                                    ]
                                },
                            ]
                        },
                        {"var": "in_schriftform"},
                        {"var": "zweck_und_gruende"},
                    ]
                },
                "seats": [
                    {
                        "party_id": "minderheitsmitglieder",
                        "role_de": "Antragstellende Mitglieder",
                        "role_en": "Requesting members",
                        "questions": {
                            "verlangen_gestellt": {"de": "Haben wir die Einberufung der Versammlung verlangt?", "en": "Did we request convening the meeting?"},
                            "mitglieder_gesamt": {"de": "Wie hoch ist die Gesamtzahl unserer Vereinsmitglieder?", "en": "What is the total membership of the association?"},
                            "verlangende_mitglieder": {"de": "Wie viele von uns tragen das Einberufungsverlangen mit?", "en": "How many of us support the convening request?"},
                            "satzung_schwelle_bestimmt": {"de": "Sieht die Vereinssatzung ein eigenes Minderheitsquorum vor?", "en": "Does our charter specify a custom minority quorum?"},
                            "satzung_schwelle_mitglieder": {"de": "Wie viele Mitglieder verlangt die Satzung mindestens?", "en": "How many members does the charter minimally require?"},
                            "in_schriftform": {"de": "Haben wir das Verlangen schriftlich eingereicht?", "en": "Did we submit the request in writing?"},
                            "zweck_und_gruende": {"de": "Haben wir Zweck und Gründe unseres Antrags angegeben?", "en": "Did we state purpose and reasons in our request?"},
                        },
                    },
                    {
                        "party_id": "vorstand",
                        "role_de": "Vereinsvorstand",
                        "role_en": "Board of the association",
                        "questions": {
                            "verlangen_gestellt": {"de": "Liegt dem Vorstand ein Einberufungsverlangen vor?", "en": "Has the board received a request to convene?"},
                            "mitglieder_gesamt": {"de": "Wie viele Mitglieder zählt der Verein laut Mitgliederliste?", "en": "How many members does the registry list?"},
                            "verlangende_mitglieder": {"de": "Wie viele unterzeichnete Mitglieder liegen dem Vorstand vor?", "en": "How many signed members were submitted to the board?"},
                            "satzung_schwelle_bestimmt": {"de": "Regelt unsere Satzung das Quorum abweichend von 1/10?", "en": "Does the charter regulate a quorum different from 1/10?"},
                            "satzung_schwelle_mitglieder": {"de": "Welche satzungsmäßige Mindestmitgliederzahl muss geprüft werden?", "en": "Which charter member threshold must be verified?"},
                            "in_schriftform": {"de": "Entspricht das eingegangene Verlangen der gesetzlichen Schriftform?", "en": "Does the received request meet statutory written form?"},
                            "zweck_und_gruende": {"de": "Sind dem Vorstand Zweck und Gründe nachvollziehbar dargelegt?", "en": "Were purpose and reasons presented to the board?"},
                        },
                    },
                ],
            },
            {
                "norm_id": "s12",
                "enbez": "§ 12",
                "unit_slug": "s12_namensrecht",
                "citation": "BGB § 12 Satz 1",
                "byte_start": n12["byte_start"],
                "byte_end": n12["byte_end"],
                "scope": {
                    "mode": "full_norm",
                    "covered_absaetze": [],
                    "verdict_polarity": "positive_consequence",
                    "consequence_de": "Beseitigungsanspruch bei Namensbestreitung oder Namensanmaßung.",
                    "consequence_en": "Right to removal upon denial or unauthorized use of a name.",
                },
                "elements": [
                    {
                        "id": "recht_bestritten",
                        "kind": "BOOL",
                        "label_de": "Das Recht zum Gebrauch eines Namens wird von einem anderen bestritten",
                        "label_en": "The right to use a name is disputed by another",
                        "xml_anchor": "Recht zum Gebrauch eines Namens dem Berechtigten von einem anderen bestritten",
                        "epistemic": "tier1_fact",
                    },
                    {
                        "id": "gleicher_name_gebraucht",
                        "kind": "BOOL",
                        "label_de": "Ein anderer gebraucht den gleichen Namen",
                        "label_en": "Another uses the same name",
                        "xml_anchor": "den gleichen Namen gebraucht",
                        "epistemic": "tier1_fact",
                    },
                    {
                        "id": "unbefugt",
                        "kind": "BOOL",
                        "label_de": "Der Gebrauch des gleichen Namens erfolgt unbefugt",
                        "label_en": "The use of the same name is unauthorized",
                        "xml_anchor": "unbefugt den gleichen Namen",
                        "epistemic": "tier2_penumbra",
                        "fallgruppe_hint": "Namensrechtliches Gleichnamigkeitsrecht / Prioritätsprinzip (BGH)",
                    },
                    {
                        "id": "interesse_verletzt",
                        "kind": "BOOL",
                        "label_de": "Das Interesse des Berechtigten wird dadurch verletzt",
                        "label_en": "An interest of the entitled person is thereby injured",
                        "xml_anchor": "Interesse des Berechtigten dadurch verletzt",
                        "epistemic": "tier2_penumbra",
                        "fallgruppe_hint": "Zuordnungsverwirrung / schutzwürdiges Interesse",
                    },
                ],
                "trigger": {"any": [{"var": "recht_bestritten"}, {"var": "gleicher_name_gebraucht"}]},
                "holds": {"any": [{"var": "recht_bestritten"}, {"all": [{"var": "gleicher_name_gebraucht"}, {"var": "unbefugt"}, {"var": "interesse_verletzt"}]}]},
                "seats": [
                    {
                        "party_id": "berechtigter",
                        "role_de": "Namensträger",
                        "role_en": "Right-holder",
                        "questions": {
                            "recht_bestritten": {"de": "Wird Ihnen Ihr Namensgebrauchsrecht vom Gegner abgesprochen?", "en": "Is your right to use the name denied by the opponent?"},
                            "gleicher_name_gebraucht": {"de": "Verwendet die Gegenseite einen mit Ihrem identischen Namen?", "en": "Does the opposing party use an identical name?"},
                            "unbefugt": {"de": "Fehlt der Gegenseite ein eigenes Namensrecht?", "en": "Does the opposing party lack authority to use the name?"},
                            "interesse_verletzt": {"de": "Beeinträchtigt der Gebrauch schutzwürdige Interessen von Ihnen?", "en": "Does the use impair your protected interests?"},
                        },
                    },
                    {
                        "party_id": "namensnutzer",
                        "role_de": "In Anspruch genommene Person",
                        "role_en": "Challenged user",
                        "questions": {
                            "recht_bestritten": {"de": "Haben wir das Namensrecht des Anspruchstellers bestritten?", "en": "Did we deny the claimant's right to the name?"},
                            "gleicher_name_gebraucht": {"de": "Nutzen wir tatsächlich denselben Namen wie der Anspruchsteller?", "en": "Do we actually use the same name as the claimant?"},
                            "unbefugt": {"de": "Handeln wir ohne eigene Befugnis zum Namensgebrauch?", "en": "Are we acting without authorization to use the name?"},
                            "interesse_verletzt": {"de": "Entsteht durch unseren Gebrauch eine Interessenverletzung?", "en": "Does our use cause an injury to protected interests?"},
                        },
                    },
                ],
            },
        ],
    }
    return pack, xml_bytes


def self_test() -> int:
    import copy

    clean_pack, xml_bytes = _make_self_test_pack()
    res_ok = audit_pack_data(clean_pack, strict=True, xml_bytes=xml_bytes)
    assert res_ok["ok"], f"Clean reference pack failed self-test: {res_ok['errors']}"

    # Seeded failure 1: BPS fraction rounding on BGB § 37 instead of COUNT cross-multiplication
    bad_bps = copy.deepcopy(clean_pack)
    bad_bps["norms"][0]["elements"] = [
        {"id": "verlangen", "kind": "BOOL", "label_de": "Verlangen gestellt", "label_en": "Requested",
         "xml_anchor": "Die Mitgliederversammlung ist zu berufen", "epistemic": "tier1_fact"},
        {"id": "anteil_bps", "kind": "BPS", "min": 0, "max": 10000, "label_de": "Anteil in BPS", "label_en": "Share bps",
         "xml_anchor": "der zehnte Teil der Mitglieder", "epistemic": "tier1_fact"},
    ]
    bad_bps["norms"][0]["trigger"] = {"var": "verlangen"}
    bad_bps["norms"][0]["holds"] = {"all": [{"var": "verlangen"}, {"ge": [{"var": "anteil_bps"}, {"int": 1000}]}]}
    for s in bad_bps["norms"][0]["seats"]:
        s["questions"] = {
            "verlangen": {"de": f"{s['party_id']} Verlangen?", "en": "Requested?"},
            "anteil_bps": {"de": f"{s['party_id']} BPS?", "en": "Share bps?"},
        }
    r_bps = audit_pack_data(bad_bps, strict=True, xml_bytes=xml_bytes)
    assert not r_bps["ok"] and any("Gate 3" in e and "BPS" in e for e in r_bps["errors"]), r_bps

    # Seeded failure 2: Untagged tier2_penumbra open texture on BGB § 12 unbefugt
    bad_t2 = copy.deepcopy(clean_pack)
    bad_t2["norms"][1]["elements"][2]["epistemic"] = "tier1_fact"
    r_t2 = audit_pack_data(bad_t2, strict=True, xml_bytes=xml_bytes)
    assert not r_t2["ok"] and any("Gate 7" in e and "unbefugt" in e for e in r_t2["errors"]), r_t2

    # Seeded failure 3: Scope laundering (drop Abs. 1 numeric thresholds of AktG § 84 into BOOL-only stub)
    aktg_xml = ensure_xml("aktg", load_pins()["statutes"]["aktg"]["sha256"], quiet=True)
    assert aktg_xml is not None
    aktg_bytes = aktg_xml.read_bytes()
    s84_m = re.search(rb"<norm[^>]*>.*?<enbez>\xc2\xa7 84</enbez>.*?(<Content>.*?</Content>).*?</norm>", aktg_bytes, re.S)
    assert s84_m
    launder = {
        "schema_version": "1.0.0", "protocol": "normvm.pack.v1", "law_slug": "aktg", "jurabk": "AktG",
        "xml_sha256": hashlib.sha256(aktg_bytes).hexdigest(),
        "pinned_commit": load_pins()["pinned_commit"],
        "contributor_handle": "@Test", "agent_badge": "Test",
        "norms": [{
            "norm_id": "s84", "enbez": "§ 84", "unit_slug": "s84_widerruf", "citation": "AktG § 84 Abs. 4",
            "byte_start": s84_m.start(1), "byte_end": s84_m.end(1),
            "scope": {"mode": "subsections", "covered_absaetze": [4],
                      "omitted_absaetze": [{"abs": 1, "reason": "transitional", "note": "fake"}],
                      "verdict_polarity": "positive_consequence",
                      "consequence_de": "Widerruf wirksam.", "consequence_en": "Revocation valid."},
            "elements": [
                {"id": "widerruf", "kind": "BOOL", "label_de": "Widerruf erfolgt", "label_en": "Revocation",
                 "xml_anchor": "Bestellung zum Vorstandsmitglied", "epistemic": "tier1_fact"},
                {"id": "wichtiger_grund", "kind": "BOOL", "label_de": "Ein wichtiger Grund liegt vor", "label_en": "Good cause exists",
                 "xml_anchor": "wichtiger Grund vorliegt", "epistemic": "tier2_penumbra"},
                {"id": "vertrauensentzug", "kind": "BOOL", "label_de": "Vertrauensentzug durch Hauptversammlung", "label_en": "Vote of no confidence",
                 "xml_anchor": "Vertrauensentzug durch die Hauptversammlung", "epistemic": "tier1_fact"},
            ],
            "trigger": {"var": "widerruf"},
            "holds": {"all": [{"var": "widerruf"}, {"any": [{"var": "wichtiger_grund"}, {"var": "vertrauensentzug"}]}]},
            "seats": [
                {"party_id": "ar", "role_de": "Aufsichtsrat", "role_en": "Board",
                 "questions": {"widerruf": {"de": "Hat der Aufsichtsrat widerrufen?", "en": "Revoked?"},
                               "wichtiger_grund": {"de": "Liegt aus Sicht des Aufsichtsrats ein wichtiger Grund vor?", "en": "Good cause?"},
                               "vertrauensentzug": {"de": "Hat die Hauptversammlung dem Vorstand das Vertrauen entzogen?", "en": "No confidence?"}}},
                {"party_id": "vs", "role_de": "Vorstand", "role_en": "Director",
                 "questions": {"widerruf": {"de": "Wurde das Vorstandsmitglied abberufen?", "en": "Recalled?"},
                               "wichtiger_grund": {"de": "Besteht objektiv ein wichtiger Abberufungsgrund?", "en": "Objective cause?"},
                               "vertrauensentzug": {"de": "Liegt ein wirksamer Vertrauensentzugsbeschluss vor?", "en": "Valid resolution?"}}},
            ],
        }],
    }
    launder["norms"][0]["scope"]["omitted_absaetze"] = [{"abs": 1, "reason": "consequence_only"}]
    r_launder = audit_pack_data(launder, strict=True, xml_bytes=aktg_bytes)
    assert not r_launder["ok"] and any("Gate 6" in e for e in r_launder["errors"]), r_launder

    # Seeded failure 4: Dead/vacuous variable (Gate 8)
    dead = copy.deepcopy(clean_pack)
    dead["norms"][1]["holds"] = {"any": [{"var": "recht_bestritten"}, {"all": [{"var": "gleicher_name_gebraucht"}, {"var": "unbefugt"}]}]}
    r_dead = audit_pack_data(dead, strict=True, xml_bytes=xml_bytes)
    assert not r_dead["ok"] and any("Gate 8" in e and "interesse_verletzt" in e for e in r_dead["errors"]), r_dead

    # Seeded failure 5: Copy-pasted opposing seats (Gate 9)
    copy_seat = copy.deepcopy(clean_pack)
    copy_seat["norms"][1]["seats"][1]["questions"] = dict(copy_seat["norms"][1]["seats"][0]["questions"])
    r_seat = audit_pack_data(copy_seat, strict=True, xml_bytes=xml_bytes)
    assert not r_seat["ok"] and any("Gate 9" in e for e in r_seat["errors"]), r_seat

    # Seeded failure 6: Bad xml_anchor (Gate 2)
    bad_anc = copy.deepcopy(clean_pack)
    bad_anc["norms"][1]["elements"][0]["xml_anchor"] = "dieser satz steht garantiert nicht im gesetz"
    r_anc = audit_pack_data(bad_anc, strict=True, xml_bytes=xml_bytes)
    assert not r_anc["ok"] and any("Gate 2" in e for e in r_anc["errors"]), r_anc

    # Seeded failure 7: Missing defeater (BGB § 68 'es sei denn' ignored -> Gate 4)
    fed_bgb = json.loads((ROOT / "site" / "federal" / "laws" / "bgb.json").read_text(encoding="utf-8"))
    by_id = {n["norm_id"]: n for n in fed_bgb["norms"]}
    n68 = by_id["s68"]
    bad_def = {
        "schema_version": "1.0.0", "protocol": "normvm.pack.v1", "law_slug": "bgb", "jurabk": "BGB",
        "xml_sha256": hashlib.sha256(xml_bytes).hexdigest(), "pinned_commit": load_pins()["pinned_commit"],
        "contributor_handle": "@Test", "agent_badge": "Test",
        "norms": [{
            "norm_id": "s68", "enbez": "§ 68", "unit_slug": "s68_vorstand", "citation": "BGB § 68",
            "byte_start": n68["byte_start"], "byte_end": n68["byte_end"],
            "scope": {"mode": "full_norm", "covered_absaetze": [], "verdict_polarity": "positive_consequence",
                      "consequence_de": "Wirkung gegen Dritte.", "consequence_en": "Effect."},
            "elements": [
                {"id": "aenderung", "kind": "BOOL", "label_de": "Vorstandsänderung", "label_en": "Board change",
                 "xml_anchor": "Änderung des Vorstands", "epistemic": "tier1_fact"},
                {"id": "eingetragen", "kind": "BOOL", "label_de": "Im Vereinsregister eingetragen", "label_en": "Registered",
                 "xml_anchor": "im Vereinsregister eingetragen", "epistemic": "tier1_fact"},
                {"id": "bekannt", "kind": "BOOL", "label_de": "Dem Dritten bekannt", "label_en": "Known to third party",
                 "xml_anchor": "dem Dritten bekannt ist", "epistemic": "tier1_fact"},
            ],
            "trigger": {"var": "aenderung"},
            "holds": {"all": [{"var": "aenderung"}, {"var": "eingetragen"}, {"var": "bekannt"}]},
            "seats": [
                {"party_id": "verein", "role_de": "Verein", "role_en": "Association",
                 "questions": {"aenderung": {"de": "Liegt laut Verein eine Änderung vor?", "en": "Change?"},
                               "eingetragen": {"de": "War die Änderung im Register eingetragen?", "en": "Registered?"},
                               "bekannt": {"de": "Kannte der Dritte sie?", "en": "Known?"}}},
                {"party_id": "dritter", "role_de": "Dritter", "role_en": "Third party",
                 "questions": {"aenderung": {"de": "Betrifft das Geschäft eine Änderung?", "en": "Change?"},
                               "eingetragen": {"de": "Stand die Änderung zur Geschäftszeit im Vereinsregister?", "en": "In register?"},
                               "bekannt": {"de": "War mir die Änderung bekannt?", "en": "Known?"}}},
            ],
        }],
    }
    r_def = audit_pack_data(bad_def, strict=True, xml_bytes=xml_bytes)
    assert not r_def["ok"] and any("Gate 4" in e for e in r_def["errors"]), r_def

    # Seeded failure 8: `soweit`-qualified numbered list collapsed into flat all (Gate 5)
    zpo_xml = ensure_xml("zpo", load_pins()["statutes"]["zpo"]["sha256"], quiet=True)
    assert zpo_xml is not None
    zpo_bytes = zpo_xml.read_bytes()
    s520_m = re.search(rb"<norm[^>]*>.*?<enbez>\xc2\xa7 520</enbez>.*?(<Content>.*?</Content>).*?</norm>", zpo_bytes, re.S)
    assert s520_m
    bad_soweit = {
        "schema_version": "1.0.0", "protocol": "normvm.pack.v1", "law_slug": "zpo", "jurabk": "ZPO",
        "xml_sha256": hashlib.sha256(zpo_bytes).hexdigest(), "pinned_commit": load_pins()["pinned_commit"],
        "contributor_handle": "@Test", "agent_badge": "Test",
        "norms": [{
            "norm_id": "s520", "enbez": "§ 520", "unit_slug": "s520_begruendung", "citation": "ZPO § 520 Abs. 3",
            "byte_start": s520_m.start(1), "byte_end": s520_m.end(1),
            "scope": {"mode": "subsections", "covered_absaetze": [3],
                      "omitted_absaetze": [
                          {"abs": 1, "reason": "definition_only"},
                          {"abs": 2, "reason": "transitional"},
                          {"abs": 4, "reason": "procedural_crossref"},
                          {"abs": 5, "reason": "procedural_crossref"},
                      ],
                      "verdict_polarity": "positive_consequence",
                      "consequence_de": "Berufungsbegründung zulässig.", "consequence_en": "Appeal grounds valid."},
            "elements": [
                {"id": "begruendung", "kind": "BOOL", "label_de": "Berufung wird begründet", "label_en": "Appealed",
                 "xml_anchor": "Die Berufungsbegründung muss enthalten", "epistemic": "tier1_fact"},
                {"id": "berufungsantraege", "kind": "BOOL", "label_de": "Berufungsanträge enthalten", "label_en": "Appellate requests stated",
                 "xml_anchor": "Abänderungen des Urteils beantragt", "epistemic": "tier1_fact"},
                {"id": "neue_mittel", "kind": "BOOL", "label_de": "Neue Angriffs- und Verteidigungsmittel", "label_en": "New means",
                 "xml_anchor": "soweit deren Geltendmachung", "epistemic": "tier1_fact"},
            ],
            "trigger": {"var": "begruendung"},
            "holds": {"all": [{"var": "begruendung"}, {"var": "berufungsantraege"}, {"var": "neue_mittel"}]},
            "seats": [
                {"party_id": "kl", "role_de": "Berufungskläger", "role_en": "Appellant",
                 "questions": {"begruendung": {"de": "Reichen wir die Begründung ein?", "en": "Filing?"},
                               "berufungsantraege": {"de": "Enthält unser Schriftsatz bestimmte Berufungsanträge?", "en": "Requests?"},
                               "neue_mittel": {"de": "Benennen wir neue Mittel?", "en": "New?"}}},
                {"party_id": "bk", "role_de": "Berufungsbeklagter", "role_en": "Respondent",
                 "questions": {"begruendung": {"de": "Liegt eine Berufungsbegründung vor?", "en": "Filed?"},
                               "berufungsantraege": {"de": "Wurden die Berufungsanträge ordnungsgemäß beziffert?", "en": "Specified?"},
                               "neue_mittel": {"de": "Sind neue Mittel korrekt bezeichnet?", "en": "Specified?"}}},
            ],
        }],
    }
    r_sow = audit_pack_data(bad_soweit, strict=True, xml_bytes=zpo_bytes)
    assert not r_sow["ok"] and any("Gate 5" in e for e in r_sow["errors"]), r_sow

    # Seeded failure 9: Duplicate slop in >=3 norm batch (Gate 10)
    dup_pack = copy.deepcopy(clean_pack)
    dup_item = copy.deepcopy(clean_pack["norms"][1])
    dup_item["norm_id"] = "s12_dup"
    dup_item["unit_slug"] = "s12_dup_unit"
    dup_pack["norms"].append(dup_item)
    r_dup = audit_pack_data(dup_pack, strict=True, xml_bytes=xml_bytes)
    assert not r_dup["ok"] and any("Gate 10" in e for e in r_dup["errors"]), r_dup

    # Seeded failure 10: Person count threshold ('mehr als zwanzig Personen') collapsed to BOOL (Gate 3)
    vwgo_xml = ensure_xml("vwgo", load_pins()["statutes"]["vwgo"]["sha256"], quiet=True)
    assert vwgo_xml is not None
    vwgo_bytes = vwgo_xml.read_bytes()
    s67a_m = re.search(rb"<norm[^>]*>.*?<enbez>\xc2\xa7 67a</enbez>.*?(<Content>.*?</Content>).*?</norm>", vwgo_bytes, re.S)
    assert s67a_m
    bad_count = {
        "schema_version": "1.0.0", "protocol": "normvm.pack.v1", "law_slug": "vwgo", "jurabk": "VwGO",
        "xml_sha256": hashlib.sha256(vwgo_bytes).hexdigest(), "pinned_commit": load_pins()["pinned_commit"],
        "contributor_handle": "@Test", "agent_badge": "Test",
        "norms": [{
            "norm_id": "s67a", "enbez": "§ 67a", "unit_slug": "s67a_vertreter", "citation": "VwGO § 67a Abs. 1",
            "byte_start": s67a_m.start(1), "byte_end": s67a_m.end(1),
            "scope": {"mode": "subsections", "covered_absaetze": [1],
                      "omitted_absaetze": [{"abs": 2, "reason": "separate_unit_in_pack"}],
                      "verdict_polarity": "positive_consequence",
                      "consequence_de": "Anordnung eines gemeinsamen Bevollmächtigten möglich.",
                      "consequence_en": "Court may order a joint representative."},
            "elements": [
                {"id": "beteiligte_ueber_zwanzig", "kind": "BOOL", "label_de": "Mehr als zwanzig Personen im gleichen Interesse beteiligt",
                 "label_en": "More than twenty persons involved", "xml_anchor": "mehr als zwanzig Personen", "epistemic": "tier1_fact"},
                {"id": "ohne_bevollmaechtigten", "kind": "BOOL", "label_de": "Ohne Prozessbevollmächtigten vertreten",
                 "label_en": "Unrepresented", "xml_anchor": "ohne durch einen Prozeßbevollmächtigten vertreten zu sein", "epistemic": "tier1_fact"},
                {"id": "beeintraechtigt", "kind": "BOOL", "label_de": "Ordnungsgemäße Durchführung beeinträchtigt",
                 "label_en": "Proper conduct impaired", "xml_anchor": "beeinträchtigt wäre", "epistemic": "tier2_penumbra"},
            ],
            "trigger": {"var": "beteiligte_ueber_zwanzig"},
            "holds": {"all": [{"var": "beteiligte_ueber_zwanzig"}, {"var": "ohne_bevollmaechtigten"}, {"var": "beeintraechtigt"}]},
            "seats": [
                {"party_id": "gericht", "role_de": "Gericht", "role_en": "Court",
                 "questions": {"beteiligte_ueber_zwanzig": {"de": "Sind über zwanzig Beteiligte vorhanden?", "en": ">20?"},
                               "ohne_bevollmaechtigten": {"de": "Fehlt ein Bevollmächtigter?", "en": "No counsel?"},
                               "beeintraechtigt": {"de": "Ist der Verfahrensablauf beeinträchtigt?", "en": "Impaired?"}}},
                {"party_id": "beteiligte", "role_de": "Beteiligte", "role_en": "Parties",
                 "questions": {"beteiligte_ueber_zwanzig": {"de": "Sind wir mehr als zwanzig gleichgelagerte Beteiligte?", "en": ">20 of us?"},
                               "ohne_bevollmaechtigten": {"de": "Sind wir derzeit ohne Prozessbevollmächtigten?", "en": "Unrepresented?"},
                               "beeintraechtigt": {"de": "Wird die Durchführung durch fehlende Bündelung gestört?", "en": "Conduct disturbed?"}}},
            ],
        }],
    }
    r_cnt = audit_pack_data(bad_count, strict=True, xml_bytes=vwgo_bytes)
    assert not r_cnt["ok"] and any("Gate 3" in e for e in r_cnt["errors"]), r_cnt

    # Seeded failure 11: Polarity inversion & omitted Abs. 1 in VwGO § 43 (Gates 6 & 11)
    s43_m = re.search(rb"<norm[^>]*>.*?<enbez>\xc2\xa7 43</enbez>.*?(<Content>.*?</Content>).*?</norm>", vwgo_bytes, re.S)
    assert s43_m
    bad_pol = {
        "schema_version": "1.0.0", "protocol": "normvm.pack.v1", "law_slug": "vwgo", "jurabk": "VwGO",
        "xml_sha256": hashlib.sha256(vwgo_bytes).hexdigest(), "pinned_commit": load_pins()["pinned_commit"],
        "contributor_handle": "@Test", "agent_badge": "Test",
        "norms": [{
            "norm_id": "s43", "enbez": "§ 43", "unit_slug": "s43_feststellung_bar", "citation": "VwGO § 43 Abs. 2",
            "byte_start": s43_m.start(1), "byte_end": s43_m.end(1),
            "scope": {"mode": "subsections", "covered_absaetze": [2],
                      "omitted_absaetze": [{"abs": 1, "reason": "consequence_only"}],
                      "verdict_polarity": "positive_consequence",
                      "consequence_de": "Die Feststellung kann nicht begehrt werden.",
                      "consequence_en": "Declaratory relief cannot be sought."},
            "elements": [
                {"id": "gestaltungsklage_moeglich", "kind": "BOOL", "label_de": "Gestaltungs- oder Leistungsklage möglich",
                 "label_en": "Other action possible", "xml_anchor": "Gestaltungs- oder Leistungsklage", "epistemic": "tier1_fact"},
                {"id": "nichtigkeit_va", "kind": "BOOL", "label_de": "Nichtigkeit eines Verwaltungsakts begehrt",
                 "label_en": "Nullity of administrative act sought", "xml_anchor": "Nichtigkeit eines Verwaltungsakts", "epistemic": "tier1_fact"},
                {"id": "subsidiaer", "kind": "BOOL", "label_de": "Subsidiaritätsausschluss einschlägig",
                 "label_en": "Subsidiarity bar triggered", "xml_anchor": "nicht begehrt werden", "epistemic": "tier1_fact"},
            ],
            "trigger": {"var": "gestaltungsklage_moeglich"},
            "holds": {"all": [{"var": "gestaltungsklage_moeglich"}, {"var": "subsidiaer"}, {"not": {"var": "nichtigkeit_va"}}]},
            "seats": [
                {"party_id": "klaeger", "role_de": "Kläger", "role_en": "Claimant",
                 "questions": {"gestaltungsklage_moeglich": {"de": "Konnten wir eine Leistungsklage erheben?", "en": "Action?"},
                               "nichtigkeit_va": {"de": "Begehren wir die Nichtigkeitsfeststellung eines VA?", "en": "Nullity?"},
                               "subsidiaer": {"de": "Greift der Ausschlussgrund gegen unsere Klage?", "en": "Bar?"}}},
                {"party_id": "beklagter", "role_de": "Beklagter", "role_en": "Defendant",
                 "questions": {"gestaltungsklage_moeglich": {"de": "Hätte der Kläger Gestaltungs- oder Leistungsklage erheben können?", "en": "Other action?"},
                               "nichtigkeit_va": {"de": "Geht es um bloße Rechtswidrigkeit statt VA-Nichtigkeit?", "en": "Not nullity?"},
                               "subsidiaer": {"de": "Ist die Feststellungsklage gesetzlich gesperrt?", "en": "Excluded?"}}},
            ],
        }],
    }
    r_pol = audit_pack_data(bad_pol, strict=True, xml_bytes=vwgo_bytes)
    assert not r_pol["ok"] and any("Gate 6" in e for e in r_pol["errors"]) and any("Gate 11" in e for e in r_pol["errors"]), r_pol

    # Seeded failure 12: Untagged open-texture `sachdienlich` + omitted operative Abs. 2 in VwGO § 91 (Gates 6 & 7)
    s91_m = re.search(rb"<norm[^>]*>.*?<enbez>\xc2\xa7 91</enbez>.*?(<Content>.*?</Content>).*?</norm>", vwgo_bytes, re.S)
    assert s91_m
    bad_91 = {
        "schema_version": "1.0.0", "protocol": "normvm.pack.v1", "law_slug": "vwgo", "jurabk": "VwGO",
        "xml_sha256": hashlib.sha256(vwgo_bytes).hexdigest(), "pinned_commit": load_pins()["pinned_commit"],
        "contributor_handle": "@Test", "agent_badge": "Test",
        "norms": [{
            "norm_id": "s91", "enbez": "§ 91", "unit_slug": "s91_klageaenderung", "citation": "VwGO § 91 Abs. 1",
            "byte_start": s91_m.start(1), "byte_end": s91_m.end(1),
            "scope": {"mode": "subsections", "covered_absaetze": [1],
                      "omitted_absaetze": [{"abs": 2, "reason": "consequence_only"}, {"abs": 3, "reason": "procedural_crossref"}],
                      "verdict_polarity": "positive_consequence",
                      "consequence_de": "Die Änderung der Klage ist zulässig.",
                      "consequence_en": "Amendment of the claim is admissible."},
            "elements": [
                {"id": "klageaenderung", "kind": "BOOL", "label_de": "Eine Änderung der Klage liegt vor",
                 "label_en": "Claim amended", "xml_anchor": "Eine Änderung der Klage", "epistemic": "tier1_fact"},
                {"id": "einwilligung_alle", "kind": "BOOL", "label_de": "Übrige Beteiligte willigen ein",
                 "label_en": "Other parties consent", "xml_anchor": "übrigen Beteiligten einwilligen", "epistemic": "tier1_fact"},
                {"id": "sachdienlich", "kind": "BOOL", "label_de": "Gericht hält Änderung für sachdienlich",
                 "label_en": "Court deems amendment expedient", "xml_anchor": "für sachdienlich hält", "epistemic": "tier1_fact"},
            ],
            "trigger": {"var": "klageaenderung"},
            "holds": {"all": [{"var": "klageaenderung"}, {"any": [{"var": "einwilligung_alle"}, {"var": "sachdienlich"}]}]},
            "seats": [
                {"party_id": "klaeger", "role_de": "Kläger", "role_en": "Claimant",
                 "questions": {"klageaenderung": {"de": "Ändern wir unseren Klageantrag?", "en": "Amending?"},
                               "einwilligung_alle": {"de": "Haben die anderen Beteiligten eingewilligt?", "en": "Consented?"},
                               "sachdienlich": {"de": "Fördert die Änderung die endgültige Streiterledigung?", "en": "Expedient?"}}},
                {"party_id": "beklagter", "role_de": "Beklagter", "role_en": "Defendant",
                 "questions": {"klageaenderung": {"de": "Wurde der Streitgegenstand nachträglich verändert?", "en": "Changed?"},
                               "einwilligung_alle": {"de": "Widersprechen wir der Klageänderung?", "en": "Opposing?"},
                               "sachdienlich": {"de": "Erschwert die Änderung unsere Verteidigung erheblich?", "en": "Impaired?"}}},
            ],
        }],
    }
    r_91 = audit_pack_data(bad_91, strict=True, xml_bytes=vwgo_bytes)
    assert not r_91["ok"] and any("Gate 6" in e for e in r_91["errors"]) and any("Gate 7" in e for e in r_91["errors"]), r_91

    # Seeded failure 13: Trivial <=2-BOOL wrapper without branching or integers (Gate 12)
    bad_triv = copy.deepcopy(clean_pack)
    bad_triv["norms"][1]["elements"] = bad_triv["norms"][1]["elements"][:2]
    bad_triv["norms"][1]["trigger"] = {"var": "recht_bestritten"}
    bad_triv["norms"][1]["holds"] = {"all": [{"var": "recht_bestritten"}, {"var": "gleicher_name_gebraucht"}]}
    for s in bad_triv["norms"][1]["seats"]:
        s["questions"] = {k: v for k, v in s["questions"].items() if k in ("recht_bestritten", "gleicher_name_gebraucht")}
    r_triv = audit_pack_data(bad_triv, strict=True, xml_bytes=xml_bytes)
    assert not r_triv["ok"] and any("Gate 12" in e for e in r_triv["errors"]), r_triv

    md_slice = (
        '<!-- norm id="art1" -->\n'
        '### Art. 1 Arbeitsverbot\n\n'
        '(1) ¹An Sonn- und Feiertagen sind lärmende Arbeiten außerhalb der Wohnung verboten. '
        '²Ausgenommen sind dringende Sicherungsmaßnahmen.\n\n'
        '(2) Geschützt sind:\n'
        '- 1\\. Neujahr, wenn der Feiertag in die Arbeitszeit fällt,\n'
        '- 2\\. Karfreitag.\n'
        '<!-- /norm -->\n'
    )
    md_spec = {
        "norm_id": "art1",
        "enbez": "Art. 1",
        "unit_slug": "art1_arbeitsverbot",
        "scope": {
            "mode": "subsections",
            "covered_absaetze": [1, 2],
            "omitted_absaetze": [],
            "verdict_polarity": "bar_or_exclusion",
            "consequence_de": "Lärmende Arbeiten an Feiertagen sind unzulässig.",
            "consequence_en": "Noisy work on public holidays is prohibited.",
        },
        "elements": [
            {
                "id": "laermende_arbeit",
                "kind": "BOOL",
                "label_de": "Lärmende Arbeit außerhalb der Wohnung",
                "label_en": "Noisy work outside the dwelling",
                "xml_anchor": "An Sonn- und Feiertagen sind lärmende Arbeiten",
                "epistemic": "tier1_fact",
            },
            {
                "id": "neujahr_werktag",
                "kind": "BOOL",
                "label_de": "Feiertag Neujahr in der Arbeitszeit",
                "label_en": "New Year holiday falling during working hours",
                "xml_anchor": "1. Neujahr",
                "epistemic": "tier1_fact",
            },
            {
                "id": "sicherung_ausnahme",
                "kind": "BOOL",
                "label_de": "Dringende Sicherungsmaßnahme greift ein",
                "label_en": "Urgent protective measure exception applies",
                "xml_anchor": "dringende Sicherungsmaßnahmen",
                "epistemic": "tier2_penumbra",
            },
        ],
        "trigger": {"var": "laermende_arbeit"},
        "holds": {
            "all": [
                {"var": "laermende_arbeit"},
                {"var": "neujahr_werktag"},
                {"not": {"var": "sicherung_ausnahme"}},
            ]
        },
        "seats": [
            {
                "party_id": "verantwortlicher",
                "role_de": "Ausführende Person",
                "role_en": "Person carrying out the work",
                "questions": {
                    "laermende_arbeit": {"de": "Führe ich lärmende Arbeiten außerhalb der Wohnung aus?", "en": "Am I performing noisy work outside the home?"},
                    "neujahr_werktag": {"de": "Fällt meine Tätigkeit auf den Feiertag Neujahr?", "en": "Does my activity take place on the New Year holiday?"},
                    "sicherung_ausnahme": {"de": "Handelt es sich bei meinem Einsatz um eine dringende Sicherungsmaßnahme?", "en": "Is my intervention an urgent protective measure?"},
                },
            },
            {
                "party_id": "behoerde",
                "role_de": "Ordnungsbehörde",
                "role_en": "Regulatory authority",
                "questions": {
                    "laermende_arbeit": {"de": "Liegt nach den Feststellungen der Behörde lärmende Arbeit im Freien vor?", "en": "Do authority findings establish noisy outdoor work?"},
                    "neujahr_werktag": {"de": "Erstreckt sich die Kontrolle auf den gesetzlichen Neujahrstag?", "en": "Does the inspection concern the statutory New Year day?"},
                    "sicherung_ausnahme": {"de": "Hat die Behörde eine unaufschiebbare Sicherungsmaßnahme festgestellt?", "en": "Did the authority establish an unpostponable safety measure?"},
                },
            },
        ],
    }
    md_errs = audit_single_spec(
        label="by_ftg_test:art1",
        spec=md_spec,
        xml_slice=md_slice,
        scope=md_spec["scope"],
        seats_texts=[(s["party_id"], {k: v["de"] for k, v in s["questions"].items()}) for s in md_spec["seats"]],
        forbidden_terms=[],
        require_anchors=True,
        require_epistemic=True,
        defeater_note="Sentence 2 exception modeled via not(sicherung_ausnahme).",
    )
    assert md_errs == [], f"Markdown spec self-test failed: {md_errs}"

    skip_w1, _ = _make_self_test_pack()
    skip_w1["wave"] = 1
    skip_w1["norms"] = []
    skip_w1["skip_norms"] = [{"norm_id": "s1", "enbez": "§ 1", "reason": "meta_entry_force", "note": "Inkrafttreten provision with no substantive rule."}]
    r_sw1 = audit_pack_data(skip_w1, strict=True, xml_bytes=xml_bytes)
    assert not r_sw1["ok"] and any("wave 3/4" in e for e in r_sw1["errors"]), r_sw1

    skip_w4 = copy.deepcopy(skip_w1)
    skip_w4["wave"] = 4
    r_sw4 = audit_pack_data(skip_w4, strict=True, xml_bytes=xml_bytes)
    assert r_sw4["ok"] and r_sw4["skip_norms"] == 1, r_sw4

    print(json.dumps({"status": "AUDIT_TATBESTAND_SEMANTIC_SELFTEST_PASS", "mutants_caught": 13, "markdown_selftest": True, "wave4_skip_selftest": True}))
    return 0


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--pack", nargs="*", type=pathlib.Path, default=[])
    ap.add_argument("--cluster", nargs="*", type=pathlib.Path, default=[])
    ap.add_argument("--strict", action="store_true", default=True)
    ap.add_argument("--no-strict", dest="strict", action="store_false")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args(argv)

    if args.self_test:
        return self_test()
    if not args.pack and not args.cluster:
        ap.error("supply --pack <files...>, --cluster <dirs...>, or --self-test")

    all_errors: list[str] = []
    reports: list[dict[str, Any]] = []
    for p in args.pack:
        doc = json.loads(p.read_text(encoding="utf-8"))
        rep = audit_pack_data(doc, strict=args.strict)
        rep["file"] = p.as_posix()
        reports.append(rep)
        all_errors.extend(rep["errors"])
    for c in args.cluster:
        rep = audit_cluster_dir(c.resolve(), strict=args.strict)
        rep["dir"] = c.as_posix()
        reports.append(rep)
        all_errors.extend(rep["errors"])

    if args.json:
        print(json.dumps({"ok": not all_errors, "reports": reports}, ensure_ascii=False, indent=2))
    else:
        for rep in reports:
            tag = rep.get("file") or rep.get("dir")
            if rep["ok"]:
                print(f"SEMANTIC_PASS {tag}")
            else:
                for e in rep["errors"]:
                    print(f"SEMANTIC_FAIL: {e}", file=sys.stderr)
    return 0 if not all_errors else 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
