#!/usr/bin/env python3
"""Zero-Cost Blind Pack Verifier (12 Semantic Gates + Z3 SMT + Free GitHub Models).

Verifies contributor `normvm.pack.v1` packs without paid API keys:
  1. Local dual-agent Z3 verification (`--pack A.pack.json --blind B.pack.json`):
     Runs 12-gate strict semantic audit on both packs, plus Z3 SMT equivalence
     checking across all boundaries, defeaters, units, and verdict_polarity.
  2. Free GitHub Actions blind reviewer (`--pack A.pack.json --github-models`):
     Uses the Actions `GITHUB_TOKEN` (requires `permissions: models: read`) against
     `https://models.github.ai/inference/chat/completions` with 3-norm chunking to stay
     within the free 8,000-in / 2,000-out token ceiling. Returns exit code 2
     (`RATE_LIMITED_OR_UNAVAILABLE`) on HTTP 429/401/403/network failures so workflows
     never falsely approve on quota exhaustion.
  3. Offline self-test (`--self-test`): validates PASS, polarity mismatch, Z3 boundary
     counterexample, and 3-norm chunking with zero network calls.
"""
from __future__ import annotations

import argparse
import copy
import json
import os
import pathlib
import re
import sys
import urllib.error
import urllib.request
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from audit_tatbestand_semantic import _make_self_test_pack, audit_pack_data  # noqa: E402
from diff_review_pack import _rewrite_var_ids, compare_packs, render_blind_review_prompt  # noqa: E402

GITHUB_MODELS_URL = "https://models.github.ai/inference/chat/completions"
OPENROUTER_MODELS_URL = "https://openrouter.ai/api/v1/chat/completions"
DEFAULT_FALLBACK_MODELS = (
    "openai/gpt-4o-mini",
    "openai/gpt-4.1-mini",
    "meta/llama-3.3-70b-instruct",
    "mistral-ai/mistral-small-2503",
)

BLIND_SYSTEM_PROMPT = """You are an independent German statutory formalization verifier building a BLIND `normvm.pack.v1` or `normvm.pack.v2` JSON strictly from verbatim `<xml-slice>` statutory text (matching the prompt's requested protocol).
You have ZERO access to the original author's formalization. Return ONLY a single valid JSON object (no prose outside JSON).

Schema requirements for each item in `"norms"`:
- `"norm_id"`, `"enbez"`, `"unit_slug"`, `"citation"`, `"byte_start"`, `"byte_end"`: copy exact metadata from the heading.
- `"scope"`:
  - `"mode"`: `"full_norm"` or `"subsections"`
  - `"covered_absaetze"`: list of covered integer Absätze (use [] only when the norm has no numbered `<P>(k)` Absätze)
  - `"omitted_absaetze"`: optional `[{"abs": int, "reason": "procedural_crossref"|"delegation_verordnung"|"transitional"|"separate_unit_in_pack"|"definition_only", "note": "..."}]`
  - `"verdict_polarity"`: MUST be `"positive_consequence"` OR `"bar_or_exclusion"` (when rule states exclusion/inadmissibility/prohibition/nullity/bar)
  - `"consequence_de"`, `"consequence_en"`: exact legal consequence in German and English
- `"elements"`: list of fact predicates with exact keys `"id"`, `"kind"` (`BOOL|EUR_CENTS|BPS|DAYS|MONTHS|YEARS|COUNT|ISO_DATE|ENUM`), `"label_de"`, `"label_en"`, verbatim `"xml_anchor"`, `"epistemic"` (`"tier1_fact"` or `"tier2_penumbra"` for open-textured terms like `wichtiger Grund`, `erforderlich`, `unbefugt`, `verschulden`, `sachdienlich`, `beeinträchtigt`, `angemessen`, `zumutbar`), plus integer `"min"`/`"max"` for non-BOOL kinds. Encode rational fractions (`1/10`, `3/4`) and person/member counts with `"COUNT"` cross-multiplication (`mul`), NEVER rounded `"BPS"`.
- `"trigger"` & `"holds"`: boolean AST using ONLY `{"var": id}`, `{"not": ...}`, `{"all": [...]}`, `{"any": [...]}`, `{"lt|le|eq|ne|ge|gt": [lhs, rhs]}`, `{"int": n}`, `{"add|sub|mul|div_floor|div_half_up|min|max": [lhs, rhs]}`. Model all defeaters (`es sei denn`, `gilt nicht`) and `soweit` conditionals faithfully.
- For `normvm.pack.v2`: include `"norm_tier"`, encode numeric fee/damages/cap calculations via `"remedies"` (`[{"id", "kind", "label_de", "label_en", "xml_anchor", "when_holds", "when_negated"}]`), cross-references via `"norm_refs"`, and Tier-3 balancing/burden rules via `"tier3_structure"` (`alexy_balancing`, `horty_precedent`, `rosenberg_burden`, `atypik_ventil`).
- `"seats"`: at least 2 opposing party seats (`"party_id"`, `"role_de"`, `"role_en"`, `"questions": {<id>: {"de": "...", "en": "..."}}`) written from genuinely opposing perspectives without RDG/legal-advice language.
"""

