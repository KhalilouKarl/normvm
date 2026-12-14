#!/usr/bin/env python3
"""15-Gate Deterministic Semantic Faithfulness Auditor for NormVM Tatbestand Specs & Packs.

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
 13. Zero Wave 1/2 Skips & XML-Verified Wave 3/4 Skip Audits
 14. pack.v2 Remedies, Norm Refs, Tier-3 Structure & Fork Alignment
 15. Live Supervaluation Honesty & Z3 Division-by-Zero Safety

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

from verify_tatbestand import INT_KINDS, _parse_iso_date_val, generate_vectors, require_int_bounds  # noqa: E402
from xml_pins import ensure_xml, load_pins, pin_for  # noqa: E402

SEMANTIC_GATE_COUNT = 15

I64_MIN = -(2**63)
I64_MAX = 2**63 - 1
MAX_DEPTH = 48
MAX_NODES = 4096
MAX_ELEMENTS = 64

GATE_ERROR_CODES: dict[int, str] = {
    1: "GATE_1_XML_PIN",
    2: "GATE_2_XML_ANCHOR",
    3: "GATE_3_NUMERIC_UNIT",
    4: "GATE_4_DEFEATER",
    5: "GATE_5_SOWEIT_LIST",
    6: "GATE_6_SCOPE_ABSAETZE",
    7: "GATE_7_TIER2_PENUMBRA",
    8: "GATE_8_REACHABILITY",
    9: "GATE_9_SEATS_RDG",
    10: "GATE_10_ANTI_SLOP",
    11: "GATE_11_VERDICT_POLARITY",
    12: "GATE_12_ANTI_TRIVIALITY",
    13: "GATE_13_WAVE_SKIP",
    14: "GATE_14_V2_STRUCTURE",
    15: "GATE_15_SUPERVAL_DIVZERO",
}
_GATE_HEADER_RX = re.compile(r"Gate\s+([1-9]|1[0-5])\s*:")


def _infer_field_path(
    gate_num: int,
    msg: str,
    *,
    base_path: str = "$",
    elem_idx: dict[str, int] | None = None,
    rem_idx: dict[str, int] | None = None,
) -> str:
    eidx = elem_idx or {}
    ridx = rem_idx or {}
    if gate_num == 1:
        if "law_slug" in msg:
            return "$.law_slug"
        if "byte span" in msg:
            return f"{base_path}.byte_start"
        return "$.xml_sha256"
    if gate_num == 2:
        m = re.search(r"element '([^']+)'", msg)
        if m and m.group(1) in eidx:
            return f"{base_path}.elements[{eidx[m.group(1)]}].xml_anchor"
        return f"{base_path}.elements"
    if gate_num == 3:
        m = re.search(r"ISO_DATE element '([^']+)'", msg)
        if m and m.group(1) in eidx:
            return f"{base_path}.elements[{eidx[m.group(1)]}]"
        if "ISO_DATE literal" in msg or "money range" in msg:
            return f"{base_path}.holds"
        return f"{base_path}.elements"
    if gate_num in (4, 5, 12):
        return f"{base_path}.holds"
    if gate_num == 6:
        return f"{base_path}.scope"
    if gate_num == 7:
        m = re.search(r"element '([^']+)'", msg)
        if m and m.group(1) in eidx:
            return f"{base_path}.elements[{eidx[m.group(1)]}].epistemic"
        return f"{base_path}.elements"
    if gate_num == 8:
        m = re.search(r"element '([^']+)'", msg)
        if m and m.group(1) in eidx:
            return f"{base_path}.elements[{eidx[m.group(1)]}]"
        if "trigger" in msg:
            return f"{base_path}.trigger"
        return f"{base_path}.holds"
    if gate_num == 9:
        if "skip_norms" in msg:
            return "$.skip_norms"
        if "seat" in msg:
            return f"{base_path}.seats"
        return base_path
    if gate_num == 10:
        if "seat questions" in msg:
            return f"{base_path}.seats"
        if "element labels" in msg:
            return f"{base_path}.elements"
        return f"{base_path}.holds"
    if gate_num == 11:
        return f"{base_path}.scope.verdict_polarity"
    if gate_num == 13:
        m = re.search(r"skip_norms\[(\d+)\]", msg)
        if m:
            idx = m.group(1)
            if "note" in msg:
                return f"$.skip_norms[{idx}].note"
            if "reason" in msg:
                return f"$.skip_norms[{idx}].reason"
            if "norm_id" in msg:
                return f"$.skip_norms[{idx}].norm_id"
            if "enbez" in msg:
                return f"$.skip_norms[{idx}].enbez"
            return f"$.skip_norms[{idx}]"
        if "0 norms" in msg:
            return "$.norms"
        return "$.skip_norms"
    if gate_num == 14:
        m_ref = re.search(r"norm_refs\[(\d+)\]", msg)
        if m_ref:
            return f"{base_path}.norm_refs[{m_ref.group(1)}]"
        m_rem = re.search(r"remedy '([^']+)'", msg)
        if m_rem:
            if m_rem.group(1) in ridx:
                return f"{base_path}.remedies[{ridx[m_rem.group(1)]}]"
            return f"{base_path}.remedies"
        if "fork_id" in msg:
            return f"{base_path}.fork_ids"
        return f"{base_path}.tier3_structure"
    if gate_num == 15:
        m_rem = re.search(r"remedy '([^']+)'\s+(when_holds|when_negated)", msg)
        if m_rem:
            suffix = m_rem.group(2)
            if m_rem.group(1) in ridx:
                return f"{base_path}.remedies[{ridx[m_rem.group(1)]}].{suffix}"
            return f"{base_path}.remedies"
        if "tier2_penumbra" in msg:
            return f"{base_path}.elements"
        if "trigger" in msg:
            return f"{base_path}.trigger"
        return f"{base_path}.holds"
    return base_path


def _annotate_gate_error(
    err: str,
    *,
    base_path: str = "$",
    elem_idx: dict[str, int] | None = None,
    rem_idx: dict[str, int] | None = None,
) -> tuple[str, dict[str, str]]:
    """Attach a stable GATE_N_* error code and JSONPath field_path to a semantic audit error."""
    if "[GATE_" in err and " path=" in err:
        m_ex = re.search(r"Gate\s+([1-9]|1[0-5])\s+\[(GATE_[0-9]+_[A-Z0-9_]+)\s+path=(.+?)\]:", err)
        if m_ex:
            return err, {
                "gate_id": f"Gate {m_ex.group(1)}",
                "error_code": m_ex.group(2),
                "field_path": m_ex.group(3),
                "message": err,
            }
    m = _GATE_HEADER_RX.search(err)
    if not m:
        return err, {
            "gate_id": "Gate 0",
            "error_code": "GATE_0_STRUCTURAL",
            "field_path": base_path,
            "message": err,
        }
    gate_num = int(m.group(1))
    code = GATE_ERROR_CODES[gate_num]
    fpath = _infer_field_path(gate_num, err, base_path=base_path, elem_idx=elem_idx, rem_idx=rem_idx)
    annotated = err[: m.start()] + f"Gate {gate_num} [{code} path={fpath}]:" + err[m.end() :]
    return annotated, {
        "gate_id": f"Gate {gate_num}",
        "error_code": code,
        "field_path": fpath,
        "message": annotated,
    }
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
MONEY_RANGE_RX = re.compile(
    r"\b(\d{1,3}(?:[.\s\u00a0]\d{3})*(?:,\d{1,2})?|\d+(?:,\d{1,2})?)\s+bis\s+"
    r"(\d{1,3}(?:[.\s\u00a0]\d{3})*(?:,\d{1,2})?|\d+(?:,\d{1,2})?)\s*(?:Euro|EUR|Deutsche\s+Mark|DM)\b",
    re.I,
)
PER_UNIT_RATE_RX = re.compile(
    r"\bje\s+(?:angefangene[rn]?\s+|aufgewendete[rn]?\s+|begonnene[rn]?\s+)?"
    r"(?:Stunde|Tag|Woche|Monat|Jahr|Seite|Quadratmeter|Kilometer|Person)\b",
    re.I,
)


def _parse_eur_cents(num_str: str) -> int:
    clean = re.sub(r"[.\s\u00a0]", "", str(num_str))
    if "," in clean:
        whole, frac = clean.split(",", 1)
        frac = (frac + "00")[:2]
        return int(whole) * 100 + int(frac)
    return int(clean) * 100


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


def extract_numeric_signals(plain_text: str) -> dict[str, Any]:
    money_pct = NUM_MONEY_PCT_RX.findall(plain_text)
    durations = NUM_DURATION_RX.findall(plain_text)
    counts = NUM_COUNT_RX.findall(plain_text)
    fractions = FRACTION_RX.findall(plain_text)
    money_ranges: list[tuple[int, int, str]] = []
    for m in MONEY_RANGE_RX.finditer(plain_text):
        lo_c = _parse_eur_cents(m.group(1))
        hi_c = _parse_eur_cents(m.group(2))
        money_ranges.append((lo_c, hi_c, WS_RX.sub(" ", m.group(0)).strip()))
    per_unit_rates = [WS_RX.sub(" ", m.group(0)).strip() for m in PER_UNIT_RATE_RX.finditer(plain_text)]
    return {
        "money_pct": [WS_RX.sub(" ", x).strip() for x in money_pct],
        "durations": [WS_RX.sub(" ", x).strip() for x in durations],
        "counts": [WS_RX.sub(" ", x).strip() for x in counts],
        "fractions": [WS_RX.sub(" ", x).strip() for x in fractions],
        "money_ranges": money_ranges,
        "per_unit_rates": per_unit_rates,
    }


def _collect_ast_ints(expr: Any) -> set[int]:
    out: set[int] = set()
    def _walk(node: Any) -> None:
        if isinstance(node, dict):
            if "int" in node and isinstance(node["int"], int) and not isinstance(node["int"], bool):
                out.add(int(node["int"]))
            for v in node.values():
                _walk(v)
        elif isinstance(node, list):
            for it in node:
                _walk(it)
    _walk(expr)
    return out


def _collect_cmp_vars(expr: Any) -> set[str]:
    out: set[str] = set()

    def _walk_cmp(node: Any, in_cmp: bool) -> None:
        if isinstance(node, dict):
            if in_cmp and "var" in node and isinstance(node["var"], str):
                out.add(node["var"])
            for k, v in node.items():
                _walk_cmp(v, in_cmp or (k in CMP_OPS))
        elif isinstance(node, list):
            for it in node:
                _walk_cmp(it, in_cmp)

    _walk_cmp(expr, False)
    return out


def _is_trivial_flat_bool_all(spec: dict[str, Any]) -> bool:
    return (
        all(el.get("kind") == "BOOL" for el in spec.get("elements") or [])
        and (ast_ops(spec.get("trigger")) | ast_ops(spec["holds"])) <= {"var", "all"}
    )


def _single_key(obj: Any) -> tuple[str, Any]:
    if not isinstance(obj, dict) or len(obj) != 1:
        raise ValueError(f"expression object must have exactly one key, got {obj!r}")
    return next(iter(obj.items()))


def _div_floor(a: int, b: int) -> int:
    if b == 0:
        raise ValueError("division by zero")
    # Rust checked_div_euclid semantics
    q, r = divmod(a, b)
    if r != 0 and b < 0:
        q += 1
    return q


def _div_half_up(a: int, b: int) -> int:
    if b == 0:
        raise ValueError("division by zero")
    neg = (a < 0) ^ (b < 0)
    na, da = abs(a), abs(b)
    q0, rem = divmod(na, da)
    half_up = (rem >= da // 2) if (da % 2 == 0) else (rem > da // 2)
    mag = q0 + (1 if half_up else 0)
    return -mag if neg else mag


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
        elif k in ("add", "sub", "mul", "div_floor", "div_half_up", "min", "max"):
            if not isinstance(a, list) or len(a) != 2:
                raise ValueError(f"'{k}' expects 2 operands")
            chk_int(a[0], d + 1)
            chk_int(a[1], d + 1)
            if k in ("div_floor", "div_half_up") and isinstance(a[1], dict) and a[1].get("int") == 0:
                raise ValueError(f"'{k}' constant division by zero")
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
    for rem in spec.get("remedies") or []:
        chk_int(rem["when_holds"], 0)
        if rem.get("when_negated") is not None:
            chk_int(rem["when_negated"], 0)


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
        if k == "div_floor":
            return f"_i64(_df(({comp_int(a[0])}), ({comp_int(a[1])})))"
        if k == "div_half_up":
            return f"_i64(_dhu(({comp_int(a[0])}), ({comp_int(a[1])})))"
        if k == "min":
            return f"_i64(min(({comp_int(a[0])}), ({comp_int(a[1])})))"
        if k == "max":
            return f"_i64(max(({comp_int(a[0])}), ({comp_int(a[1])})))"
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
        f"lambda env, _vi=_vi, _i64=_i64, _b=_b, _df=_df, _dhu=_dhu: ('Holds' if ({holds_src}) else 'Negated') if ({trig_src}) else 'Silent'",
        "<tatbestand_spec>",
        "eval",
    )
    # Note: still evaluate holds when trigger is False so invalid int/overflow parity matches eval_spec_python
    if trig is not None:
        code = compile(
            f"lambda env, _vi=_vi, _i64=_i64, _b=_b, _df=_df, _dhu=_dhu: (lambda _eng, _hld: ('Holds' if _hld else 'Negated') if _eng else 'Silent')({trig_src}, {holds_src})",
            "<tatbestand_spec>",
            "eval",
        )
    return eval(code, {"__builtins__": {}, "min": min, "max": max}, {"_vi": _chk_int_val, "_i64": _chk_i64, "_b": bool, "_df": _div_floor, "_dhu": _div_half_up})


def eval_int_python(e: Any, env: dict[str, Any]) -> int:
    k, a = _single_key(e)
    if k == "var":
        v = env[a]
        if isinstance(v, bool) or not isinstance(v, int):
            raise ValueError(f"'{a}' must be int")
        return v
    if k == "int":
        return int(a)
    x, y = eval_int_python(a[0], env), eval_int_python(a[1], env)
    if k == "add":
        v = x + y
    elif k == "sub":
        v = x - y
    elif k == "mul":
        v = x * y
    elif k == "div_floor":
        v = _div_floor(x, y)
    elif k == "div_half_up":
        v = _div_half_up(x, y)
    elif k == "min":
        v = min(x, y)
    elif k == "max":
        v = max(x, y)
    else:
        raise ValueError(f"unknown int operator '{k}'")
    if not (I64_MIN <= v <= I64_MAX):
        raise ValueError("i64 overflow in kernel mirror")
    return v


def eval_spec_python(spec: dict[str, Any], env: dict[str, Any]) -> str:
    """Pure-Python exact mirror of crates/normvm-core/src/tatbestand.rs."""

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
        return CMP_OPS[k](eval_int_python(a[0], env), eval_int_python(a[1], env))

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

                def _z3_div_floor(x: Any, y: Any) -> Any:
                    return z3.If(y != 0, x / y, z3.IntVal(0))

                def _z3_div_half_up(x: Any, y: Any) -> Any:
                    neg = z3.Xor(x < 0, y < 0)
                    na = z3.If(x < 0, -x, x)
                    da = z3.If(y < 0, -y, y)
                    q0 = na / da
                    rem = na % da
                    up = z3.If(da % 2 == 0, rem >= da / 2, rem > da / 2)
                    mag = q0 + z3.If(up, 1, 0)
                    return z3.If(neg, -mag, mag)

                div_denoms: list[Any] = []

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
                    if k == "div_floor":
                        div_denoms.append(y)
                        return _z3_div_floor(x, y)
                    if k == "div_half_up":
                        div_denoms.append(y)
                        return _z3_div_half_up(x, y)
                    if k == "min":
                        return z3.If(x <= y, x, y)
                    if k == "max":
                        return z3.If(x >= y, x, y)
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
                        lo, hi = require_int_bounds(el)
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
                for denom in div_denoms:
                    solver.add(denom != 0)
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


@functools.lru_cache(maxsize=1)
def _load_fork_ids() -> set[str]:
    fpath = ROOT / "registers" / "forks.json"
    if not fpath.is_file():
        return set()
    doc = json.loads(fpath.read_text(encoding="utf-8"))
    out: set[str] = set()
    if isinstance(doc, dict):
        for entry in doc.get("forks", []):
            fid = entry.get("fork_id") or entry.get("id")
            if fid:
                out.add(str(fid))
    return out


@functools.lru_cache(maxsize=1)
def _load_known_law_slugs() -> set[str]:
    slugs: set[str] = set()
    for rel in ("data/federal_corpus_pins.json", "data/laender_corpus_pins.json"):
        p = ROOT / rel
        if p.is_file():
            doc = json.loads(p.read_text(encoding="utf-8"))
            slugs.update((doc.get("statutes") or {}).keys())
    return slugs


@functools.lru_cache(maxsize=256)
def _load_law_norm_meta(law_slug: str) -> dict[str, dict[str, Any]]:
    import gzip

    fed_json = ROOT / "site" / "federal" / "laws" / f"{law_slug}.json"
    if fed_json.is_file():
        doc = json.loads(fed_json.read_text(encoding="utf-8"))
        return {str(n["norm_id"]): n for n in doc.get("norms", []) if n.get("norm_id")}
    fed = ROOT / "site" / "federal" / "laws" / f"{law_slug}.json.gz"
    if fed.is_file():
        doc = json.loads(gzip.decompress(fed.read_bytes()).decode("utf-8"))
        return {str(n["norm_id"]): n for n in doc.get("norms", []) if n.get("norm_id")}
    states_dir = ROOT / "site" / "laender" / "states"
    if "_" in law_slug and states_dir.is_dir():
        st = law_slug.split("_", 1)[0]
        sp = states_dir / f"{st}.json.gz"
        if sp.is_file():
            doc = json.loads(gzip.decompress(sp.read_bytes()).decode("utf-8"))
            ldoc = (doc.get("laws") or {}).get(law_slug)
            if isinstance(ldoc, dict):
                return {str(n["norm_id"]): n for n in ldoc.get("norms", []) if n.get("norm_id")}
    return {}


@functools.lru_cache(maxsize=256)
def _load_law_norm_ids(law_slug: str) -> set[str]:
    return set(_load_law_norm_meta(law_slug).keys())


def _check_penumbra_ambiguity_z3(spec: dict[str, Any], penumbra_ids: list[str]) -> bool:
    """Return True if there exists a Tier-1 assignment where toggling penumbra_ids changes Holds vs not-Holds."""
    if not penumbra_ids:
        return True
    try:
        import z3  # type: ignore
    except Exception:
        return True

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

    div_denoms: list[Any] = []

    def _z(e: Any, syms: dict[str, Any]) -> Any:
        if isinstance(e, bool):
            return z3.BoolVal(e)
        k, a = _single_key(e)
        if k == "var":
            return syms[a]
        if k == "int":
            return z3.IntVal(int(a))
        if k == "not":
            return z3.Not(_z(a, syms))
        if k == "all":
            return z3.And(*[_z(sub, syms) for sub in a])
        if k == "any":
            return z3.Or(*[_z(sub, syms) for sub in a])
        x, y = _z(a[0], syms), _z(a[1], syms)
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
        return {"eq": x == y, "ne": x != y, "lt": x < y, "le": x <= y, "gt": x > y, "ge": x >= y}[k]

    solver = z3.Solver()
    solver.set("timeout", 1000)
    pen_set = set(penumbra_ids)
    s1: dict[str, Any] = {}
    s2: dict[str, Any] = {}
    for el in spec["elements"]:
        nid = el["id"]
        if el["kind"] == "BOOL":
            v1 = z3.Bool(f"{nid}_1")
            s1[nid] = v1
            s2[nid] = z3.Bool(f"{nid}_2") if nid in pen_set else v1
        else:
            lo, hi = require_int_bounds(el)
            sv = z3.Int(nid)
            solver.add(sv >= lo, sv <= hi)
            s1[nid] = sv
            s2[nid] = sv

    trig = spec.get("trigger")
    t1 = z3.BoolVal(True) if trig is None else _z(trig, s1)
    t2 = z3.BoolVal(True) if trig is None else _z(trig, s2)
    h1 = _z(spec["holds"], s1)
    h2 = _z(spec["holds"], s2)
    for d in div_denoms:
        solver.add(d != 0)
    solver.add(z3.And(t1, h1))
    solver.add(z3.Not(z3.And(t2, h2)))
    chk = solver.check()
    if chk == z3.unsat:
        return False
    return True


def _collect_div_denominators(expr: Any, out: list[Any] | None = None) -> list[Any]:
    if out is None:
        out = []
    if isinstance(expr, dict):
        for k, a in expr.items():
            if k in ("div_floor", "div_half_up") and isinstance(a, list) and len(a) == 2:
                out.append(a[1])
                _collect_div_denominators(a[0], out)
                _collect_div_denominators(a[1], out)
            else:
                _collect_div_denominators(a, out)
    elif isinstance(expr, list):
        for item in expr:
            _collect_div_denominators(item, out)
    return out


def supervaluate_penumbra_python(
    spec: dict[str, Any], base_env: dict[str, Any], penumbra_ids: list[str]
) -> set[str]:
    verdicts: set[str] = set()
    k = len(penumbra_ids)
    if k == 0:
        verdicts.add(eval_spec_python(spec, base_env))
        return verdicts
    if k <= 8:
        for bits in range(1 << k):
            env = dict(base_env)
            for idx, pid in enumerate(penumbra_ids):
                env[pid] = bool((bits >> idx) & 1)
            verdicts.add(eval_spec_python(spec, env))
            if len(verdicts) == 3:
                break
        return verdicts
    # Exact extremes + flips when k > 8
    candidates = [
        {pid: False for pid in penumbra_ids},
        {pid: True for pid in penumbra_ids},
    ]
    for pid in penumbra_ids:
        candidates.append({q: (q == pid) for q in penumbra_ids})
        candidates.append({q: (q != pid) for q in penumbra_ids})
    for assign in candidates:
        env = dict(base_env)
        env.update(assign)
        verdicts.add(eval_spec_python(spec, env))
    return verdicts


def _check_remedy_div_zero_z3(spec: dict[str, Any], expr: Any, require_holds: bool) -> str | None:
    denoms = _collect_div_denominators(expr)
    if not denoms:
        return None
    for d in denoms:
        if isinstance(d, dict) and list(d.keys()) == ["int"] and int(d["int"]) == 0:
            return "constant division by zero"
    try:
        import z3  # type: ignore
    except Exception:
        return None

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

    def _z(e: Any, syms: dict[str, Any]) -> Any:
        if isinstance(e, bool):
            return z3.BoolVal(e)
        k, a = _single_key(e)
        if k == "var":
            return syms[a]
        if k == "int":
            return z3.IntVal(int(a))
        if k == "not":
            return z3.Not(_z(a, syms))
        if k == "all":
            return z3.And(*[_z(sub, syms) for sub in a])
        if k == "any":
            return z3.Or(*[_z(sub, syms) for sub in a])
        x, y = _z(a[0], syms), _z(a[1], syms)
        if k == "add":
            return x + y
        if k == "sub":
            return x - y
        if k == "mul":
            return x * y
        if k == "div_floor":
            return _zdf(x, y)
        if k == "div_half_up":
            return _zdhu(x, y)
        if k == "min":
            return z3.If(x <= y, x, y)
        if k == "max":
            return z3.If(x >= y, x, y)
        return {"eq": x == y, "ne": x != y, "lt": x < y, "le": x <= y, "gt": x > y, "ge": x >= y}[k]

    base = z3.Solver()
    base.set("timeout", 1000)
    syms: dict[str, Any] = {}
    for el in spec["elements"]:
        nid = el["id"]
        if el["kind"] == "BOOL":
            syms[nid] = z3.Bool(nid)
        else:
            lo, hi = require_int_bounds(el)
            sv = z3.Int(nid)
            base.add(sv >= lo, sv <= hi)
            syms[nid] = sv
    trig = spec.get("trigger")
    if trig is not None:
        base.add(_z(trig, syms))
    holds_z = _z(spec["holds"], syms)
    base.add(holds_z if require_holds else z3.Not(holds_z))
    for d in denoms:
        base.push()
        base.add(_z(d, syms) == 0)
        if base.check() == z3.sat:
            return f"reachable division by zero on denominator {json.dumps(d)} model={base.model()}"
        base.pop()
    return None


def _find_iso_date_literal_errors(
    spec: dict[str, Any],
    remedies: list[dict[str, Any]] | None = None,
) -> list[str]:
    errs: list[str] = []
    iso_ids: set[str] = set()
    for el in spec.get("elements") or []:
        if el.get("kind") != "ISO_DATE":
            continue
        eid = str(el["id"])
        iso_ids.add(eid)
        for bkey in ("min", "max"):
            bval = el.get(bkey)
            if isinstance(bval, int) and not isinstance(bval, bool) and _parse_iso_date_val(int(bval)) is None:
                errs.append(f"Gate 3: ISO_DATE element '{eid}' has invalid Gregorian {bkey}={bval}")
    if not iso_ids:
        return errs

    def _has_iso_var(e: Any) -> bool:
        if isinstance(e, dict):
            if "var" in e and e["var"] in iso_ids:
                return True
            return any(_has_iso_var(v) for v in e.values())
        if isinstance(e, list):
            return any(_has_iso_var(x) for x in e)
        return False

    def _walk_cmp(e: Any) -> None:
        if isinstance(e, dict):
            for k, v in e.items():
                if k in CMP_OPS and isinstance(v, list) and len(v) == 2:
                    a, b = v[0], v[1]
                    for side_ref, side_lit in ((a, b), (b, a)):
                        if _has_iso_var(side_ref) and isinstance(side_lit, dict) and list(side_lit.keys()) == ["int"]:
                            lit = int(side_lit["int"])
                            if _parse_iso_date_val(lit) is None:
                                errs.append(f"Gate 3: invalid Gregorian ISO_DATE literal {lit} compared against {sorted(iso_ids)}")
                else:
                    _walk_cmp(v)
        elif isinstance(e, list):
            for x in e:
                _walk_cmp(x)

    _walk_cmp(spec.get("trigger"))
    _walk_cmp(spec.get("holds"))
    rem_list = remedies if remedies is not None else spec.get("remedies")
    if isinstance(rem_list, list):
        for rem in rem_list:
            if isinstance(rem, dict):
                _walk_cmp(rem.get("when_holds"))
                _walk_cmp(rem.get("when_negated"))
    return errs


def _check_expr_div_zero_z3(spec: dict[str, Any], expr: Any) -> str | None:
    if expr is None:
        return None
    denoms = _collect_div_denominators(expr)
    if not denoms:
        return None
    for d in denoms:
        if isinstance(d, dict) and list(d.keys()) == ["int"] and int(d["int"]) == 0:
            return "constant division by zero"
    try:
        import z3  # type: ignore
    except Exception:
        return None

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

    def _z(e: Any, syms: dict[str, Any]) -> Any:
        if isinstance(e, bool):
            return z3.BoolVal(e)
        k, a = _single_key(e)
        if k == "var":
            return syms[a]
        if k == "int":
            return z3.IntVal(int(a))
        if k == "add":
            return _z(a[0], syms) + _z(a[1], syms)
        if k == "sub":
            return _z(a[0], syms) - _z(a[1], syms)
        if k == "mul":
            return _z(a[0], syms) * _z(a[1], syms)
        if k == "div_floor":
            return _zdf(_z(a[0], syms), _z(a[1], syms))
        if k == "div_half_up":
            return _zdhu(_z(a[0], syms), _z(a[1], syms))
        if k == "min":
            x, y = _z(a[0], syms), _z(a[1], syms)
            return z3.If(x <= y, x, y)
        if k == "max":
            x, y = _z(a[0], syms), _z(a[1], syms)
            return z3.If(x >= y, x, y)
        raise ValueError(k)

    base = z3.Solver()
    base.set("timeout", 1000)
    syms: dict[str, Any] = {}
    for el in spec["elements"]:
        nid = el["id"]
        if el["kind"] == "BOOL":
            syms[nid] = z3.Bool(nid)
        else:
            lo, hi = require_int_bounds(el)
            sv = z3.Int(nid)
            base.add(sv >= lo, sv <= hi)
            syms[nid] = sv
    for d in denoms:
        base.push()
        base.add(_z(d, syms) == 0)
        if base.check() == z3.sat:
            return f"unguarded division by zero in boolean expression on {json.dumps(d)} model={base.model()}"
        base.pop()
    return None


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
    remedies: list[dict[str, Any]] | None = None,
    norm_refs: list[dict[str, Any]] | None = None,
    tier3_structure: dict[str, Any] | None = None,
    norm_tier: str | None = None,
    fork_ids: list[str] | None = None,
    protocol: str = "normvm.pack.v1",
    base_path: str = "$",
    skip_seats: bool = False,
) -> list[str]:
    """Run gates 2..15 on one norm/unit once its XML slice has already been SHA-verified."""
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

    # Gate 3: Numeric / duration / count / rational-fraction / range / per-unit coverage
    sigs = extract_numeric_signals(mod_space)
    kinds = [e["kind"] for e in spec["elements"]]
    int_count = sum(1 for k in kinds if k != "BOOL")
    all_num_hits = (
        sigs["money_pct"]
        + sigs["durations"]
        + sigs["counts"]
        + sigs["fractions"]
        + [r[2] for r in sigs["money_ranges"]]
        + sigs["per_unit_rates"]
    )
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
    if sigs["money_ranges"] and not non_numeric_reason.strip():
        ast_ints = _collect_ast_ints(spec.get("trigger")) | _collect_ast_ints(spec["holds"])
        for rem in (remedies or []):
            ast_ints |= _collect_ast_ints(rem.get("when_holds"))
            if rem.get("when_negated") is not None:
                ast_ints |= _collect_ast_ints(rem.get("when_negated"))
        if not all((lo in ast_ints and hi in ast_ints) for lo, hi, _ in sigs["money_ranges"]):
            sample_r = [r[2] for r in sigs["money_ranges"][:3]]
            errors.append(
                f"{label} Gate 3: statutory money range {sample_r} requires encoding both lower and upper bounds in AST"
            )
    if sigs["per_unit_rates"] and not non_numeric_reason.strip():
        has_mult_elem = any(k in {"COUNT", "DAYS", "MONTHS", "YEARS"} for k in kinds)
        all_ops = ast_ops(spec.get("trigger")) | ast_ops(spec["holds"])
        for rem in (remedies or []):
            all_ops |= ast_ops(rem.get("when_holds"))
            if rem.get("when_negated") is not None:
                all_ops |= ast_ops(rem.get("when_negated"))
        has_mult = has_mult_elem or ("mul" in all_ops)
        cmp_vars = _collect_cmp_vars(spec.get("trigger")) | _collect_cmp_vars(spec["holds"])
        has_explicit_rate_elem = (
            (not remedies)
            and (not sigs["money_ranges"])
            and any(
                el.get("kind") == "EUR_CENTS"
                and el.get("id") in cmp_vars
                and PER_UNIT_RATE_RX.search(str(el.get("xml_anchor", ""))) is not None
                for el in spec["elements"]
            )
        )
        if not has_mult and not has_explicit_rate_elem:
            errors.append(
                f"{label} Gate 3: per-unit statutory rate {sigs['per_unit_rates'][:3]} requires a unit multiplier element (COUNT/DAYS/MONTHS/YEARS) or 'mul' expression"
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
    sens_errs: list[str] = []
    sens_vectors: list[dict[str, Any]] = []
    spec_ast = dict(spec)
    if remedies is not None and "remedies" not in spec_ast:
        spec_ast["remedies"] = remedies
    try:
        sens_errs, _, sens_vectors = check_element_sensitivity(spec_ast)
        errors.extend(f"{label} {e}" for e in sens_errs)
    except Exception as exc:
        sens_errs = [str(exc)]
        errors.append(f"{label} Gate 8: invalid AST/evaluation: {exc}")

    # Gate 9: Opposing-seat distinctness & RDG compliance
    elem_ids = [e["id"] for e in spec["elements"]]
    elem_by_id = {e["id"]: e for e in spec["elements"]}
    if not skip_seats:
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

    # Gate 14: pack.v2 Remedies, Norm Refs, Tier-3 Structure & Fork Alignment
    if remedies:
        seen_rems: set[str] = set()
        for rem in remedies:
            rid = str(rem.get("id", ""))
            if not rid or rid in seen_rems:
                errors.append(f"{label} Gate 14: duplicate or missing remedy id '{rid}'")
            seen_rems.add(rid)
            anc = rem.get("xml_anchor")
            if require_anchors and not (isinstance(anc, str) and len(anc.strip()) >= 3):
                errors.append(f"{label} Gate 14: remedy '{rid}' missing xml_anchor")
            elif isinstance(anc, str) and anc.strip():
                na = normalize_for_anchor(anc)
                if na not in full_norm and na not in full_norm_tight:
                    errors.append(f"{label} Gate 14: remedy '{rid}' xml_anchor not found verbatim in slice: {anc!r}")

    if norm_refs:
        known_slugs = _load_known_law_slugs()
        for idx_ref, nref in enumerate(norm_refs):
            tslug = str(nref.get("target_law_slug", ""))
            tnid = str(nref.get("target_norm_id", "")).strip()
            anc = nref.get("xml_anchor")
            if known_slugs and tslug not in known_slugs:
                errors.append(f"{label} Gate 14: norm_refs[{idx_ref}] unknown target_law_slug '{tslug}'")
            elif tnid:
                target_nids = _load_law_norm_ids(tslug)
                if target_nids and tnid not in target_nids:
                    errors.append(f"{label} Gate 14: norm_refs[{idx_ref}] unknown target_norm_id '{tnid}' in '{tslug}'")
            else:
                errors.append(f"{label} Gate 14: norm_refs[{idx_ref}] empty target_norm_id")
            if require_anchors and not (isinstance(anc, str) and len(anc.strip()) >= 3):
                errors.append(f"{label} Gate 14: norm_refs[{idx_ref}] missing xml_anchor")
            elif isinstance(anc, str) and anc.strip():
                na = normalize_for_anchor(anc)
                if na not in full_norm and na not in full_norm_tight:
                    errors.append(f"{label} Gate 14: norm_refs[{idx_ref}] xml_anchor not found verbatim in slice: {anc!r}")
            if "bind_elem_id" in nref and nref.get("bind_elem_id") is not None:
                beid = nref.get("bind_elem_id")
                if not isinstance(beid, str) or not beid.strip() or beid not in elem_by_id:
                    errors.append(f"{label} Gate 14: norm_refs[{idx_ref}] unknown bind_elem_id '{beid}'")
                elif str(nref.get("relation", "")) in ("requires", "excludes", "analogous") and elem_by_id[beid]["kind"] != "BOOL":
                    errors.append(
                        f"{label} Gate 14: norm_refs[{idx_ref}] relation '{nref.get('relation')}' requires BOOL bind_elem_id '{beid}'"
                    )

    if fork_ids:
        known_forks = _load_fork_ids()
        if known_forks:
            for fid in fork_ids:
                if fid not in known_forks:
                    errors.append(f"{label} Gate 14: unknown fork_id '{fid}' (not in registers/forks.json)")

    if norm_tier == "tier3_balancing" and protocol == "normvm.pack.v2" and not tier3_structure:
        errors.append(f"{label} Gate 14: norm_tier='tier3_balancing' in pack.v2 requires tier3_structure")

    if tier3_structure is not None:
        mode = tier3_structure.get("mode")
        for fgroup in ("pro_factors", "con_factors"):
            flist = tier3_structure.get(fgroup) or []
            if len(flist) >= 30:
                errors.append(f"{label} Gate 14: tier3_structure.{fgroup} has {len(flist)} factors >= 30 limit")
            for fid in flist:
                if fid not in elem_by_id:
                    errors.append(f"{label} Gate 14: tier3_structure.{fgroup} references unknown element '{fid}'")
        if mode == "alexy_balancing":
            if not (tier3_structure.get("pro_factors") and tier3_structure.get("con_factors")):
                errors.append(f"{label} Gate 14: alexy_balancing requires non-empty pro_factors and con_factors")
            if not str(tier3_structure.get("balancing_rule_de", "")).strip():
                errors.append(f"{label} Gate 14: alexy_balancing requires balancing_rule_de")
        elif mode == "rosenberg_burden":
            ros = tier3_structure.get("rosenberg") or {}
            for rk in ("claim", "presumption", "rebuttal"):
                rv = ros.get(rk)
                if not rv or rv not in elem_by_id:
                    errors.append(f"{label} Gate 14: rosenberg_burden.{rk} references unknown element '{rv}'")
        elif mode == "atypik_ventil":
            vid = tier3_structure.get("atypik_ventil_id")
            if not vid or vid not in elem_by_id or elem_by_id[vid]["kind"] != "BOOL":
                errors.append(f"{label} Gate 14: atypik_ventil_id '{vid}' must reference a declared BOOL element")
        elif mode == "horty_precedent":
            if not (tier3_structure.get("balancing_rule_de") or tier3_structure.get("pro_factors") or tier3_structure.get("con_factors")):
                errors.append(f"{label} Gate 14: horty_precedent requires balancing_rule_de or pro_factors/con_factors")

    # Gate 15: Live supervaluation honesty on tier2_penumbra + finite remedy / Z3 div-by-zero checks
    ev_v = compile_spec_evaluator(spec) if (sens_vectors and not sens_errs) else None
    penumbra_ids = [e["id"] for e in spec["elements"] if e.get("kind") == "BOOL" and e.get("epistemic") == "tier2_penumbra"]
    if penumbra_ids and sens_vectors and not sens_errs and ev_v is not None:
        tier1_ids = [e["id"] for e in spec["elements"] if e["id"] not in set(penumbra_ids)]
        seen_t1: set[tuple[Any, ...]] = set()
        ambig_found = False
        holds_candidates = [v for v in sens_vectors if ev_v(v) == "Holds"]
        other_candidates = [v for v in sens_vectors if ev_v(v) != "Holds"]
        for v in holds_candidates + other_candidates[:16]:
            t1_key = tuple(v[tid] for tid in tier1_ids)
            if t1_key in seen_t1:
                continue
            seen_t1.add(t1_key)
            sv = supervaluate_penumbra_python(spec, v, penumbra_ids)
            if "Holds" in sv and len(sv) >= 2:
                ambig_found = True
                break
            if len(seen_t1) >= 64:
                break
        if not ambig_found:
            ambig_found = _check_penumbra_ambiguity_z3(spec, penumbra_ids)
        if not ambig_found:
            errors.append(
                f"{label} Gate 15: tier2_penumbra elements {penumbra_ids} never yield PendingPenumbra overlapping Holds under supervaluation"
            )

    if remedies and sens_vectors and not sens_errs and ev_v is not None:
        holds_envs: list[dict[str, Any]] = []
        neg_envs: list[dict[str, Any]] = []
        for v in sens_vectors:
            vd = ev_v(v)
            if vd == "Holds" and len(holds_envs) < 16:
                holds_envs.append(v)
            elif vd == "Negated" and len(neg_envs) < 16:
                neg_envs.append(v)
            if len(holds_envs) >= 16 and len(neg_envs) >= 16:
                break
        for rem in remedies:
            rid = str(rem.get("id", "?"))
            for env in holds_envs:
                try:
                    _chk_i64(eval_int_python(rem["when_holds"], env))
                except Exception as exc:
                    errors.append(f"{label} Gate 15: remedy '{rid}' when_holds failed on Holds input: {exc}")
                    break
            dz_h = _check_remedy_div_zero_z3(spec, rem["when_holds"], require_holds=True)
            if dz_h:
                errors.append(f"{label} Gate 15: remedy '{rid}' when_holds {dz_h}")
            if rem.get("when_negated") is not None:
                for env in neg_envs:
                    try:
                        _chk_i64(eval_int_python(rem["when_negated"], env))
                    except Exception as exc:
                        errors.append(f"{label} Gate 15: remedy '{rid}' when_negated failed on Negated input: {exc}")
                        break
                dz_n = _check_remedy_div_zero_z3(spec, rem["when_negated"], require_holds=False)
                if dz_n:
                    errors.append(f"{label} Gate 15: remedy '{rid}' when_negated {dz_n}")

    for iso_err in _find_iso_date_literal_errors(spec, remedies):
        errors.append(f"{label} {iso_err}")

    if spec.get("trigger") is not None:
        dz_t = _check_expr_div_zero_z3(spec, spec["trigger"])
        if dz_t:
            errors.append(f"{label} Gate 15: trigger {dz_t}")
    dz_h_expr = _check_expr_div_zero_z3(spec, spec["holds"])
    if dz_h_expr:
        errors.append(f"{label} Gate 15: holds {dz_h_expr}")

    elem_idx = {str(e["id"]): i for i, e in enumerate(spec.get("elements") or []) if "id" in e}
    rem_idx = {str(r["id"]): i for i, r in enumerate(remedies or []) if "id" in r}
    return [
        _annotate_gate_error(e, base_path=base_path, elem_idx=elem_idx, rem_idx=rem_idx)[0]
        for e in errors
    ]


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
SINGLE_LINE_CONTROL_RX = re.compile(r"[\x00-\x1f\x7f-\x9f\u2028\u2029]")


def audit_pack_data(
    pack: dict[str, Any],
    *,
    strict: bool = True,
    xml_bytes: bytes | None = None,
    ast_only: bool = False,
) -> dict[str, Any]:
    """Audit an in-memory normvm.pack.v1/v2 dict across all 15 gates."""
    forbidden = list(_load_rdg_terms())
    rdg_rx = _load_rdg_rx()
    errors: list[str] = []
    law = pack["law_slug"]
    sha = pack["xml_sha256"]

    pin = pin_for(law)
    if not pin:
        msg, diag = _annotate_gate_error(f"Gate 1: unknown law_slug '{law}'", base_path="$")
        return {"ok": False, "law_slug": law, "norms": 0, "errors": [msg], "diagnostics": [diag]}
    if pin["sha256"] != sha:
        msg, diag = _annotate_gate_error("Gate 1: pack xml_sha256 != pinned sha256", base_path="$")
        return {"ok": False, "law_slug": law, "norms": 0, "errors": [msg], "diagnostics": [diag]}

    if xml_bytes is None:
        xml_path = ensure_xml(law, sha, quiet=True)
        if xml_path is None:
            msg, diag = _annotate_gate_error(f"Gate 1: failed to fetch pinned XML for '{law}'", base_path="$")
            return {"ok": False, "law_slug": law, "norms": 0, "errors": [msg], "diagnostics": [diag]}
        st = xml_path.stat()
        ckey = (law, sha)
        cached = _XML_BYTES_CACHE.get(ckey)
        if cached and cached[0] == st.st_mtime_ns and cached[1] == st.st_size:
            xml_bytes = cached[2]
        else:
            xml_bytes = xml_path.read_bytes()
            if hashlib.sha256(xml_bytes).hexdigest() != sha:
                msg, diag = _annotate_gate_error("Gate 1: disk XML sha mismatch", base_path="$")
                return {"ok": False, "law_slug": law, "norms": 0, "errors": [msg], "diagnostics": [diag]}
            _XML_BYTES_CACHE[ckey] = (st.st_mtime_ns, st.st_size, xml_bytes)
    else:
        actual_sha = hashlib.sha256(xml_bytes).hexdigest()
        if actual_sha != sha:
            msg, diag = _annotate_gate_error("Gate 1: disk XML sha mismatch", base_path="$")
            return {"ok": False, "law_slug": law, "norms": 0, "errors": [msg], "diagnostics": [diag]}

    norms = pack.get("norms", [])
    skip_norms = pack.get("skip_norms") or []
    if rdg_rx is not None and skip_norms:
        skip_blob = json.dumps(skip_norms, ensure_ascii=False).lower()
        m_skip_rdg = rdg_rx.search(skip_blob)
        if m_skip_rdg is not None:
            errors.append(f"{law} Gate 9: skip_norms contains forbidden RDG/StBerG phrase '{m_skip_rdg.group(0)}'")

    wave = pack.get("wave")
    if wave is None and isinstance(pack.get("batch_id"), str):
        mw = re.search(r"_w([1-4])_", pack["batch_id"])
        if mw:
            wave = int(mw.group(1))

    # Gate 13: Zero un-audited auto-skips in Wave 1/2; verified >=20-char note, valid norm_id, and XML-verified reason in Wave 3/4
    if skip_norms:
        if wave not in (3, 4):
            errors.append(
                f"{law} Gate 13: skip_norms forbidden for wave={wave!r} (only wave 3/4 completeness packs may audit skips)"
            )
        law_norm_ids = _load_law_norm_ids(law)
        law_norm_meta = _load_law_norm_meta(law)
        allowed_skip_reasons = {
            "meta_entry_force",
            "repealed",
            "delegation_vo",
            "definition_only",
            "procedural_housekeeping",
            "tier3_pure_balancing",
        }
        seen_skip_ids: set[str] = set()
        norm_id_set = {str(n.get("norm_id", "")) for n in norms}
        xml_text_cache = xml_bytes.decode("utf-8", errors="replace") if xml_bytes else ""
        for s_idx, sk in enumerate(skip_norms):
            nid = str(sk.get("norm_id", "")).strip()
            enbez = str(sk.get("enbez", "")).strip()
            reason = str(sk.get("reason", "")).strip()
            note = str(sk.get("note", "")).strip()
            if not nid:
                errors.append(f"{law} Gate 13: skip_norms[{s_idx}] missing norm_id")
            elif nid in seen_skip_ids or nid in norm_id_set:
                errors.append(f"{law} Gate 13: duplicate norm_id '{nid}' in skip_norms")
            seen_skip_ids.add(nid)
            if law_norm_ids and nid and nid not in law_norm_ids:
                errors.append(f"{law} Gate 13: skip_norms[{s_idx}] norm_id '{nid}' not in pinned law '{law}'")
            if not enbez:
                errors.append(f"{law} Gate 13: skip_norms[{s_idx}] missing enbez")
            if reason not in allowed_skip_reasons:
                errors.append(f"{law} Gate 13: skip_norms[{s_idx}] invalid reason '{reason}' for {nid or '?'}")
            if len(note) < 20:
                errors.append(
                    f"{law} Gate 13: skip_norms[{s_idx}] missing >=20-char rationale note for {nid or '?'}"
                )
            if reason in allowed_skip_reasons and nid:
                meta_rec = law_norm_meta.get(nid)
                sk_xml = ""
                sk_title = str((meta_rec or {}).get("titel", ""))
                sk_nums = list((meta_rec or {}).get("xml_numbers") or [])
                if meta_rec and isinstance(meta_rec.get("byte_start"), int) and isinstance(meta_rec.get("byte_end"), int) and xml_bytes:
                    bs = int(meta_rec["byte_start"])
                    be = int(meta_rec["byte_end"])
                    if 0 <= bs < be <= len(xml_bytes):
                        sk_xml = xml_bytes[bs:be].decode("utf-8", errors="replace")
                elif xml_text_cache and enbez:
                    m_blk = re.search(
                        rf"<norm\b[^>]*>(?:(?!<norm\b).)*?<enbez>\s*{re.escape(enbez)}\s*</enbez>.*?</norm>",
                        xml_text_cache,
                        re.S,
                    )
                    if m_blk:
                        sk_xml = m_blk.group(0)
                if not sk_xml:
                    errors.append(
                        f"{law} Gate 13: skip_norms[{s_idx}] '{nid}' XML slice could not be located to verify reason='{reason}'"
                    )
                else:
                    sk_plain, _ = strip_xml_variants(sk_xml)
                    sk_all = f"{enbez} {sk_title} {sk_plain}"
                    sk_ext = extract_numeric_signals(sk_plain)
                    has_concrete = bool(
                        sk_nums
                        or sk_ext["money_pct"]
                        or sk_ext["money_ranges"]
                        or sk_ext["per_unit_rates"]
                        or sk_ext["durations"]
                        or sk_ext["counts"]
                        or sk_ext["fractions"]
                    )
                    reason_ok = False
                    if reason == "meta_entry_force":
                        reason_ok = bool(
                            re.search(
                                r"\b(?:in\s+kraft|außer\s+kraft|außerkraft|inkrafttreten|außerkrafttreten|"
                                r"berlin-?klausel|überleitungsgesetz|neufassung|schlussformel|eingangsformel|verkündung|übergangs)\b",
                                sk_all,
                                re.I,
                            )
                        ) and not has_concrete and not BAR_CONSEQUENCE_RX.search(sk_plain) and len(sk_plain) <= 600 and not DT_RX.search(sk_xml)
                    elif reason == "repealed":
                        reason_ok = bool(
                            re.search(
                                r"\b(?:weggefallen|aufgehoben|gegenstandslos|entfällt|nicht\s+mehr\s+anzuwenden)\b",
                                sk_all,
                                re.I,
                            )
                        ) and not has_concrete and not BAR_CONSEQUENCE_RX.search(sk_plain) and len(sk_plain) <= 600 and not DT_RX.search(sk_xml)
                    elif reason == "delegation_vo":
                        reason_ok = (
                            bool(DELEGATION_ABS_RX.search(sk_all))
                            and not has_concrete
                            and not BAR_CONSEQUENCE_RX.search(sk_plain)
                            and not DT_RX.search(sk_xml)
                        )
                    elif reason == "definition_only":
                        reason_ok = bool(
                            re.search(
                                r"\b(?:im\s+sinne\s+dies(?:es|er)|begriffsbestimmung|bedeutet|sind\s+im\s+sinne)\b",
                                sk_all,
                                re.I,
                            )
                        ) and not has_concrete and not BAR_CONSEQUENCE_RX.search(sk_plain)
                    elif reason == "procedural_housekeeping":
                        reason_ok = bool(
                            re.search(
                                r"\b(?:bekanntmachung|unterrichtung|bericht|statistik|formular|vordruck|"
                                r"geschäftsordnung|mitteilung|bekannt\s+zu\s+machen|amtlich(?:es|en)?\s+blatt|bundesanzeiger)\b",
                                sk_all,
                                re.I,
                            )
                        ) and not has_concrete and not BAR_CONSEQUENCE_RX.search(sk_plain) and not DT_RX.search(sk_xml)
                    elif reason == "tier3_pure_balancing":
                        reason_ok = bool(
                            OPEN_TEXTURE_RX.search(sk_all)
                            or re.search(
                                r"\b(?:abwägung|verhältnismäßig|ermessen|grundsatz|zweck\s+dieses|zielsetzung|präambel|billigkeit)\b",
                                sk_all,
                                re.I,
                            )
                        ) and not has_concrete and not sk_ext["durations"] and not sk_ext["counts"] and not sk_ext["fractions"] and not BAR_CONSEQUENCE_RX.search(sk_plain)
                    if not reason_ok:
                        errors.append(
                            f"{law} Gate 13: skip_norms[{s_idx}] '{nid}' claim reason='{reason}' contradicted by XML slice (title={sk_title!r}, concrete={has_concrete})"
                        )

    if not norms:
        if wave not in (3, 4):
            if not any("wave 3/4" in e for e in errors):
                errors.append(f"{law} Gate 13: pack has 0 norms (only wave 3/4 completeness packs may be skip-only)")
            ann_pairs = [_annotate_gate_error(e, base_path="$") for e in errors]
            return {
                "ok": False,
                "law_slug": law,
                "norms": 0,
                "errors": [a for a, _ in ann_pairs],
                "diagnostics": [d for _, d in ann_pairs],
            }
        if not skip_norms:
            msg, diag = _annotate_gate_error("pack has 0 norms and 0 skip_norms", base_path="$.norms")
            return {"ok": False, "law_slug": law, "norms": 0, "errors": [msg], "diagnostics": [diag]}
        ann_pairs = [_annotate_gate_error(e, base_path="$") for e in errors]
        return {
            "ok": len(ann_pairs) == 0,
            "law_slug": law,
            "norms": 0,
            "skip_norms": len(skip_norms),
            "errors": [a for a, _ in ann_pairs],
            "diagnostics": [d for _, d in ann_pairs],
        }

    # Track sibling unit coverage for norms split across multiple units in the same pack
    covered_by_norm: dict[str, set[int]] = {}
    for item in norms:
        nid = item["norm_id"]
        covered_by_norm.setdefault(nid, set()).update(item["scope"].get("covered_absaetze") or [])

    unit_slugs: set[str] = set()
    ast_fps: list[tuple[str, str, str, bool, int]] = []
    seat_fps: dict[str, str] = {}
    protocol = str(pack.get("protocol", "normvm.pack.v1"))

    for norm_idx, item in enumerate(norms):
        norm_base = f"$.norms[{norm_idx}]"
        uid = f"{law}/{item['unit_slug']}"
        if item["unit_slug"] in unit_slugs:
            errors.append(f"{uid}: duplicate unit_slug in pack")
        unit_slugs.add(item["unit_slug"])

        citation = item.get("citation")
        if not isinstance(citation, str) or len(citation.strip()) < 3 or SINGLE_LINE_CONTROL_RX.search(citation):
            errors.append(
                f"{uid} Gate 1: citation must be a single-line string without line breaks or control characters: {citation!r}"
            )

        bs, be = int(item["byte_start"]), int(item["byte_end"])
        if not (0 <= bs < be <= len(xml_bytes)):
            errors.append(_annotate_gate_error(f"{uid} Gate 1: invalid byte span {bs}..{be} (xml len={len(xml_bytes)})", base_path=norm_base)[0])
            continue
        xml_slice = xml_bytes[bs:be].decode("utf-8", errors="strict")

        # Validate pack JSON text against forbidden RDG terms too
        if rdg_rx is not None:
            item_blob = json.dumps(item, ensure_ascii=False).lower()
            m_rdg = rdg_rx.search(item_blob)
            if m_rdg is not None:
                errors.append(_annotate_gate_error(f"{uid} Gate 9: forbidden RDG/StBerG phrase '{m_rdg.group(0)}'", base_path=norm_base)[0])

        spec: dict[str, Any] = {"elements": item["elements"], "trigger": item.get("trigger"), "holds": item["holds"]}
        if item.get("remedies") is not None:
            spec["remedies"] = item["remedies"]
        seats_texts = [] if ast_only else [
            (s["party_id"], {eid: q["de"] for eid, q in s["questions"].items()})
            for s in (item.get("seats") or [])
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
            remedies=item.get("remedies"),
            norm_refs=item.get("norm_refs"),
            tier3_structure=item.get("tier3_structure"),
            norm_tier=item.get("norm_tier"),
            fork_ids=item.get("fork_ids"),
            protocol=protocol,
            base_path=norm_base,
            skip_seats=ast_only,
        )
        errors.extend(errs)

        # Collect Gate 10 anti-slop fingerprints
        fp = canonical_ast_fingerprint(spec)
        ast_fps.append((uid, item["norm_id"], fp, _is_trivial_flat_bool_all(spec), norm_idx))
        if not ast_only and len(norms) >= 3:
            s0_norm = " | ".join(normalize_text_for_dup(q["de"]) for q in item["seats"][0]["questions"].values())
            if s0_norm in seat_fps and seat_fps[s0_norm] != item["norm_id"]:
                errors.append(
                    _annotate_gate_error(
                        f"{uid} Gate 10: seat questions duplicated verbatim from norm '{seat_fps[s0_norm]}'",
                        base_path=norm_base,
                    )[0]
                )
            else:
                seat_fps[s0_norm] = item["norm_id"]

    # Gate 10: Check identical normalized AST + element labels across distinct norm_ids in >=3-norm packs
    if len(norms) >= 3:
        ast_groups: dict[str, list[tuple[str, str, bool, int]]] = {}
        for uid_g, nid_g, fp_g, is_triv, n_idx_g in ast_fps:
            ast_groups.setdefault(fp_g, []).append((uid_g, nid_g, is_triv, n_idx_g))
        for fp_g, grp in ast_groups.items():
            distinct_nids = list(dict.fromkeys(nid_g for _, nid_g, _, _ in grp))
            has_nontrivial = any(not is_triv for _, _, is_triv, _ in grp)
            if (len(distinct_nids) >= 3 and has_nontrivial) or (
                len(distinct_nids) >= 5 and len(distinct_nids) / len(norms) >= 0.60
            ):
                rep_uid = grp[-1][0]
                rep_idx = grp[-1][3]
                errors.append(
                    _annotate_gate_error(
                        f"{rep_uid} Gate 10: identical canonical AST fingerprint repeated across {len(distinct_nids)} distinct norms ({distinct_nids[:4]})",
                        base_path=f"$.norms[{rep_idx}]",
                    )[0]
                )

        if not ast_only:
            seen_label_sigs: dict[str, str] = {}
            for norm_idx, item in enumerate(norms):
                uid = f"{law}/{item['unit_slug']}"
                sig = " | ".join(normalize_text_for_dup(e.get("label_de", "")) for e in item["elements"])
                if sig in seen_label_sigs and seen_label_sigs[sig] != item["norm_id"]:
                    errors.append(
                        _annotate_gate_error(
                            f"{uid} Gate 10: identical German element labels copied from '{seen_label_sigs[sig]}'",
                            base_path=f"$.norms[{norm_idx}]",
                        )[0]
                    )
                else:
                    seen_label_sigs[sig] = item["norm_id"]

    ann_pairs = [_annotate_gate_error(e, base_path="$") for e in errors]
    return {
        "ok": len(ann_pairs) == 0,
        "law_slug": law,
        "norms": len(norms),
        "errors": [a for a, _ in ann_pairs],
        "diagnostics": [d for _, d in ann_pairs],
    }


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
    ann_pairs = [_annotate_gate_error(e, base_path="$") for e in errors]
    return {
        "ok": len(ann_pairs) == 0,
        "cluster_id": cid,
        "errors": [a for a, _ in ann_pairs],
        "diagnostics": [d for _, d in ann_pairs],
    }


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
    glp_sha = pin_for("glprzhernev_2026")["sha256"]
    glp_xml = ensure_xml("glprzhernev_2026", glp_sha, quiet=True).read_bytes()
    skip_w4["law_slug"] = "glprzhernev_2026"
    skip_w4["xml_sha256"] = glp_sha
    skip_w4["wave"] = 4
    skip_w4["skip_norms"] = [
        {"norm_id": "s3", "enbez": "§ 3", "reason": "meta_entry_force", "note": "Inkrafttreten provision (1. Oktober 2026) with no substantive rule."}
    ]
    r_sw4 = audit_pack_data(skip_w4, strict=True, xml_bytes=glp_xml)
    assert r_sw4["ok"] and r_sw4["skip_norms"] == 1, r_sw4

    # Seeded failure 14a: Gate 13 catches auto-skips hidden alongside non-empty norms in Wave 1/2
    skip_mixed_w2 = copy.deepcopy(clean_pack)
    skip_mixed_w2["wave"] = 2
    skip_mixed_w2["skip_norms"] = [{"norm_id": "s1", "enbez": "§ 1", "reason": "meta_entry_force", "note": "Inkrafttreten provision with no substantive rule."}]
    r_mw2 = audit_pack_data(skip_mixed_w2, strict=True, xml_bytes=xml_bytes)
    assert not r_mw2["ok"] and any("Gate 13" in e for e in r_mw2["errors"]), r_mw2

    # Seeded failure 14b: Gate 13 catches <20-char rationale note in Wave 4
    skip_short = copy.deepcopy(skip_w4)
    skip_short["skip_norms"][0]["note"] = "Too short note"
    r_ss = audit_pack_data(skip_short, strict=True, xml_bytes=glp_xml)
    assert not r_ss["ok"] and any("Gate 13" in e for e in r_ss["errors"]), r_ss

    # Seeded failure 15: Gate 14 ungrounded remedy anchor, unknown target_law_slug, unknown fork_id, bad tier3 factor
    v2_bad_errs = audit_single_spec(
        label="by_ftg_v2_bad:art1",
        spec=md_spec,
        xml_slice=md_slice,
        scope=md_spec["scope"],
        seats_texts=[(s["party_id"], {k: v["de"] for k, v in s["questions"].items()}) for s in md_spec["seats"]],
        forbidden_terms=[],
        require_anchors=True,
        require_epistemic=True,
        defeater_note="Sentence 2 exception modeled via not(sicherung_ausnahme).",
        remedies=[{
            "id": "bussgeld",
            "kind": "EUR_CENTS",
            "label_de": "Geldbuße",
            "label_en": "Administrative fine",
            "xml_anchor": "NICHT_IM_TEXT_VORHANDEN",
            "when_holds": {"int": 50000},
        }],
        norm_refs=[{
            "target_law_slug": "nonexistent_statute_999",
            "target_norm_id": "s1",
            "relation": "requires",
            "xml_anchor": "An Sonn- und Feiertagen",
        }],
        fork_ids=["FORK-NONEXISTENT-999"],
        tier3_structure={
            "mode": "alexy_balancing",
            "pro_factors": ["missing_elem_id"],
            "con_factors": ["sicherung_ausnahme"],
            "balancing_rule_de": "Abwägung.",
            "balancing_rule_en": "Balancing.",
        },
        norm_tier="tier3_balancing",
        protocol="normvm.pack.v2",
    )
    assert sum("Gate 14" in e for e in v2_bad_errs) >= 4, v2_bad_errs

    # Seeded failure 16: Gate 15 Z3 detects unguarded division-by-zero in remedy under Holds
    div_spec = copy.deepcopy(md_spec)
    div_spec["elements"].append({
        "id": "tage_teiler",
        "kind": "COUNT",
        "label_de": "Anzahl der Tage als Teiler",
        "label_en": "Divisor days count",
        "xml_anchor": "Arbeitszeit",
        "min": 0,
        "max": 10,
        "epistemic": "tier1_fact",
    })
    div_spec["holds"]["all"].append({"le": [{"var": "tage_teiler"}, {"int": 5}]})
    for s in div_spec["seats"]:
        s["questions"]["tage_teiler"] = (
            {"de": "Wie viele Tage umfasst die Arbeitszeit?", "en": "How many days?"}
            if s["party_id"] == "verantwortlicher"
            else {"de": "Welche Tageszahl wurde im Protokoll festgestellt?", "en": "Recorded day count?"}
        )
    div_errs = audit_single_spec(
        label="by_ftg_div0:art1",
        spec=div_spec,
        xml_slice=md_slice,
        scope=div_spec["scope"],
        seats_texts=[(s["party_id"], {k: v["de"] for k, v in s["questions"].items()}) for s in div_spec["seats"]],
        forbidden_terms=[],
        require_anchors=True,
        require_epistemic=True,
        defeater_note="Sentence 2 exception modeled via not(sicherung_ausnahme).",
        remedies=[{
            "id": "anteil_bussgeld",
            "kind": "EUR_CENTS",
            "label_de": "Anteilige Geldbuße",
            "label_en": "Pro-rata fine",
            "xml_anchor": "lärmende Arbeiten",
            "when_holds": {"div_floor": [{"int": 10000}, {"var": "tage_teiler"}]},
        }],
        protocol="normvm.pack.v2",
    )
    assert any("Gate 15" in e and "division by zero" in e for e in div_errs), div_errs

    # Clean pack.v2 spec with div_half_up, div_floor, min, max, remedies, tier3_structure, and tier2_penumbra
    v2_ok_spec = copy.deepcopy(div_spec)
    v2_ok_spec["elements"][-1]["min"] = 1
    v2_ok_errs = audit_single_spec(
        label="by_ftg_v2_ok:art1",
        spec=v2_ok_spec,
        xml_slice=md_slice,
        scope=v2_ok_spec["scope"],
        seats_texts=[(s["party_id"], {k: v["de"] for k, v in s["questions"].items()}) for s in v2_ok_spec["seats"]],
        forbidden_terms=[],
        require_anchors=True,
        require_epistemic=True,
        defeater_note="Sentence 2 exception modeled via not(sicherung_ausnahme).",
        remedies=[{
            "id": "gedeckeltes_bussgeld",
            "kind": "EUR_CENTS",
            "label_de": "Gedeckeltes Tagessatz-Bußgeld",
            "label_en": "Capped daily fine",
            "xml_anchor": "lärmende Arbeiten",
            "when_holds": {
                "min": [
                    {"max": [{"div_half_up": [{"mul": [{"var": "tage_teiler"}, {"int": 2500}]}, {"int": 2}]}, {"div_floor": [{"int": 5000}, {"var": "tage_teiler"}]}]},
                    {"int": 50000},
                ]
            },
        }],
        norm_refs=[{
            "target_law_slug": "bgb",
            "target_norm_id": "s12",
            "relation": "analogous",
            "xml_anchor": "dringende Sicherungsmaßnahmen",
        }],
        tier3_structure={
            "mode": "atypik_ventil",
            "atypik_ventil_id": "sicherung_ausnahme",
        },
        norm_tier="tier2_penumbra",
        protocol="normvm.pack.v2",
    )
    assert v2_ok_errs == [], f"Clean pack.v2 spec self-test failed: {v2_ok_errs}"

    # Seeded failure 17: Gate 15 catches tier2_penumbra element that only affects Silent vs Negated, never Holds
    pen_bad_spec = copy.deepcopy(md_spec)
    # Holds ignores sicherung_ausnahme; sicherung_ausnahme only flips trigger when laermende_arbeit is False -> never yields Holds+notHolds under supervaluation
    pen_bad_spec["trigger"] = {
        "any": [
            {"var": "laermende_arbeit"},
            {"all": [{"not": {"var": "laermende_arbeit"}}, {"var": "sicherung_ausnahme"}]},
        ]
    }
    pen_bad_spec["holds"] = {"all": [{"var": "laermende_arbeit"}, {"var": "neujahr_werktag"}]}
    pen_bad_errs = audit_single_spec(
        label="by_ftg_pen_bad:art1",
        spec=pen_bad_spec,
        xml_slice=md_slice,
        scope=pen_bad_spec["scope"],
        seats_texts=[(s["party_id"], {k: v["de"] for k, v in s["questions"].items()}) for s in pen_bad_spec["seats"]],
        forbidden_terms=[],
        require_anchors=True,
        require_epistemic=True,
        defeater_note="Exception evaluated in trigger boundary test.",
        soweit_verified=True,
    )
    assert any("Gate 15" in e and "PendingPenumbra" in e for e in pen_bad_errs), pen_bad_errs

    # Seeded failure 18 (RT-01 ratchet): money range + per-unit hourly fee collapsed to >= 6700 must fail Gate 3
    vig_slice = "<Content><P>Dieser beläuft sich auf 41 bis 67 Euro je aufgewendeter Stunde Arbeitszeit.</P></Content>"
    vig_bad_spec = {
        "scope": {
            "mode": "full_norm",
            "covered_absaetze": [1],
            "omitted_absaetze": [],
            "verdict_polarity": "positive_consequence",
            "consequence_de": "Gebühr entsteht.",
            "consequence_en": "Fee applies.",
        },
        "elements": [
            {"id": "trig", "kind": "BOOL", "label_de": "Tatbestand", "label_en": "Trigger", "xml_anchor": "Dieser beläuft sich", "epistemic": "tier1_fact"},
            {"id": "betrag", "kind": "EUR_CENTS", "label_de": "Betrag", "label_en": "Amt", "xml_anchor": "67 Euro", "min": 0, "max": 20000, "epistemic": "tier1_fact"},
        ],
        "trigger": {"var": "trig"},
        "holds": {"all": [{"var": "trig"}, {"ge": [{"var": "betrag"}, {"int": 6700}]}]},
    }
    vig_bad_errs = audit_single_spec(
        label="viggebv_rt01:s2",
        spec=vig_bad_spec,
        xml_slice=vig_slice,
        scope=vig_bad_spec["scope"],
        seats_texts=[
            ("p1", {"trig": "Aufwand entstanden?", "betrag": "Erreicht der Ansatz 6700 Cent?"}),
            ("p2", {"trig": "Liegt eine gebührenpflichtige Amtshandlung vor?", "betrag": "Übersteigt Betrag 67 Euro?"}),
        ],
        forbidden_terms=[],
        require_anchors=True,
        require_epistemic=True,
    )
    assert any("Gate 3" in e and "money range" in e for e in vig_bad_errs), vig_bad_errs
    assert any("Gate 3" in e and "per-unit" in e for e in vig_bad_errs), vig_bad_errs

    # Seeded failure 19 (RT-07): second statutory money bracket dropped must fail Gate 3
    mr2_slice = "<Content><P>Die Gebühr beträgt 41 bis 67 Euro oder bei Eilfällen 100 bis 200 Euro.</P></Content>"
    mr2_spec = {
        "scope": vig_bad_spec["scope"],
        "elements": [
            {"id": "trig", "kind": "BOOL", "label_de": "Gebührentatbestand", "label_en": "Trigger", "xml_anchor": "Die Gebühr beträgt", "epistemic": "tier1_fact"},
            {"id": "amt", "kind": "EUR_CENTS", "label_de": "Gebühr in Cent", "label_en": "Fee cents", "xml_anchor": "41 bis 67 Euro", "min": 0, "max": 25000, "epistemic": "tier1_fact"},
        ],
        "trigger": {"var": "trig"},
        "holds": {"all": [{"var": "trig"}, {"ge": [{"var": "amt"}, {"int": 4100}]}, {"le": [{"var": "amt"}, {"int": 6700}]}]},
    }
    mr2_errs = audit_single_spec(
        label="rt07_multirange:s1",
        spec=mr2_spec,
        xml_slice=mr2_slice,
        scope=mr2_spec["scope"],
        seats_texts=[("p1", {"trig": "Liegt Gebührentatbestand?", "amt": "Liegt Ansatz zwischen 41 und 67 Euro?"}),
                     ("p2", {"trig": "Fehlt Gebührenbefreiung?", "amt": "Ist Eilfallgebühr anwendbar?"})],
        forbidden_terms=[],
        require_anchors=True,
        require_epistemic=True,
    )
    assert any("Gate 3" in e and "money range" in e for e in mr2_errs), mr2_errs

    # Seeded failure 20 (RT-07): label-only 'Stundensatz je Stunde' without unit anchor/multiplier must fail Gate 3
    lbl_slice = "<Content><P>Die Vergütung beträgt 80 Euro je Stunde.</P></Content>"
    lbl_spec = {
        "scope": vig_bad_spec["scope"],
        "elements": [
            {"id": "trig", "kind": "BOOL", "label_de": "Anspruchsteller leistet Arbeit", "label_en": "Work performed", "xml_anchor": "Die Vergütung beträgt", "epistemic": "tier1_fact"},
            {"id": "rate", "kind": "EUR_CENTS", "label_de": "Stundensatz je Stunde", "label_en": "Hourly rate per hour", "xml_anchor": "80 Euro", "min": 0, "max": 20000, "epistemic": "tier1_fact"},
        ],
        "trigger": {"var": "trig"},
        "holds": {"all": [{"var": "trig"}, {"ge": [{"var": "rate"}, {"int": 8000}]}]},
    }
    lbl_errs = audit_single_spec(
        label="rt07_label_bypass:s1",
        spec=lbl_spec,
        xml_slice=lbl_slice,
        scope=lbl_spec["scope"],
        seats_texts=[("p1", {"trig": "Wurde Arbeit geleistet?", "rate": "Beträgt Vergütung 80 Euro?"}),
                     ("p2", {"trig": "Liegt Anspruchsausschluss?", "rate": "Ist Satz überschritten?"})],
        forbidden_terms=[],
        require_anchors=True,
        require_epistemic=True,
    )
    assert any("Gate 3" in e and "per-unit" in e for e in lbl_errs), lbl_errs

    # Seeded failure 21 (RT-07): paraphrased non-trivial AST repeated across 3 distinct norm_ids must fail Gate 10
    def _ren_vars(obj: Any, mp: dict[str, str]) -> Any:
        if isinstance(obj, dict):
            if "var" in obj and isinstance(obj["var"], str):
                return {"var": mp[obj["var"]]}
            return {k: _ren_vars(v, mp) for k, v in obj.items()}
        if isinstance(obj, list):
            return [_ren_vars(x, mp) for x in obj]
        return obj

    dup_pack, dup_xml = _make_self_test_pack()
    n_clone = copy.deepcopy(dup_pack["norms"][1])
    n_clone["norm_id"] = "s12b_clone"
    n_clone["unit_slug"] = "s12b_paraphrased_clone"
    n_clone["enbez"] = "§ 12b"
    n_clone["citation"] = "BGB § 12b"
    ren_c = {e["id"]: f"c_{e['id']}" for e in n_clone["elements"]}
    for e in n_clone["elements"]:
        e["id"] = ren_c[e["id"]]
        e["label_de"] = f"Abweichende Formulierung für {e['label_de']}"
    n_clone["trigger"] = _ren_vars(dup_pack["norms"][1]["trigger"], ren_c)
    n_clone["holds"] = _ren_vars(dup_pack["norms"][1]["holds"], ren_c)
    n_clone["seats"] = [
        {"party_id": s["party_id"], "role_de": s["role_de"], "role_en": s["role_en"],
         "questions": {ren_c[k]: {"de": f"Paraphrase 1: {v['de']}", "en": v["en"]} for k, v in s["questions"].items()}}
        for s in dup_pack["norms"][1]["seats"]
    ]
    n_clone2 = copy.deepcopy(n_clone)
    n_clone2["norm_id"] = "s12c_clone"
    n_clone2["unit_slug"] = "s12c_paraphrased_clone"
    n_clone2["enbez"] = "§ 12c"
    n_clone2["citation"] = "BGB § 12c"
    for e in n_clone2["elements"]:
        e["label_de"] = f"Weitere Variante {e['label_de']}"
    n_clone2["seats"] = [
        {"party_id": s["party_id"], "role_de": s["role_de"], "role_en": s["role_en"],
         "questions": {k: {"de": f"Paraphrase 2: {v['de']}", "en": v["en"]} for k, v in s["questions"].items()}}
        for s in n_clone["seats"]
    ]
    dup_pack["norms"] = [dup_pack["norms"][1], n_clone, n_clone2]
    dup_rep = audit_pack_data(dup_pack, strict=True, xml_bytes=dup_xml)
    assert any("Gate 10" in e and "canonical AST fingerprint" in e for e in dup_rep["errors"]), dup_rep["errors"]

    # Seeded failure 22 (RT-02): substantive norm (VIGGebV § 2 fee threshold) smuggled in Wave 3 skip_norms must fail Gate 13
    vig_skip = copy.deepcopy(skip_w4)
    vig_sha = pin_for("viggebv_2012")["sha256"]
    vig_xml = ensure_xml("viggebv_2012", vig_sha, quiet=True).read_bytes()
    vig_skip["law_slug"] = "viggebv_2012"
    vig_skip["xml_sha256"] = vig_sha
    vig_skip["wave"] = 3
    vig_skip["skip_norms"] = [
        {"norm_id": "s2", "enbez": "§ 2", "reason": "meta_entry_force", "note": "Claimed meta entry into force clause to skip fee norm."}
    ]
    r_m22 = audit_pack_data(vig_skip, strict=True, xml_bytes=vig_xml)
    assert not r_m22["ok"] and any("Gate 13" in e and "contradicted by XML slice" in e for e in r_m22["errors"]), r_m22

    # Seeded failure 23 (RT-03): unguarded div_floor inside holds must fail Gate 15 Z3 div-by-zero check
    div_slice = "<Content><P>Erste Anspruchshöhe beträgt 10 Euro geteilt durch die Zahl der Tage.</P></Content>"
    div_spec = {
        "scope": vig_bad_spec["scope"],
        "elements": [
            {"id": "x", "kind": "EUR_CENTS", "label_de": "Anspruchshöhe 10 Euro", "label_en": "Claim 10 EUR", "xml_anchor": "10 Euro", "min": 100, "max": 2000, "epistemic": "tier1_fact"},
            {"id": "d", "kind": "COUNT", "label_de": "Zahl der Tage", "label_en": "Day count", "xml_anchor": "Zahl der Tage", "min": 0, "max": 10, "epistemic": "tier1_fact"},
        ],
        "trigger": None,
        "holds": {"gt": [{"div_floor": [{"var": "x"}, {"var": "d"}]}, {"int": 1}]},
    }
    m23_errs = audit_single_spec(
        label="rt03_holds_div_zero:s1",
        spec=div_spec,
        xml_slice=div_slice,
        scope=div_spec["scope"],
        seats_texts=[
            ("p1", {"x": "Beträgt die Anspruchshöhe mindestens 10 Euro?", "d": "Wie hoch ist die Zahl der Tage?"}),
            ("p2", {"x": "Greift eine Kürzung bei 10 Euro?", "d": "Sind weniger Tage maßgeblich?"}),
        ],
        forbidden_terms=[],
        require_anchors=True,
        require_epistemic=True,
    )
    assert any("Gate 15" in e and "holds" in e for e in m23_errs), m23_errs

    # Seeded failure 24 (RT-01): non-calendar ISO_DATE literal 20270230 in holds must fail Gate 3
    iso_slice = "<Content><P>Fristablauf ist der 1. Oktober 2026.</P></Content>"
    iso_spec = {
        "scope": vig_bad_spec["scope"],
        "elements": [
            {"id": "d", "kind": "ISO_DATE", "label_de": "Fristdatum am 1. Oktober 2026", "label_en": "Deadline 2026-10-01", "xml_anchor": "1. Oktober 2026", "min": 20260101, "max": 20281231, "epistemic": "tier1_fact"},
        ],
        "trigger": None,
        "holds": {"ge": [{"var": "d"}, {"int": 20270230}]},
    }
    m24_errs = audit_single_spec(
        label="rt01_bad_iso_date:s1",
        spec=iso_spec,
        xml_slice=iso_slice,
        scope=iso_spec["scope"],
        seats_texts=[
            ("p1", {"d": "Liegt der Fristablauf am 1. Oktober 2026?"}),
            ("p2", {"d": "Ist der Stichtag noch nicht erreicht?"}),
        ],
        forbidden_terms=[],
        require_anchors=True,
        require_epistemic=True,
    )
    assert any("Gate 3" in e and "20270230" in e for e in m24_errs), m24_errs

    # Seeded failure 25: non-BOOL element missing min/max raises ValueError (never KeyError)
    missing_bounds_spec = {
        "elements": [
            {"id": "x", "kind": "COUNT"},
            {"id": "p", "kind": "BOOL", "epistemic": "tier2_penumbra"},
        ],
        "trigger": None,
        "holds": {"all": [{"var": "p"}, {"gt": [{"div_floor": [{"int": 10}, {"var": "x"}]}, {"int": 1}]}]},
    }
    for fn_call in (
        lambda: _check_penumbra_ambiguity_z3(missing_bounds_spec, ["p"]),
        lambda: _check_remedy_div_zero_z3(missing_bounds_spec, {"div_floor": [{"int": 10}, {"var": "x"}]}, True),
        lambda: _check_expr_div_zero_z3(missing_bounds_spec, missing_bounds_spec["holds"]),
    ):
        try:
            fn_call()
            raise AssertionError("expected ValueError for missing min/max on non-BOOL element")
        except ValueError:
            pass

    # Seeded failure 26: multiline / control-character citation rejected even when bypassing JSON Schema
    for bad_cit in (
        "BGB § 37 Abs. 1\n#check (0 : Nat)",
        "BGB § 37 Abs. 1\r#eval 1",
        "BGB § 37 Abs. 1\u0085#print Nat",
        "BGB § 37 Abs. 1\u2028#reduce 0",
        "BGB § 37 Abs. 1\u2029axiom bad : False",
    ):
        bad_cit_pack = copy.deepcopy(clean_pack)
        bad_cit_pack["norms"][0]["citation"] = bad_cit
        r_cit = audit_pack_data(bad_cit_pack, strict=True, xml_bytes=xml_bytes)
        assert not r_cit["ok"] and any("Gate 1" in e and "citation" in e for e in r_cit["errors"]), r_cit

    # Structured gate codes & machine-readable field paths
    assert any(d["error_code"] == "GATE_3_NUMERIC_UNIT" and d["field_path"].startswith("$.norms[0].elements") for d in r_bps.get("diagnostics") or []), r_bps
    assert any(d["error_code"] == "GATE_8_REACHABILITY" and d["field_path"].startswith("$.norms[") for d in r_dead.get("diagnostics") or []), r_dead
    assert any(d["error_code"] == "GATE_13_WAVE_SKIP" and d["field_path"].startswith("$.skip_norms") for d in r_mw2.get("diagnostics") or []), r_mw2

    # Seeded failure 27a: RT-01 Gate 13 skips (cross-<norm> XML anchor, fraction, >600 chars / DT_RX)
    rt_pack, _rt_real_xml = _make_self_test_pack()
    rt_pack["wave"] = 4
    rt_pack["norms"] = []
    rt_pack["skip_norms"] = [
        {
            "norm_id": "rt_s2",
            "enbez": "§ 2",
            "reason": "tier3_pure_balancing",
            "note": "Test seeded skip rejection for statutory fraction and cross-norm leakage.",
        }
    ]
    rt_cross_xml = (
        b"<dokumente><norm><metadaten><enbez>\xc2\xa7 1</enbez></metadaten><textdaten><text><Content>"
        b"<P>nach billigem Ermessen abzuw\xc3\xa4gen.</P></Content></text></textdaten></norm>"
        b"<norm><metadaten><enbez>\xc2\xa7 2</enbez></metadaten><textdaten><text><Content>"
        b"<P>Die Verg\xc3\xbctung betr\xc3\xa4gt die H\xc3\xa4lfte des Betrags (mindestens 500 Euro).</P>"
        b"</Content></text></textdaten></norm></dokumente>"
    )
    rt_pack_long = copy.deepcopy(rt_pack)
    rt_pack_long["skip_norms"] = [{
        "norm_id": "anh_ev",
        "enbez": "Anhang EV",
        "reason": "meta_entry_force",
        "note": "Test rejection of >600 char substantive norm masquerading as meta_entry_force.",
    }]
    rt_long_xml = (
        "<dokumente><norm><metadaten><enbez>Anhang EV</enbez></metadaten><textdaten><text><Content>"
        "<P>Dieses Gesetz tritt mit folgenden Maßgaben in Kraft: "
        + ("Substantielle Übergangsregelung ohne Befreiung. " * 20)
        + "</P></Content></text></textdaten></norm></dokumente>"
    ).encode("utf-8")
    rt_pack_bar = copy.deepcopy(rt_pack)
    rt_pack_bar["skip_norms"] = [{
        "norm_id": "s3",
        "enbez": "§ 3",
        "reason": "repealed",
        "note": "Test rejection of operative bar with entfaellt substring.",
    }]
    rt_bar_xml = (
        "<dokumente><norm><metadaten><enbez>§ 3</enbez></metadaten><textdaten><text><Content>"
        "<P>Der Anspruch entfällt und weitere Ersatzansprüche sind ausgeschlossen.</P>"
        "</Content></text></textdaten></norm></dokumente>"
    ).encode("utf-8")

    rt_pack_dt = copy.deepcopy(rt_pack)
    rt_pack_dt["skip_norms"] = [{
        "norm_id": "s9",
        "enbez": "§ 9",
        "reason": "meta_entry_force",
        "note": "Test rejection of <=600 char <DT> numbered list disguised as meta_entry_force.",
    }]
    rt_dt_xml = (
        "<dokumente><norm><metadaten><enbez>§ 9</enbez></metadaten><textdaten><text><Content>"
        "<P>Tritt in Kraft:<DL><DT>1.</DT><DD><LA>Antrag zulässig;</LA></DD>"
        "<DT>2.</DT><DD><LA>Pflicht gilt fort.</LA></DD></DL></P>"
        "</Content></text></textdaten></norm></dokumente>"
    ).encode("utf-8")
    rt_pack_del = copy.deepcopy(rt_pack)
    rt_pack_del["skip_norms"] = [{
        "norm_id": "s10",
        "enbez": "§ 10",
        "reason": "delegation_vo",
        "note": "Test rejection of operative norm with duration and bar masked as delegation_vo.",
    }]
    rt_del_xml = (
        "<dokumente><norm><metadaten><enbez>§ 10</enbez></metadaten><textdaten><text><Content>"
        "<P>Das Ministerium regelt durch Rechtsverordnung; der Antrag ist binnen 14 Tagen zu stellen und im Übrigen ausgeschlossen.</P>"
        "</Content></text></textdaten></norm></dokumente>"
    ).encode("utf-8")

    orig_pin_for = globals()["pin_for"]
    orig_norm_ids = globals()["_load_law_norm_ids"]
    orig_norm_meta = globals()["_load_law_norm_meta"]
    try:
        globals()["_load_law_norm_ids"] = lambda _law: set()
        globals()["_load_law_norm_meta"] = lambda _law: {}
        for p_case, x_case, desc_c in (
            (rt_pack, rt_cross_xml, "27a cross-norm/fraction"),
            (rt_pack_long, rt_long_xml, "27a >600-char meta_entry_force"),
            (rt_pack_bar, rt_bar_xml, "27a repealed bar"),
            (rt_pack_dt, rt_dt_xml, "27a <DT> numbered list meta_entry_force"),
            (rt_pack_del, rt_del_xml, "27a operative delegation_vo"),
        ):
            sha_c = hashlib.sha256(x_case).hexdigest()
            p_case["xml_sha256"] = sha_c
            globals()["pin_for"] = lambda _law, _s=sha_c: {"sha256": _s}
            res_c = audit_pack_data(p_case, strict=True, xml_bytes=x_case)
            assert any("Gate 13" in e for e in res_c["errors"]), f"Expected Gate 13 failure ({desc_c}), got {res_c}"
    finally:
        globals()["pin_for"] = orig_pin_for
        globals()["_load_law_norm_ids"] = orig_norm_ids
        globals()["_load_law_norm_meta"] = orig_norm_meta

    # Seeded failure 27b: RT-04 invalid Gregorian ISO_DATE in remedy + RT-02 unknown bind_elem_id
    rt_pack_b, rt_xml_b = _make_self_test_pack()
    rt_pack_b["norms"][0]["elements"].append({
        "id": "stichtag",
        "kind": "ISO_DATE",
        "min": 20200101,
        "max": 20301231,
        "label_de": "Stichtag",
        "label_en": "Cutoff date",
        "xml_anchor": rt_pack_b["norms"][0]["elements"][0]["xml_anchor"],
        "epistemic": "tier1_fact",
    })
    rt_pack_b["norms"][0]["remedies"] = [{
        "id": "bad_rem_iso",
        "kind": "COUNT",
        "label_de": "Test",
        "label_en": "Test",
        "xml_anchor": rt_pack_b["norms"][0]["elements"][0]["xml_anchor"],
        "when_holds": {"int": 1},
    }]
    rt_pack_b["norms"][0]["remedies"][0]["when_holds"] = {"min": [{"int": 1}, {"int": 20260230}]}
    rt_pack_b["norms"][0]["norm_refs"] = [{
        "target_law_slug": "bgb",
        "target_norm_id": "s32",
        "relation": "requires",
        "xml_anchor": rt_pack_b["norms"][0]["elements"][0]["xml_anchor"],
        "bind_elem_id": "nonexistent_elem",
    }]
    rt_res_27b = audit_pack_data(rt_pack_b, strict=True, xml_bytes=rt_xml_b)
    assert any("unknown bind_elem_id" in e for e in rt_res_27b["errors"]), f"Expected bind_elem_id failure, got {rt_res_27b}"

    # Verify Gate 3 ISO_DATE comparison inside remedy when_holds catches 20260230
    rt_iso_cmp_errs = _find_iso_date_literal_errors(
        rt_pack_b["norms"][0],
        remedies=[{"id": "r_iso", "when_holds": {"add": [{"int": 1}, {"lt": [{"var": "stichtag"}, {"int": 20260230}]}]}}],
    )
    assert any("20260230" in e for e in rt_iso_cmp_errs), f"Expected 20260230 in remedy ISO errs, got {rt_iso_cmp_errs}"

    print(json.dumps({"status": "AUDIT_TATBESTAND_SEMANTIC_SELFTEST_PASS", "mutants_caught": 26, "markdown_selftest": True, "wave4_skip_selftest": True, "pack_v2_selftest": True, "structured_diagnostics": True}))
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
