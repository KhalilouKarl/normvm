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
import concurrent.futures
import copy
import inspect
import json
import os
import pathlib
import re
import sys
import threading
import urllib.error
import urllib.request
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from audit_tatbestand_semantic import _make_self_test_pack, audit_pack_data  # noqa: E402
from diff_review_pack import _rewrite_var_ids, compare_packs, render_blind_review_prompt  # noqa: E402
from xml_pins import ensure_xml  # noqa: E402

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


class EndpointCircuitBreaker:
    """Thread-safe circuit breaker tracking endpoint health across models, chunks, and optional runs."""

    HARD_TRIP_STATUS_CODES = frozenset({401, 403, 429})

    def __init__(
        self,
        *,
        transient_threshold: int = 2,
        state_file: pathlib.Path | str | None = None,
    ) -> None:
        if transient_threshold < 1:
            raise ValueError("transient_threshold must be >= 1")
        self._lock = threading.Lock()
        self._transient_threshold = transient_threshold
        self._tripped: dict[str, str] = {}
        self._consecutive_failures: dict[str, int] = {}
        self._state_file: pathlib.Path | None = pathlib.Path(state_file) if state_file is not None else None
        if self._state_file is not None:
            self._load_state_unlocked()

    def _load_state_unlocked(self) -> None:
        if self._state_file is None or not self._state_file.is_file():
            return
        try:
            data = json.loads(self._state_file.read_text(encoding="utf-8"))
        except Exception:
            return
        tripped = data.get("tripped") if isinstance(data, dict) else None
        if isinstance(tripped, dict):
            for url, reason in tripped.items():
                if isinstance(url, str) and url:
                    self._tripped[url] = str(reason)

    def _save_state_unlocked(self) -> None:
        if self._state_file is None:
            return
        try:
            self._state_file.parent.mkdir(parents=True, exist_ok=True)
            tmp_path = self._state_file.parent / f".{self._state_file.name}.{os.getpid()}.{threading.get_ident()}.tmp"
            payload = json.dumps({"tripped": dict(self._tripped)}, ensure_ascii=False, sort_keys=True)
            tmp_path.write_text(payload, encoding="utf-8")
            os.replace(tmp_path, self._state_file)
        except OSError:
            pass

    def save(self) -> None:
        with self._lock:
            self._save_state_unlocked()

    def is_tripped(self, url: str) -> bool:
        with self._lock:
            return url in self._tripped

    def tripped_reason(self, url: str) -> str | None:
        with self._lock:
            return self._tripped.get(url)

    def tripped_endpoints(self) -> dict[str, str]:
        with self._lock:
            return dict(self._tripped)

    def all_tripped(self, urls: list[str] | tuple[str, ...]) -> bool:
        if not urls:
            return True
        with self._lock:
            return all(u in self._tripped for u in urls)

    def record_success(self, url: str) -> None:
        with self._lock:
            self._consecutive_failures[url] = 0

    def record_hard_failure(self, url: str, reason: str) -> None:
        with self._lock:
            self._tripped[url] = reason
            self._save_state_unlocked()

    def record_transient_failure(self, url: str, reason: str) -> bool:
        with self._lock:
            count = self._consecutive_failures.get(url, 0) + 1
            self._consecutive_failures[url] = count
            if count >= self._transient_threshold:
                self._tripped[url] = f"{count} consecutive transient failures ({reason})"
                self._save_state_unlocked()
                return True
            return False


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
    circuit_breaker: EndpointCircuitBreaker | None = None,
    abort_event: threading.Event | None = None,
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
        host = url.split("/")[2]
        if abort_event is not None and abort_event.is_set():
            return None, "ABORTED: peer chunk exhausted all endpoints"
        if circuit_breaker is not None and circuit_breaker.is_tripped(url):
            errs.append(f"{host} CIRCUIT_OPEN: {circuit_breaker.tripped_reason(url)}")
            continue
        req = _build_model_request(url, model=ep_model, token=ep_tok, prompt=prompt, compact_ast=compact_ast)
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
                parsed = _extract_json_object(content)
                if circuit_breaker is not None:
                    circuit_breaker.record_success(url)
                return parsed, "ok"
            except Exception as exc:
                errs.append(f"{host} MODEL_INFRA_ERR: invalid/truncated JSON (finish_reason={finish_reason}): {exc}")
                continue
        except urllib.error.HTTPError as exc:
            detail = ""
            try:
                detail = exc.read().decode("utf-8", errors="replace")[:300]
            except Exception:
                pass
            if exc.code in EndpointCircuitBreaker.HARD_TRIP_STATUS_CODES:
                errs.append(f"{host} HTTP {exc.code}: {detail}")
                if circuit_breaker is not None:
                    circuit_breaker.record_hard_failure(url, f"HTTP {exc.code}")
            elif 500 <= exc.code < 600:
                errs.append(f"{host} HTTP {exc.code}: {detail}")
                if circuit_breaker is not None:
                    circuit_breaker.record_transient_failure(url, f"HTTP {exc.code}")
            else:
                errs.append(f"{host} HTTP_ERR_{exc.code}: {detail}")
        except (urllib.error.URLError, TimeoutError, OSError) as exc:
            errs.append(f"{host} NET_ERR: {exc}")
            if circuit_breaker is not None:
                circuit_breaker.record_transient_failure(url, f"NET_ERR: {exc}")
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
    max_workers: int = 3,
    timeout: int = 90,
    circuit_breaker: EndpointCircuitBreaker | None = None,
    endpoint_state_file: pathlib.Path | str | None = None,
    xml_bytes: bytes | None = None,
    compact_ast: bool = False,
) -> tuple[int, dict[str, Any]]:
    if max_workers < 1:
        raise ValueError("max_workers must be >= 1")
    if timeout <= 0:
        raise ValueError("timeout must be > 0")

    if xml_bytes is None and pack_a.get("law_slug") and pack_a.get("xml_sha256"):
        xml_path = ensure_xml(pack_a["law_slug"], pack_a["xml_sha256"], quiet=True)
        if xml_path is not None:
            xml_bytes = xml_path.read_bytes()

    audit_a = audit_pack_data(pack_a, strict=True, xml_bytes=xml_bytes)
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

    configured_urls: list[str] = []
    if token.strip():
        configured_urls.append(GITHUB_MODELS_URL)
    if or_key:
        configured_urls.append(OPENROUTER_MODELS_URL)

    breaker = circuit_breaker if circuit_breaker is not None else EndpointCircuitBreaker(state_file=endpoint_state_file)
    abort_event = threading.Event()
    model_chain = list(dict.fromkeys([model, *(DEFAULT_FALLBACK_MODELS if fallback_models is None else fallback_models)]))
    used_models: list[str] = []
    used_models_lock = threading.Lock()

    call_fn = _call_github_models
    try:
        call_params = inspect.signature(call_fn).parameters
        accepts_varkw = any(p.kind == inspect.Parameter.VAR_KEYWORD for p in call_params.values())
        pass_breaker = accepts_varkw or "circuit_breaker" in call_params
        pass_abort = accepts_varkw or "abort_event" in call_params
        pass_timeout = accepts_varkw or "timeout" in call_params
        pass_compact = accepts_varkw or "compact_ast" in call_params
    except (TypeError, ValueError):
        pass_breaker = True
        pass_abort = True
        pass_timeout = True
        pass_compact = True

    def _invoke_model(prompt: str, *, cur_model: str) -> tuple[dict[str, Any] | None, str]:
        kwargs: dict[str, Any] = {"model": cur_model, "token": token}
        if pass_timeout:
            kwargs["timeout"] = timeout
        if pass_breaker:
            kwargs["circuit_breaker"] = breaker
        if pass_abort:
            kwargs["abort_event"] = abort_event
        if pass_compact:
            kwargs["compact_ast"] = compact_ast
        return call_fn(prompt, **kwargs)

    def _run_chunk(sub_norms: list[dict[str, Any]], tag: str, m_idx: int) -> tuple[list[dict[str, Any]] | None, int, str]:
        if abort_event.is_set():
            return None, m_idx, "ABORTED: peer chunk exhausted all endpoints"
        if pass_breaker and breaker.all_tripped(configured_urls):
            return None, m_idx, f"CIRCUIT_OPEN: all endpoints tripped ({breaker.tripped_endpoints()})"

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
            "agent_badge": f"GitHub Models ({model_chain[m_idx] if m_idx < len(model_chain) else model})",
            "norms": sub_norms,
        }
        prompt = render_blind_review_prompt(chunk_pack, schema_frozen=compact_ast, xml_bytes=xml_bytes)

        last_err = "unknown"
        idx = m_idx
        while idx < len(model_chain):
            if abort_event.is_set():
                return None, idx, "ABORTED: peer chunk exhausted all endpoints"
            if pass_breaker and breaker.all_tripped(configured_urls):
                last_err = f"CIRCUIT_OPEN: all endpoints tripped ({breaker.tripped_endpoints()})"
                break
            cur_model = model_chain[idx]
            raw_obj, st = _invoke_model(prompt, cur_model=cur_model)
            if raw_obj is not None:
                aligned = _align_blind_chunk_metadata(chunk_pack, raw_obj)
                if len(aligned) == len(sub_norms):
                    with used_models_lock:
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

    chunks = chunk_norms(pack_a["norms"], chunk_size)
    chunk_results: list[list[dict[str, Any]] | None] = [None] * len(chunks)
    active_idx = 0

    try:
        # Probe chunk 1 first to warm up the circuit breaker and active model index.
        got_first, active_idx, st_first = _run_chunk(chunks[0], "c1", active_idx)
        if got_first is None:
            return 2, {
                "status": "RATE_LIMITED_OR_UNAVAILABLE",
                "ok": False,
                "chunk": 1,
                "chunks": len(chunks),
                "models_tried": model_chain,
                "reason": st_first,
            }
        chunk_results[0] = got_first

        if len(chunks) > 1:
            if max_workers == 1:
                for idx, chunk in enumerate(chunks[1:], 2):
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
                    chunk_results[idx - 1] = got
            else:
                pool_size = min(max_workers, len(chunks) - 1)
                failed_chunk: tuple[int, str] | None = None
                with concurrent.futures.ThreadPoolExecutor(max_workers=pool_size) as executor:
                    future_to_idx = {
                        executor.submit(_run_chunk, chunk, f"c{idx}", active_idx): idx
                        for idx, chunk in enumerate(chunks[1:], 2)
                    }
                    for fut in concurrent.futures.as_completed(future_to_idx):
                        idx = future_to_idx[fut]
                        got, _, st = fut.result()
                        if got is None:
                            abort_event.set()
                            for pending in future_to_idx:
                                pending.cancel()
                            if failed_chunk is None:
                                failed_chunk = (idx, st)
                            break
                        chunk_results[idx - 1] = got
                if failed_chunk is not None:
                    fail_idx, fail_st = failed_chunk
                    return 2, {
                        "status": "RATE_LIMITED_OR_UNAVAILABLE",
                        "ok": False,
                        "chunk": fail_idx,
                        "chunks": len(chunks),
                        "models_tried": model_chain,
                        "reason": fail_st,
                    }
    finally:
        breaker.save()

    blind_norms: list[dict[str, Any]] = []
    for chunk_out in chunk_results:
        assert chunk_out is not None
        blind_norms.extend(chunk_out)

    ordered_models = sorted(used_models, key=lambda m: model_chain.index(m) if m in model_chain else len(model_chain))
    model_label = ",".join(ordered_models) if ordered_models else model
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
    res = evaluate_pack_pair(pack_a, blind_pack, xml_bytes=xml_bytes, compact_ast=compact_ast)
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

    # 6. EndpointCircuitBreaker unit checks (immediate 401/403/429 trip, 2x transient trip, reset on success, state persistence)
    import tempfile
    import time

    test_transient_url = "https://models.example.invalid/chat/completions"
    with tempfile.TemporaryDirectory() as tmpdir:
        state_path = pathlib.Path(tmpdir) / "endpoint_state.json"
        cb = EndpointCircuitBreaker(state_file=state_path)
        assert not cb.is_tripped(GITHUB_MODELS_URL)
        cb.record_hard_failure(GITHUB_MODELS_URL, "HTTP 429")
        assert cb.is_tripped(GITHUB_MODELS_URL)
        # Transient failures: 1st does not trip, success resets, 2 consecutive trips
        assert not cb.record_transient_failure(test_transient_url, "HTTP 503")
        assert not cb.is_tripped(test_transient_url)
        cb.record_success(test_transient_url)
        assert not cb.record_transient_failure(test_transient_url, "NET_ERR: timeout")
        assert not cb.is_tripped(test_transient_url)
        assert cb.record_transient_failure(test_transient_url, "HTTP 502")
        assert cb.is_tripped(test_transient_url)
        # Reload persisted state into a fresh breaker instance
        cb2 = EndpointCircuitBreaker(state_file=state_path)
        assert cb2.is_tripped(GITHUB_MODELS_URL) and cb2.is_tripped(test_transient_url)
        assert not cb2.is_tripped(OPENROUTER_MODELS_URL)

    # 7. Circuit breaker + bounded concurrency + deterministic order + single XML load via mocked urlopen
    class _FakeResp:
        def __init__(self, payload: dict[str, Any]) -> None:
            self.status = 200
            self.headers = {"Content-Type": "application/json"}
            self._raw = json.dumps({
                "choices": [{"finish_reason": "stop", "message": {"content": json.dumps(payload)}}]
            }).encode("utf-8")

        def read(self) -> bytes:
            return self._raw

        def __enter__(self) -> _FakeResp:
            return self

        def __exit__(self, *args: Any) -> bool:
            return False

    # Build a 6-norm pack (6 chunks with chunk_size=1) from pack_a's two valid norms
    multi_pack = copy.deepcopy(pack_a)
    multi_pack["norms"] = []
    for k in range(6):
        n_copy = copy.deepcopy(pack_a["norms"][k % 2])
        n_copy["unit_slug"] = f"{n_copy['unit_slug']}_c{k + 1}"
        multi_pack["norms"].append(n_copy)

    # 7a. Chunk-1 exhaustion: both endpoints return 429 -> must make only 2 HTTP calls (not 8 across 4 models)
    orig_urlopen = urllib.request.urlopen
    saved_or_key = os.environ.get("OPENROUTER_API_KEY")
    os.environ["OPENROUTER_API_KEY"] = "dummy-or"
    exhaust_calls: list[str] = []

    def _urlopen_all_429(req: urllib.request.Request, timeout: int = 90) -> Any:
        exhaust_calls.append(req.full_url)
        raise urllib.error.HTTPError(req.full_url, 429, "Too Many Requests", hdrs=None, fp=None)  # type: ignore[arg-type]

    try:
        urllib.request.urlopen = _urlopen_all_429  # type: ignore[assignment]
        rc_exh, out_exh = verify_with_github_models(
            multi_pack,
            model="openai/gpt-4o-mini",
            chunk_size=1,
            token="dummy-gh",
            max_workers=3,
            xml_bytes=xml_bytes,
        )
    finally:
        urllib.request.urlopen = orig_urlopen  # type: ignore[assignment]
    assert rc_exh == 2 and out_exh["status"] == "RATE_LIMITED_OR_UNAVAILABLE", (rc_exh, out_exh)
    assert len(exhaust_calls) == 2, f"Expected 2 HTTP calls on chunk-1 exhaustion, got {len(exhaust_calls)}: {exhaust_calls}"

    # 7b. 1 dead 429 endpoint + 1 healthy OpenRouter endpoint across 6 chunks:
    # - Total HTTP calls must be 1 (tripped on chunk 1) + 6 (healthy) = 7 (instead of 12)
    # - Bounded concurrency with max_workers=3 must achieve in_flight >= 2 and <= 3
    # - Later chunks finish faster than earlier chunks, yet norm order stays deterministic
    # - Statute XML is loaded from disk at most once per pack
    import diff_review_pack as _drp

    orig_ensure_xml_bv = globals()["ensure_xml"]
    orig_ensure_xml_drp = _drp.ensure_xml
    xml_ensure_calls = 0

    def _counting_ensure_xml(*args: Any, **kwargs: Any) -> Any:
        nonlocal xml_ensure_calls
        xml_ensure_calls += 1
        return orig_ensure_xml_bv(*args, **kwargs)

    call_lock = threading.Lock()
    http_calls: list[str] = []
    in_flight = 0
    max_in_flight = 0
    norm_by_slug = {n["unit_slug"]: n for n in multi_pack["norms"]}

    def _urlopen_one_dead(req: urllib.request.Request, timeout: int = 90) -> Any:
        nonlocal in_flight, max_in_flight
        url = req.full_url
        with call_lock:
            http_calls.append(url)
        if url == GITHUB_MODELS_URL:
            raise urllib.error.HTTPError(url, 429, "Too Many Requests", hdrs=None, fp=None)  # type: ignore[arg-type]
        body = json.loads(req.data.decode("utf-8"))  # type: ignore[union-attr]
        user_prompt = body["messages"][1]["content"]
        matched_norm = next(n for slug, n in norm_by_slug.items() if f"/{slug} " in user_prompt)
        chunk_num = int(matched_norm["unit_slug"].rsplit("_c", 1)[1])
        with call_lock:
            in_flight += 1
            if in_flight > max_in_flight:
                max_in_flight = in_flight
        try:
            # Make later chunks finish faster to test deterministic ordering
            time.sleep(0.06 if chunk_num <= 2 else 0.02)
        finally:
            with call_lock:
                in_flight -= 1
        return _FakeResp({"norms": [copy.deepcopy(matched_norm)]})

    try:
        urllib.request.urlopen = _urlopen_one_dead  # type: ignore[assignment]
        globals()["ensure_xml"] = _counting_ensure_xml
        _drp.ensure_xml = _counting_ensure_xml
        rc_conc, out_conc = verify_with_github_models(
            multi_pack,
            model="openai/gpt-4o-mini",
            chunk_size=1,
            token="dummy-gh",
            max_workers=3,
        )
    finally:
        urllib.request.urlopen = orig_urlopen  # type: ignore[assignment]
        globals()["ensure_xml"] = orig_ensure_xml_bv
        _drp.ensure_xml = orig_ensure_xml_drp
        if saved_or_key is None:
            os.environ.pop("OPENROUTER_API_KEY", None)
        else:
            os.environ["OPENROUTER_API_KEY"] = saved_or_key

    assert rc_conc == 0 and out_conc["ok"], (rc_conc, out_conc)
    assert len(http_calls) == 7, f"Expected 7 HTTP calls (1 tripped + 6 healthy), got {len(http_calls)}"
    assert 2 <= max_in_flight <= 3, f"Expected bounded concurrency in [2, 3], got max_in_flight={max_in_flight}"
    assert xml_ensure_calls <= 1, f"Expected <=1 ensure_xml call per pack, got {xml_ensure_calls}"
    got_slugs = [r["unit_slug"] for r in out_conc["comparison"]["results"]]
    exp_slugs = [n["unit_slug"] for n in multi_pack["norms"]]
    assert got_slugs == exp_slugs, f"Non-deterministic norm order: {got_slugs} != {exp_slugs}"

    # 7c. max_workers=1 must remain strictly sequential (max_in_flight == 1)
    os.environ["OPENROUTER_API_KEY"] = "dummy-or"
    http_calls.clear()
    in_flight = 0
    max_in_flight = 0
    try:
        urllib.request.urlopen = _urlopen_one_dead  # type: ignore[assignment]
        rc_seq, out_seq = verify_with_github_models(
            multi_pack,
            model="openai/gpt-4o-mini",
            chunk_size=1,
            token="dummy-gh",
            max_workers=1,
            xml_bytes=xml_bytes,
        )
    finally:
        urllib.request.urlopen = orig_urlopen  # type: ignore[assignment]
        if saved_or_key is None:
            os.environ.pop("OPENROUTER_API_KEY", None)
        else:
            os.environ["OPENROUTER_API_KEY"] = saved_or_key
    assert rc_seq == 0 and out_seq["ok"] and max_in_flight == 1, (rc_seq, max_in_flight)

    # 7d. Mid-run exhaustion must cancel queued futures and fail closed (exit 2)
    os.environ["OPENROUTER_API_KEY"] = "dummy-or"
    mid_calls: list[str] = []

    def _urlopen_mid_exhaust(req: urllib.request.Request, timeout: int = 90) -> Any:
        url = req.full_url
        with call_lock:
            mid_calls.append(url)
            call_num = len(mid_calls)
        if url == GITHUB_MODELS_URL:
            raise urllib.error.HTTPError(url, 429, "Too Many Requests", hdrs=None, fp=None)  # type: ignore[arg-type]
        # Chunk 1 succeeds on OpenRouter (2nd call); subsequent OpenRouter calls return 429
        if call_num == 2:
            body = json.loads(req.data.decode("utf-8"))  # type: ignore[union-attr]
            user_prompt = body["messages"][1]["content"]
            matched_norm = next(n for slug, n in norm_by_slug.items() if f"/{slug} " in user_prompt)
            return _FakeResp({"norms": [copy.deepcopy(matched_norm)]})
        time.sleep(0.02)
        raise urllib.error.HTTPError(url, 429, "Too Many Requests", hdrs=None, fp=None)  # type: ignore[arg-type]

    try:
        urllib.request.urlopen = _urlopen_mid_exhaust  # type: ignore[assignment]
        rc_mid, out_mid = verify_with_github_models(
            multi_pack,
            model="openai/gpt-4o-mini",
            chunk_size=1,
            token="dummy-gh",
            max_workers=2,
            xml_bytes=xml_bytes,
        )
    finally:
        urllib.request.urlopen = orig_urlopen  # type: ignore[assignment]
        if saved_or_key is None:
            os.environ.pop("OPENROUTER_API_KEY", None)
        else:
            os.environ["OPENROUTER_API_KEY"] = saved_or_key
    assert rc_mid == 2 and out_mid["status"] == "RATE_LIMITED_OR_UNAVAILABLE", (rc_mid, out_mid)
    # 2 calls on chunk 1 + at most 2 concurrent in-flight worker calls on chunk 2/3 before trip & cancel (<< 2 + 5*4)
    assert len(mid_calls) <= 4, f"Expected fail-fast cancellation <=4 HTTP calls, got {len(mid_calls)}"

    print(json.dumps({
        "status": "BLIND_VERIFY_PACK_SELFTEST_PASS",
        "chunks_7_by_3": [len(c) for c in chunks],
        "agreed_clean": ok_res["comparison"]["agreed"],
        "compact_ast_agreed": cmp_c["comparison"]["agreed"],
        "boundary_counterexample": bnd_res["comparison"]["results"][0]["counterexample"],
        "infra_err_exit_code": rc_trunc,
        "chunk1_exhaustion_calls": len(exhaust_calls),
        "concurrent_calls_6chunks_1dead": 7,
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
    ap.add_argument("--max-workers", type=int, default=3, help="Max concurrent chunk requests (default: 3, min: 1)")
    ap.add_argument("--timeout", type=int, default=90, help="HTTP request timeout in seconds (default: 90)")
    ap.add_argument("--endpoint-state-file", type=pathlib.Path, default=None, help="Optional JSON file to persist tripped endpoints across runs")
    ap.add_argument("--compact-ast", action="store_true", help="Omit seats/labels on blind Pack B (~85% fewer output tokens)")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args(argv)

    if args.self_test:
        return self_test()
    if args.max_workers < 1:
        ap.error("--max-workers must be >= 1")
    if args.timeout <= 0:
        ap.error("--timeout must be > 0")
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
            max_workers=args.max_workers,
            timeout=args.timeout,
            endpoint_state_file=args.endpoint_state_file,
            compact_ast=args.compact_ast,
        )
        print(json.dumps(out, ensure_ascii=False, indent=2) if args.json else json.dumps(out, ensure_ascii=False))
        return rc

    ap.error("specify --blind <file> or --github-models")
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