BLIND_COMPACT_SYSTEM_PROMPT = """You are an independent German statutory formalization verifier performing a COMPACT-AST BLIND verification strictly from verbatim `<xml-slice>` statutory text.
You have ZERO access to the author's trigger/holds/verdict_polarity/epistemic tags/remedies. Return ONLY ONE compact valid JSON object (no markdown fences, no prose, omit seats and element labels to save tokens).

Schema for `"norms"` array items:
- `"norm_id"`, `"unit_slug"`: exact strings from heading (`(norm_id/unit_slug ...)`).
- `"scope"`: `{"mode": "full_norm"|"subsections", "covered_absaetze": [int...], "omitted_absaetze"?: [{"abs": int, "reason": "procedural_crossref"|"delegation_verordnung"|"transitional"|"separate_unit_in_pack"|"definition_only", "note": "..."}], "verdict_polarity": "positive_consequence"|"bar_or_exclusion", "consequence_de": "...", "consequence_en": "..."}`.
- `"elements"`: `[{"id": str, "kind": "BOOL|EUR_CENTS|BPS|DAYS|MONTHS|YEARS|COUNT|ISO_DATE|ENUM", "min"?: int, "max"?: int, "xml_anchor": str, "epistemic": "tier1_fact"|"tier2_penumbra"}]` (reuse candidate `id`s from `schema=` unless XML requires adding missing elements/bounds; mark open-textured terms like `unbefugt`/`erforderlich`/`wichtiger Grund`/`angemessen`/`verschulden`/`zumutbar` as `tier2_penumbra`; use `COUNT` cross-multiplication `mul` for fractions/member counts, NEVER `BPS`).
- `"trigger"`, `"holds"`: boolean AST using ONLY `{"var": id}`, `{"not": ...}`, `{"all": [...]}`, `{"any": [...]}`, `{"lt|le|eq|ne|ge|gt": [lhs, rhs]}`, `{"int": n}`, `{"add|sub|mul|div_floor|div_half_up|min|max": [lhs, rhs]}`. Faithfully encode every defeater (`es sei denn`, `gilt nicht`) and `soweit` conditional.
- For `normvm.pack.v2` when present in XML: include `"norm_tier"`, `"remedies"` (`[{"id", "kind", "xml_anchor", "when_holds", "when_negated"?}]`), `"norm_refs"`, `"tier3_structure"`.
- OMIT `"seats"`, `"label_de"`, `"label_en"`.
"""


def chunk_norms(norms: list[dict[str, Any]], chunk_size: int = 3) -> list[list[dict[str, Any]]]:
    if chunk_size <= 0:
        raise ValueError("chunk_size must be positive")
    return [norms[i : i + chunk_size] for i in range(0, len(norms), chunk_size)]


def _extract_json_object(raw_text: str) -> dict[str, Any]:
    txt = raw_text.strip()
    if txt.startswith("```"):
        txt = re.sub(r"^```(?:json)?\s*", "", txt)
        txt = re.sub(r"\s*```$", "", txt)
    try:
        obj = json.loads(txt)
        if isinstance(obj, dict):
            return obj
    except json.JSONDecodeError:
        pass
    m = re.search(r"\{.*\}", txt, re.S)
    if not m:
        raise ValueError("Model response did not contain a JSON object")
    obj = json.loads(m.group(0))
    if not isinstance(obj, dict):
        raise ValueError("Extracted JSON top-level is not an object")
    return obj


def _align_blind_chunk_metadata(chunk_source: dict[str, Any], raw_blind: dict[str, Any]) -> list[dict[str, Any]]:
    src_by_id = {n["norm_id"]: n for n in chunk_source["norms"]}
    got_by_id = {
        str(n.get("norm_id", "")): n
        for n in (raw_blind.get("norms") or [])
        if isinstance(n, dict) and n.get("norm_id")
    }
    out: list[dict[str, Any]] = []
    for nid, src in src_by_id.items():
        b = copy.deepcopy(got_by_id.get(nid))
        if b is None and len(chunk_source["norms"]) == len(raw_blind.get("norms") or []):
            idx = chunk_source["norms"].index(src)
            cand = (raw_blind.get("norms") or [])[idx]
            if isinstance(cand, dict):
                b = copy.deepcopy(cand)
        if b is None:
            continue
        for k in ("norm_id", "enbez", "unit_slug", "citation", "byte_start", "byte_end"):
            b[k] = src[k]
        out.append(b)
    return out


def evaluate_pack_pair(
    pack_a: dict[str, Any],
    pack_b: dict[str, Any],
    *,
    xml_bytes: bytes | None = None,
    compact_ast: bool = False,
) -> dict[str, Any]:
    """Run strict 15-gate semantic audit on BOTH Pack A & Pack B (ast_only optional for Pack B) + full 3-valued Z3 equivalence."""
    audit_a = audit_pack_data(pack_a, strict=True, xml_bytes=xml_bytes, ast_only=False)
    audit_b = audit_pack_data(pack_b, strict=True, xml_bytes=xml_bytes, ast_only=compact_ast)
    if not audit_a["ok"]:
        return {
            "ok": False,
            "stage": "audit_pack_a",
            "audit_a": audit_a,
            "audit_b": audit_b,
            "comparison": None,
            "errors": audit_a["errors"],
        }
    if not audit_b["ok"]:
        return {
            "ok": False,
            "stage": "audit_pack_b",
            "audit_a": audit_a,
            "audit_b": audit_b,
            "comparison": None,
            "errors": audit_b["errors"],
        }
    cmp_res = compare_packs(pack_a, pack_b)
    errs: list[str] = []
    if not cmp_res["ok"]:
        for r in cmp_res["results"]:
            if r["status"] != "AUTO_APPROVED":
                errs.append(f"{r['norm_id']} [{r['unit_slug']}]: {'; '.join(r.get('reasons') or ['disagreement'])}")
    return {
        "ok": cmp_res["ok"],
        "stage": "z3_compare" if cmp_res["ok"] else "z3_disagreement",
        "audit_a": audit_a,
        "audit_b": audit_b,
        "comparison": cmp_res,
        "errors": errs,
    }


def _build_model_request(
    url: str,
    *,
    model: str,
    token: str,
    prompt: str,
    compact_ast: bool = False,
) -> urllib.request.Request:
    sys_prompt = BLIND_COMPACT_SYSTEM_PROMPT if compact_ast else BLIND_SYSTEM_PROMPT
    body_obj: dict[str, Any] = {
        "model": model,
        "temperature": 0,
        "max_tokens": 4000,
        "messages": [
            {"role": "system", "content": sys_prompt},
            {"role": "user", "content": prompt},
        ],
    }
    if model.startswith("openai/") or url == OPENROUTER_MODELS_URL:
        body_obj["response_format"] = {"type": "json_object"}
    payload = json.dumps(body_obj).encode("utf-8")
    return urllib.request.Request(
        url,
        data=payload,
        method="POST",
        headers={
            "Authorization": f"Bearer {token}",
            "Accept": "application/json",
            "Content-Type": "application/json",
            "User-Agent": "normvm-blind-verify/2.0",
        },
    )


def _call_github_models(
    prompt: str,
    *,
    model: str,
    token: str,
    timeout: int = 90,
    compact_ast: bool = False,
) -> tuple[dict[str, Any] | None, str]:
    endpoints: list[tuple[str, str, str]] = []
    if token.strip():
        endpoints.append((GITHUB_MODELS_URL, token.strip(), model))
    or_key = os.environ.get("OPENROUTER_API_KEY", "").strip()
    if or_key:
        endpoints.append((OPENROUTER_MODELS_URL, or_key, model))
    if not endpoints:
        return None, "missing inference credentials"

    errs: list[str] = []
    for url, ep_tok, ep_model in endpoints:
        req = _build_model_request(url, model=ep_model, token=ep_tok, prompt=prompt, compact_ast=compact_ast)
        host = url.split("/")[2]
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                resp_status = getattr(resp, "status", "?")
                resp_ct = resp.headers.get("Content-Type", "?") if getattr(resp, "headers", None) else "?"
                raw_body = resp.read().decode("utf-8", errors="replace")
            if not raw_body.strip():
                errs.append(f"{host} MODEL_INFRA_ERR: empty HTTP {resp_status} body ({resp_ct})")
                continue
            try:
                body = json.loads(raw_body)
            except Exception:
                errs.append(f"{host} MODEL_INFRA_ERR: non-JSON HTTP {resp_status} ({resp_ct}): {raw_body[:160]!r}")
                continue
            choices = body.get("choices") or []
            if not choices or not isinstance(choices[0], dict):
                errs.append(f"{host} MODEL_INFRA_ERR: missing choices in response")
                continue
            choice = choices[0]
            finish_reason = choice.get("finish_reason")
            msg = choice.get("message") or {}
            content = msg.get("content") or ""
            refusal = msg.get("refusal")
            if not isinstance(content, str) or not content.strip():
                errs.append(f"{host} MODEL_INFRA_ERR: empty content (finish_reason={finish_reason}, refusal={refusal})")
                continue
            try:
                return _extract_json_object(content), "ok"
            except Exception as exc:
                errs.append(f"{host} MODEL_INFRA_ERR: invalid/truncated JSON (finish_reason={finish_reason}): {exc}")
                continue
        except urllib.error.HTTPError as exc:
            detail = ""
            try:
                detail = exc.read().decode("utf-8", errors="replace")[:300]
            except Exception:
                pass
            if exc.code in (401, 403, 429, 500, 502, 503, 504):
                errs.append(f"{host} HTTP {exc.code}: {detail}")
            else:
                errs.append(f"{host} HTTP_ERR_{exc.code}: {detail}")
        except (urllib.error.URLError, TimeoutError, OSError) as exc:
            errs.append(f"{host} NET_ERR: {exc}")
        except Exception as exc:
            errs.append(f"{host} MODEL_INFRA_ERR: {exc}")
    return None, "; ".join(errs) if errs else "MODEL_INFRA_ERR: no endpoint attempted"


def verify_with_github_models(
    pack_a: dict[str, Any],
    *,
    model: str,
    chunk_size: int,
    token: str,
    fallback_models: list[str] | tuple[str, ...] | None = None,
    compact_ast: bool = False,
) -> tuple[int, dict[str, Any]]:
    audit_a = audit_pack_data(pack_a, strict=True)
    if not audit_a["ok"]:
        return 1, {"status": "AUDIT_A_FAIL", "ok": False, "errors": audit_a["errors"]}

    if not pack_a.get("norms"):
        skips = pack_a.get("skip_norms") or []
        bad_reasons = [s.get("reason") for s in skips if s.get("reason") not in ("meta_entry_force", "repealed")]
        if not skips or bad_reasons:
            return 1, {
                "status": "SKIP_ONLY_REQUIRES_SUBSTANTIVE_AUDIT",
                "ok": False,
                "reason": f"skip-only bypass only allowed for XML-verified meta_entry_force/repealed entries, got {bad_reasons or 'empty'}",
                "skip_norms": len(skips),
            }
        return 0, {
            "status": "SKIP_ONLY_TRIAGE_AUDITED",
            "ok": True,
            "model": model,
            "chunks": 0,
            "norms": 0,
            "skip_norms": len(skips),
        }

    or_key = os.environ.get("OPENROUTER_API_KEY", "").strip()
    if not token.strip() and not or_key:
        return 2, {"status": "RATE_LIMITED_OR_UNAVAILABLE", "ok": False, "reason": "missing GITHUB_TOKEN and OPENROUTER_API_KEY"}

    model_chain = list(dict.fromkeys([model, *(DEFAULT_FALLBACK_MODELS if fallback_models is None else fallback_models)]))
    used_models: list[str] = []

    def _run_chunk(sub_norms: list[dict[str, Any]], tag: str, m_idx: int) -> tuple[list[dict[str, Any]] | None, int, str]:
        last_err = "unknown"
        idx = m_idx
        while idx < len(model_chain):
            cur_model = model_chain[idx]
            chunk_pack = {
                "schema_version": pack_a["schema_version"],
                "protocol": pack_a["protocol"],
                "law_slug": pack_a["law_slug"],
                "jurabk": pack_a["jurabk"],
                "batch_id": f"{pack_a.get('batch_id', 'batch')}_{tag}",
                "domain_id": pack_a.get("domain_id", "civil_commercial"),
                "xml_sha256": pack_a["xml_sha256"],
                "pinned_commit": pack_a["pinned_commit"],
                "contributor_handle": "@github-models-blind",
                "agent_badge": f"GitHub Models ({cur_model})",
                "norms": sub_norms,
            }
            prompt = render_blind_review_prompt(chunk_pack, schema_frozen=compact_ast)
            try:
                raw_obj, st = _call_github_models(prompt, model=cur_model, token=token, compact_ast=compact_ast)
            except TypeError:
                raw_obj, st = _call_github_models(prompt, model=cur_model, token=token)
            if raw_obj is not None:
                aligned = _align_blind_chunk_metadata(chunk_pack, raw_obj)
                if len(aligned) == len(sub_norms):
                    if cur_model not in used_models:
                        used_models.append(cur_model)
                    return aligned, idx, "ok"
                if len(sub_norms) > 1:
                    mid = len(sub_norms) // 2
                    left, idx_l, st_l = _run_chunk(sub_norms[:mid], f"{tag}a", idx)
                    if left is None:
                        return None, idx_l, st_l
                    right, idx_r, st_r = _run_chunk(sub_norms[mid:], f"{tag}b", idx_l)
                    if right is None:
                        return None, idx_r, st_r
                    return left + right, idx_r, "ok"
                last_err = f"alignment_mismatch:{cur_model}"
                idx += 1
                continue

            last_err = st
            if len(sub_norms) > 1 and ("finish_reason=length" in st or "invalid/truncated JSON" in st):
                mid = len(sub_norms) // 2
                left, idx_l, st_l = _run_chunk(sub_norms[:mid], f"{tag}a", idx)
                if left is None:
                    return None, idx_l, st_l
                right, idx_r, st_r = _run_chunk(sub_norms[mid:], f"{tag}b", idx_l)
                if right is None:
                    return None, idx_r, st_r
                return left + right, idx_r, "ok"
            idx += 1
        return None, m_idx, last_err

    blind_norms: list[dict[str, Any]] = []
    chunks = chunk_norms(pack_a["norms"], chunk_size)
    active_idx = 0
    for idx, chunk in enumerate(chunks, 1):
        got, active_idx, st = _run_chunk(chunk, f"c{idx}", active_idx)
        if got is None:
            return 2, {
                "status": "RATE_LIMITED_OR_UNAVAILABLE",
                "ok": False,
                "chunk": idx,
                "chunks": len(chunks),
                "models_tried": model_chain,
                "reason": st,
            }
        blind_norms.extend(got)

    model_label = ",".join(used_models) if used_models else model
    blind_pack = {
        "schema_version": pack_a["schema_version"],
        "protocol": pack_a["protocol"],
        "law_slug": pack_a["law_slug"],
        "jurabk": pack_a["jurabk"],
        "batch_id": pack_a.get("batch_id", "blind"),
        "domain_id": pack_a.get("domain_id", "civil_commercial"),
        "xml_sha256": pack_a["xml_sha256"],
        "pinned_commit": pack_a["pinned_commit"],
        "contributor_handle": "@github-models-blind",
        "agent_badge": f"GitHub Models ({model_label})",
        "norms": blind_norms,
    }
    res = evaluate_pack_pair(pack_a, blind_pack, compact_ast=compact_ast)
    out = {
        "status": "Z3_EQUIVALENCE_PROVED" if res["ok"] else "Z3_DISAGREEMENT",
        "model": model_label,
        "compact_ast": compact_ast,
        "chunks": len(chunks),
        **res,
    }
    return (0 if res["ok"] else 1), out


def self_test() -> int:
    # 1. Chunking check: 7 items -> [3, 3, 1]
    chunks = chunk_norms([{"norm_id": f"s{i}"} for i in range(7)], 3)
    assert [len(c) for c in chunks] == [3, 3, 1], f"Unexpected chunk lengths: {[len(c) for c in chunks]}"

    pack_a, xml_bytes = _make_self_test_pack()

    # 2. Clean equivalent pair (renamed vars + De Morgan rewrite) must pass
    pack_b_ok = copy.deepcopy(pack_a)
    for item in pack_b_ok["norms"]:
        item["elements"] = list(reversed(item["elements"]))
        rename = {e["id"]: f"blind_{e['id']}" for e in item["elements"]}
        for e in item["elements"]:
            e["id"] = rename[e["id"]]
        item["trigger"] = _rewrite_var_ids(item.get("trigger"), rename)
        item["holds"] = _rewrite_var_ids(item["holds"], rename)
        for s in item["seats"]:
            s["questions"] = {rename[k]: v for k, v in s["questions"].items()}
    r12 = pack_b_ok["norms"][1]["holds"]["any"]
    pack_b_ok["norms"][1]["holds"] = {"not": {"all": [{"not": r12[0]}, {"not": r12[1]}]}}

    ok_res = evaluate_pack_pair(pack_a, pack_b_ok, xml_bytes=xml_bytes)
    assert ok_res["ok"] and ok_res["comparison"]["agreed"] == 2, ok_res

    # 3. Polarity mismatch must fail
    bad_pol = copy.deepcopy(pack_b_ok)
    bad_pol["norms"][0]["scope"]["verdict_polarity"] = "bar_or_exclusion"
    pol_res = evaluate_pack_pair(pack_a, bad_pol, xml_bytes=xml_bytes)
    assert not pol_res["ok"], pol_res

    # 4. Integer boundary shift (mul by 11 instead of 10 on BGB s37) must fail with Z3 counterexample
    bad_bound = copy.deepcopy(pack_b_ok)
    bad_bound["norms"][0]["holds"]["all"][1]["any"][1]["all"][1]["ge"][0]["mul"][1]["int"] = 11
    bnd_res = evaluate_pack_pair(pack_a, bad_bound, xml_bytes=xml_bytes)
    assert not bnd_res["ok"] and bnd_res["comparison"]["results"][0]["counterexample"] is not None, bnd_res

    # 4b. Silent <-> Negated trigger corruption must fail as z3_disagreement
    bad_trig = copy.deepcopy(pack_b_ok)
    bad_trig["norms"][0]["trigger"] = {"all": [{"var": "blind_verlangen_gestellt"}, {"var": "blind_in_schriftform"}]}
    trig_res = evaluate_pack_pair(pack_a, bad_trig, xml_bytes=xml_bytes)
    assert not trig_res["ok"] and trig_res["stage"] == "z3_disagreement", trig_res

    # 4c. Integer [min, max] truncation on Pack B must fail
    bad_rng = copy.deepcopy(pack_b_ok)
    for e in bad_rng["norms"][0]["elements"]:
        if e["kind"] != "BOOL":
            e["max"] = int(e["max"]) - 10
            break
    rng_res = evaluate_pack_pair(pack_a, bad_rng, xml_bytes=xml_bytes)
    assert not rng_res["ok"] and rng_res["stage"] == "z3_disagreement" and rng_res["comparison"]["results"][0]["counterexample"] is not None, rng_res

    # 4d. Strict Pack B gate failure (Gate 7 open-texture epistemic mislabeling or Gate 14) must block on audit_pack_b
    bad_b_g7 = copy.deepcopy(pack_b_ok)
    bad_b_g7["norms"][1]["elements"][0]["epistemic"] = "tier1_fact"
    for e in bad_b_g7["norms"][1]["elements"]:
        if "unbefugt" in e.get("xml_anchor", "").lower():
            e["epistemic"] = "tier1_fact"
    b7_res = evaluate_pack_pair(pack_a, bad_b_g7, xml_bytes=xml_bytes)
    assert not b7_res["ok"] and b7_res["stage"] == "audit_pack_b", b7_res

    # 5. Request headers must use application/json (no vnd.github+json/X-GitHub-Api-Version), and missing creds/infra errors must return exit 2
    req_chk = _build_model_request(GITHUB_MODELS_URL, model="openai/gpt-4o-mini", token="dummy", prompt="ping")
    hdrs_low = {k.lower(): v for k, v in req_chk.header_items()}
    assert hdrs_low.get("accept") == "application/json", hdrs_low
    assert "x-github-api-version" not in hdrs_low, hdrs_low
    saved_or = os.environ.pop("OPENROUTER_API_KEY", None)
    try:
        rc_tok, out_tok = verify_with_github_models(pack_a, model="openai/gpt-4o-mini", chunk_size=1, token="")
    finally:
        if saved_or is not None:
            os.environ["OPENROUTER_API_KEY"] = saved_or
    assert rc_tok == 2 and out_tok["status"] == "RATE_LIMITED_OR_UNAVAILABLE", (rc_tok, out_tok)
    orig_call = globals()["_call_github_models"]
    try:
        globals()["_call_github_models"] = lambda prompt, *, model, token, timeout=90: (None, "MODEL_INFRA_ERR: empty content (finish_reason=length, refusal=None)")
        rc_trunc, out_trunc = verify_with_github_models(pack_a, model="openai/gpt-4o-mini", chunk_size=1, token="dummy")
        assert rc_trunc == 2 and out_trunc["status"] == "RATE_LIMITED_OR_UNAVAILABLE", (rc_trunc, out_trunc)
    finally:
        globals()["_call_github_models"] = orig_call

    # RT-02: skip-only pack with non-meta/repealed reason must fail closed (never bypass)
    sk_bad_pack = copy.deepcopy(pack_a)
    sk_bad_pack["wave"] = 4
    sk_bad_pack["norms"] = []
    sk_bad_pack["skip_norms"] = [{
        "norm_id": "s12",
        "enbez": "§ 12",
        "reason": "tier3_pure_balancing",
        "note": "Attempting skip bypass on tier3 reason without substantive audit.",
    }]
    # Audit Gate 13 or blind_verify_pack skip-only guard must reject (exit 1)
    rc_sk, out_sk = verify_with_github_models(sk_bad_pack, model="openai/gpt-4o-mini", chunk_size=1, token="dummy")
    assert rc_sk == 1 and not out_sk.get("ok"), (rc_sk, out_sk)

    # RT-05: single-norm alignment mismatch must continue model_chain rather than returning ok=[]
    single_pack = copy.deepcopy(pack_a)
    single_pack["norms"] = [pack_a["norms"][0]]
    calls_seen: list[str] = []

    def _align_fallback(prompt: str, *, model: str, token: str, timeout: int = 90) -> tuple[dict[str, Any] | None, str]:
        calls_seen.append(model)
        if model == "m_bad":
            return {"norms": []}, "ok"
        return {"norms": [copy.deepcopy(single_pack["norms"][0])]}, "ok"

    try:
        globals()["_call_github_models"] = _align_fallback
        rc_aln, out_aln = verify_with_github_models(
            single_pack,
            model="m_bad",
            fallback_models=["m_good"],
            chunk_size=1,
            token="dummy",
        )
    finally:
        globals()["_call_github_models"] = orig_call
    assert calls_seen == ["m_bad", "m_good"] and rc_aln == 0 and out_aln.get("ok"), (calls_seen, rc_aln, out_aln)

    # RT-05b: compact_ast=True omits seats & label_de/en from Pack B while proving Z3 equivalence & enforcing Gates 1-8,11-15
    pack_b_compact = copy.deepcopy(pack_b_ok)
    for item in pack_b_compact["norms"]:
        item.pop("seats", None)
        for e in item["elements"]:
            e.pop("label_de", None)
            e.pop("label_en", None)
    cmp_c = evaluate_pack_pair(pack_a, pack_b_compact, xml_bytes=xml_bytes, compact_ast=True)
    assert cmp_c["ok"] and cmp_c["comparison"]["agreed"] == 2, cmp_c
    bad_compact_pol = copy.deepcopy(pack_b_compact)
    bad_compact_pol["norms"][0]["scope"]["verdict_polarity"] = "bar_or_exclusion"
    cmp_c_bad = evaluate_pack_pair(pack_a, bad_compact_pol, xml_bytes=xml_bytes, compact_ast=True)
    assert not cmp_c_bad["ok"] and cmp_c_bad["stage"] == "audit_pack_b", cmp_c_bad
    bad_compact_bnd = copy.deepcopy(pack_b_compact)
    bad_compact_bnd["norms"][0]["holds"]["all"][1]["any"][1]["all"][1]["ge"][0]["mul"][1]["int"] = 11
    cmp_c_bnd = evaluate_pack_pair(pack_a, bad_compact_bnd, xml_bytes=xml_bytes, compact_ast=True)
    assert not cmp_c_bnd["ok"] and cmp_c_bnd["stage"] == "z3_disagreement", cmp_c_bnd
    bad_compact_g7 = copy.deepcopy(pack_b_compact)
    for e in bad_compact_g7["norms"][1]["elements"]:
        if "unbefugt" in e.get("xml_anchor", "").lower():
            e["epistemic"] = "tier1_fact"
    cmp_c_g7 = evaluate_pack_pair(pack_a, bad_compact_g7, xml_bytes=xml_bytes, compact_ast=True)
    assert not cmp_c_g7["ok"] and cmp_c_g7["stage"] == "audit_pack_b", cmp_c_g7

    # Also test compact_ast=_call_github_models wrapper via verify_with_github_models
    calls_cmp: list[str] = []

    def _compact_mock(prompt: str, *, model: str, token: str, timeout: int = 90, compact_ast: bool = False) -> tuple[dict[str, Any] | None, str]:
        assert compact_ast is True
        assert "schema=" in prompt
        for tok in ('"epistemic"', '"tier1_fact"', '"tier2_penumbra"', '"verdict_polarity"', '"holds"'):
            assert tok not in prompt, f"schema_frozen leaked {tok}"
        calls_cmp.append(model)
        return {"norms": [copy.deepcopy(pack_b_compact["norms"][0])]}, "ok"

    try:
        globals()["_call_github_models"] = _compact_mock
        rc_c, out_c = verify_with_github_models(
            single_pack,
            model="openai/gpt-4o-mini",
            fallback_models=[],
            chunk_size=1,
            token="dummy",
            compact_ast=True,
        )
    finally:
        globals()["_call_github_models"] = orig_call
    assert rc_c == 0 and out_c["ok"] and out_c.get("compact_ast") is True, (rc_c, out_c)

    print(json.dumps({
        "status": "BLIND_VERIFY_PACK_SELFTEST_PASS",
        "chunks_7_by_3": [len(c) for c in chunks],
        "agreed_clean": ok_res["comparison"]["agreed"],
        "compact_ast_agreed": cmp_c["comparison"]["agreed"],
        "boundary_counterexample": bnd_res["comparison"]["results"][0]["counterexample"],
        "infra_err_exit_code": rc_trunc,
    }))
    return 0


def main(argv: list[str]) -> int:
    if argv == ["--self-test"]:
        return self_test()
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--pack", type=pathlib.Path, help="Author normvm.pack.v1 JSON path")
    ap.add_argument("--blind", type=pathlib.Path, help="Independent blind pack JSON path")
    ap.add_argument("--github-models", action="store_true", help="Run blind reviewer via GitHub Models (GITHUB_TOKEN)")
    ap.add_argument("--model", default="openai/gpt-4o-mini")
    ap.add_argument("--chunk-size", type=int, default=1)
    ap.add_argument("--compact-ast", action="store_true", help="Omit seats/labels on blind Pack B (~85% fewer output tokens)")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args(argv)

    if args.self_test:
        return self_test()
    if not args.pack:
        ap.error("--pack is required unless --self-test is passed")
    pack_a = json.loads(args.pack.read_text(encoding="utf-8"))

    if args.blind:
        pack_b = json.loads(args.blind.read_text(encoding="utf-8"))
        res = evaluate_pack_pair(pack_a, pack_b, compact_ast=args.compact_ast)
        out = {"status": "Z3_EQUIVALENCE_PROVED" if res["ok"] else "Z3_DISAGREEMENT", **res}
        print(json.dumps(out, ensure_ascii=False, indent=2) if args.json else json.dumps(out, ensure_ascii=False))
        return 0 if res["ok"] else 1

    if args.github_models:
        token = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN") or ""
        rc, out = verify_with_github_models(
            pack_a,
            model=args.model,
            chunk_size=args.chunk_size,
            token=token,
            compact_ast=args.compact_ast,
        )
        print(json.dumps(out, ensure_ascii=False, indent=2) if args.json else json.dumps(out, ensure_ascii=False))
        return rc

    ap.error("specify --blind <file> or --github-models")
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
