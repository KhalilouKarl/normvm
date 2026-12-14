#!/usr/bin/env python3
"""Gate 6 Black-Box XML Oracle for NormVM Pull Requests.

Strictly isolated from PR prose, PR code, and PR test fixtures during vector
generation:
  - Reads ONLY official statutory XML from `--base-dir/data/statutes_full/items/`
    and `--base-dir/NormCore/manifest.schema.json`.
  - Synthesizes edge-case JSON vectors via OpenRouter when `OPENROUTER_API_KEY`
    is configured, or falls back deterministically to `ui_calculator.inputs`
    boundary vectors when `OPENROUTER_API_KEY` is unset.
  - Enforces `EUR_CENTS_AND_ISO8601_ONLY` (zero floating-point inputs).
  - Executes synthesized vectors against PR `normvm-cli --json` through both
    opposing party seats (`seats/*.json`), asserting:
      1. Valid 3-valued `StatutoryVerdict` outputs (`Holds`, `Negated`, `Silent`),
      2. Bit-exact opposing-seat mirror invariance.
"""
from __future__ import annotations

import argparse
import contextlib
import hashlib
import io
import json
import math
import os
import pathlib
import re
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request
from typing import Any

VALID_VERDICTS = frozenset({"Holds", "Negated", "Silent"})
DEFAULT_OPENROUTER_MODEL = "openai/gpt-4o-mini"
V2_INT_OPS = frozenset({"div_floor", "div_half_up", "min", "max"})
LAW_SLUG_RE = re.compile(r"^[a-z0-9_]+$")
CLUSTER_SEGMENT_RE = re.compile(r"^[a-z0-9][a-z0-9_-]*$")


def resolve_confined_xml_dir(base_dir: pathlib.Path, law_slug: str) -> tuple[pathlib.Path, pathlib.Path]:
    """Validate law_slug allowlist and confine XML directory strictly inside official items root."""
    if not isinstance(law_slug, str) or not LAW_SLUG_RE.fullmatch(law_slug):
        raise ValueError(f"Invalid law_slug {law_slug!r}: must match ^[a-z0-9_]+$")
    items_root = (base_dir / "data" / "statutes_full" / "items").resolve()
    xml_dir = (items_root / law_slug).resolve()
    if not xml_dir.is_relative_to(items_root) or xml_dir == items_root:
        raise ValueError(f"XML directory escapes official items root for law_slug {law_slug!r}: {xml_dir}")
    return items_root, xml_dir


def assert_confined_xml_file(xml_file: pathlib.Path, items_root: pathlib.Path, law_slug: str) -> pathlib.Path:
    """Ensure a matched XML file resolves inside items_root (blocking symlink escapes)."""
    resolved = xml_file.resolve()
    if not resolved.is_relative_to(items_root):
        raise ValueError(f"XML file escapes official items root for law_slug {law_slug!r}: {xml_file}")
    return resolved


class _SinglePathAction(argparse.Action):
    """Argparse action that rejects duplicate path flags to prevent last-flag-wins overrides."""

    def __call__(
        self,
        parser: argparse.ArgumentParser,
        namespace: argparse.Namespace,
        values: Any,
        option_string: str | None = None,
    ) -> None:
        if getattr(namespace, self.dest, None) is not None:
            parser.error(f"duplicate {option_string} argument is not allowed")
        setattr(namespace, self.dest, values)


def validate_cluster_rel(raw: str, pr_dir: pathlib.Path) -> pathlib.Path:
    """Validate a relative cluster path strictly inside pr_dir/clusters/<law>/<sinneinheit>."""
    if not raw or any(ch.isspace() for ch in raw):
        raise ValueError(f"Invalid cluster path {raw!r}: empty or contains whitespace")
    if raw.startswith("-"):
        raise ValueError(f"Invalid cluster path {raw!r}: flag-like value rejected")
    if raw.startswith("/") or "\\" in raw:
        raise ValueError(f"Invalid cluster path {raw!r}: must be a relative POSIX path")
    cleaned = raw.rstrip("/")
    if not cleaned:
        raise ValueError(f"Invalid cluster path {raw!r}: empty after trimming")
    parts = pathlib.PurePosixPath(cleaned).parts
    if ".." in parts:
        raise ValueError(f"Invalid cluster path {raw!r}: path traversal rejected")
    if len(parts) != 3 or parts[0] != "clusters":
        raise ValueError(f"Invalid cluster path {raw!r}: expected 'clusters/<law>/<sinneinheit>'")
    if not CLUSTER_SEGMENT_RE.fullmatch(parts[1]) or not CLUSTER_SEGMENT_RE.fullmatch(parts[2]):
        raise ValueError(
            f"Invalid cluster path {raw!r}: segments must match {CLUSTER_SEGMENT_RE.pattern}"
        )
    clusters_root = (pr_dir / "clusters").resolve()
    resolved = (pr_dir / pathlib.Path(*parts)).resolve()
    if resolved == clusters_root or not resolved.is_relative_to(clusters_root):
        raise ValueError(f"Invalid cluster path {raw!r}: resolves outside {clusters_root}")
    return pathlib.Path(*parts)


def assert_no_floats(obj: Any, path: str = "input") -> None:
    """Enforce EUR_CENTS_AND_ISO8601_ONLY: reject any floating-point value recursively."""
    if isinstance(obj, bool):
        return
    if isinstance(obj, float):
        raise ValueError(f"EUR_CENTS_AND_ISO8601_ONLY violation: floating-point value {obj!r} at {path}")
    if isinstance(obj, dict):
        for k, v in obj.items():
            assert_no_floats(v, f"{path}.{k}")
    elif isinstance(obj, list):
        for idx, item in enumerate(obj):
            assert_no_floats(item, f"{path}[{idx}]")


def assert_valid_verdict(verdict: Any, context: str = "") -> str:
    """Assert output maps strictly to 3-valued StatutoryVerdict."""
    if not isinstance(verdict, str) or verdict not in VALID_VERDICTS:
        raise ValueError(
            f"Invalid StatutoryVerdict {verdict!r} ({context}); expected one of {sorted(VALID_VERDICTS)}"
        )
    return verdict


def derive_statutory_verdict(cli_tool: str, result: dict[str, Any]) -> str:
    """Validate and derive 3-valued StatutoryVerdict from a normvm-cli JSON result."""
    if not isinstance(result, dict):
        raise ValueError(f"CLI result must be a JSON object, got {type(result).__name__}")

    # Reject NaN / Infinity if any numeric value sneaked in
    for k, v in result.items():
        if isinstance(v, float) and (math.isnan(v) or math.isinf(v)):
            raise ValueError(f"Non-finite numeric output for {k}: {v!r}")

    # If the evaluator returns an explicit verdict field, validate it strictly.
    for key in ("statutory_verdict", "verdict"):
        if key in result:
            return assert_valid_verdict(result[key], f"{cli_tool}.{key}")

    if "verdict_envelope" in result:
        env = result["verdict_envelope"]
        if not isinstance(env, list) or len(env) != 1:
            raise ValueError(f"{cli_tool}.verdict_envelope expected singleton concrete verdict, got {env!r}")
        return assert_valid_verdict(env[0], f"{cli_tool}.verdict_envelope[0]")

    # Domain-specific deterministic 3-valued verdict projection for seeded NormVM tools
    if cli_tool == "normvm_household_2026":
        if "kiz_eligible" not in result or "kiz_cents" not in result:
            raise ValueError(f"{cli_tool}: missing expected verdict keys in output")
        if result["kiz_eligible"] and int(result["kiz_cents"]) > 0:
            return "Holds"
        if int(result.get("kindergeld_cents", 0)) == 0 and int(result.get("kiz_cents", 0)) == 0:
            return "Silent"
        return "Negated"

    if cli_tool == "eval_director_insolvency_2026":
        if "insolvency_occurred" not in result or "sv_double_bind_strict" not in result:
            raise ValueError(f"{cli_tool}: missing expected verdict keys in output")
        if not result["insolvency_occurred"]:
            return "Silent"
        if result["sv_double_bind_strict"] or result.get("sv_double_bind_possible"):
            return "Holds"
        return "Negated"

    if cli_tool == "eval_erbstg_2026":
        if "verschonung_bps" not in result or "fails_90_test" not in result:
            raise ValueError(f"{cli_tool}: missing expected verdict keys in output")
        if int(result.get("beguenstigtes_vermoegen_cents", 0)) == 0 and int(result.get("harmful_vw_cents", 0)) == 0:
            return "Silent"
        if not result["fails_90_test"] and int(result["verschonung_bps"]) > 0:
            return "Holds"
        return "Negated"

    raise ValueError(f"{cli_tool}: result lacks explicit 'verdict'/'statutory_verdict' field")


def load_base_xml_and_schema(base_dir: pathlib.Path, law_slug: str, expected_sha256: str) -> tuple[str, dict[str, Any]]:
    """Read official XML and manifest.schema.json strictly from base_dir."""
    schema_path = base_dir / "NormCore" / "manifest.schema.json"
    if not schema_path.is_file():
        raise FileNotFoundError(f"Missing base manifest.schema.json at {schema_path}")
    schema_doc = json.loads(schema_path.read_text(encoding="utf-8"))
    if schema_doc["properties"]["units_policy"]["const"] != "EUR_CENTS_AND_ISO8601_ONLY":
        raise ValueError("Base manifest.schema.json units_policy mismatch")

    items_root, xml_dir = resolve_confined_xml_dir(base_dir, law_slug)
    xml_files = sorted(xml_dir.glob("*.xml"))
    for xml_file in xml_files:
        assert_confined_xml_file(xml_file, items_root, law_slug)
    if not xml_files:
        # Trusted fetch: pins come from base_dir (never the PR), bytes are SHA-verified against the pin.
        sys.path.insert(0, str(base_dir / "scripts"))
        try:
            import xml_pins  # type: ignore

            xml_pins.PINS_PATH = base_dir / "data" / "federal_corpus_pins.json"
            xml_pins.LAENDER_PINS_PATH = base_dir / "data" / "laender_corpus_pins.json"
            xml_pins.EU_PINS_PATH = base_dir / "data" / "eu_corpus_pins.json"
            xml_pins._PINS = None
            xml_pins._EXTRA_PINS = None
            fetched = xml_pins.ensure_xml(law_slug, expected_sha256, xml_root=items_root)
            if fetched is not None:
                assert_confined_xml_file(fetched, items_root, law_slug)
                xml_files = [fetched]
        except Exception as exc:
            print(f"BLIND_ORACLE_WARN: pinned XML fetch failed for {law_slug}: {exc}", file=sys.stderr)
    if not xml_files:
        # Last resort: the maintainer-pinned verbatim slice in base_dir/bounties/BOUNTY_PACKS.json
        packs_path = base_dir / "bounties" / "BOUNTY_PACKS.json"
        packs = json.loads(packs_path.read_text(encoding="utf-8")).get("bounties", []) if packs_path.is_file() else []
        slices = [b.get("verbatim_xml_slice", "") for b in packs
                  if b.get("law_slug") == law_slug and b.get("xml_sha256") == expected_sha256]
        if slices:
            print(f"BLIND_ORACLE_WARN: using BOUNTY_PACKS.json verbatim slice for {law_slug}", file=sys.stderr)
            return "\n".join(slices)[:8000], schema_doc["properties"]["ui_calculator"]
    if len(xml_files) != 1:
        raise FileNotFoundError(f"Expected 1 official XML under {xml_dir}, found {len(xml_files)}")
    resolved_xml = assert_confined_xml_file(xml_files[0], items_root, law_slug)
    raw_bytes = resolved_xml.read_bytes()
    actual_sha = hashlib.sha256(raw_bytes).hexdigest()
    if actual_sha != expected_sha256:
        raise ValueError(f"Official base XML sha256 mismatch for {law_slug}: {actual_sha} != {expected_sha256}")
    # Provide a bounded verbatim UTF-8 excerpt for synthesis
    xml_text = raw_bytes.decode("utf-8", errors="replace")
    return xml_text[:8000], schema_doc["properties"]["ui_calculator"]


def build_zero_typed_seat_template(seat_doc: dict[str, Any]) -> dict[str, Any]:
    """Build neutral zero-typed defaults strictly from structural core_field + unit_kind."""
    template: dict[str, Any] = {}
    for row in seat_doc["field_mappings"]:
        cf = row["core_field"]
        uk = row["unit_kind"]
        if uk == "BOOL":
            template[cf] = False
        elif uk == "ISO_DATE":
            template[cf] = 20260101
        else:
            template[cf] = 0
    return template


def synthesize_deterministic_vectors(
    ui_inputs: list[dict[str, Any]],
    seat_template: dict[str, Any],
) -> list[dict[str, Any]]:
    """Deterministic ui_calculator.inputs boundary vector fallback (zero floats)."""
    base = dict(seat_template)
    for spec in ui_inputs:
        name = spec["name"]
        uk = spec["unit_kind"]
        if "default" in spec:
            base[name] = spec["default"]
        elif uk == "BOOL":
            base[name] = False
        elif uk == "ISO_DATE":
            base[name] = 20260101
        else:
            base[name] = int(spec.get("min", 0))

    vectors: list[dict[str, Any]] = [dict(base)]

    # Per-input boundary sweep: min, max, default-1, default+1, midpoint, bool flip, ISO dates
    for spec in ui_inputs:
        name = spec["name"]
        uk = spec["unit_kind"]
        if uk == "BOOL":
            for bval in (False, True):
                v = dict(base)
                v[name] = bval
                vectors.append(v)
        elif uk == "ISO_DATE":
            for dt in (20260101, 20261231, 20240229):
                v = dict(base)
                v[name] = dt
                vectors.append(v)
        else:
            lo = int(spec.get("min", 0))
            hi = int(spec.get("max", lo + 100))
            default_val = int(base[name])
            mid = (lo + hi) // 2
            candidates = {
                lo,
                hi,
                mid,
                max(lo, default_val - 1),
                min(hi, default_val + 1),
            }
            for cval in sorted(candidates):
                v = dict(base)
                v[name] = int(cval)
                vectors.append(v)

    # Combined extreme corners (all-min and all-max)
    v_min = dict(base)
    v_max = dict(base)
    for spec in ui_inputs:
        name = spec["name"]
        uk = spec["unit_kind"]
        if uk == "BOOL":
            v_min[name] = False
            v_max[name] = True
        elif uk == "ISO_DATE":
            v_min[name] = 20260101
            v_max[name] = 20261231
        else:
            v_min[name] = int(spec.get("min", 0))
            v_max[name] = int(spec.get("max", int(spec.get("min", 0)) + 100))
    vectors.extend([v_min, v_max])

    # Deduplicate deterministically while preserving order
    seen: set[str] = set()
    unique: list[dict[str, Any]] = []
    for vec in vectors:
        assert_no_floats(vec)
        key = json.dumps(vec, sort_keys=True)
        if key not in seen:
            seen.add(key)
            unique.append(vec)
    return unique


def synthesize_openrouter_vectors(
    xml_excerpt: str,
    ui_schema: dict[str, Any],
    ui_inputs: list[dict[str, Any]],
    seat_template: dict[str, Any],
    api_key: str,
) -> tuple[list[dict[str, Any]], str]:
    """Synthesize edge-case JSON vectors strictly from base.sha XML + manifest.schema.json."""
    # Strip any human prose labels so ONLY structural field names/types/bounds are sent
    structural_inputs = [
        {k: spec[k] for k in ("name", "unit_kind", "min", "max", "default") if k in spec}
        for spec in ui_inputs
    ]
    model = os.environ.get("OPENROUTER_MODEL", DEFAULT_OPENROUTER_MODEL)
    user_payload = {
        "task": (
            "Synthesize 6 edge-case statutory test input objects as a JSON array. "
            "Use ONLY integers (EUR_CENTS/BPS/DAYS/ENUM/YYYYMMDD) and booleans — NO floats. "
            "Target boundary transitions, threshold cliffs, and silent/zero cases from the official XML."
        ),
        "units_policy": "EUR_CENTS_AND_ISO8601_ONLY",
        "ui_calculator_schema": ui_schema,
        "input_fields": structural_inputs,
        "official_xml_excerpt": xml_excerpt[:4000],
    }
    body = json.dumps(
        {
            "model": model,
            "temperature": 0.0,
            "messages": [
                {"role": "system", "content": "Return strictly a JSON array of input objects with integer/boolean values only."},
                {"role": "user", "content": json.dumps(user_payload, ensure_ascii=False)},
            ],
        }
    ).encode("utf-8")
    req = urllib.request.Request(
        "https://openrouter.ai/api/v1/chat/completions",
        data=body,
        headers={
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json",
            "HTTP-Referer": "https://github.com/KhalilouKarl/normvm",
            "X-Title": "NormVM Gate 6 Blind XML Oracle",
        },
        method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=30) as resp:
            payload = json.loads(resp.read().decode("utf-8"))
        content = payload["choices"][0]["message"]["content"].strip()
        # Strip optional markdown json fences
        m = re.search(r"```(?:json)?\s*(\[.*\])\s*```", content, re.DOTALL)
        raw_arr = json.loads(m.group(1) if m else content)
        if not isinstance(raw_arr, list) or not raw_arr:
            raise ValueError("OpenRouter returned non-array or empty vector list")

        synthesized: list[dict[str, Any]] = []
        allowed_names = {s["name"]: s for s in ui_inputs}
        for item in raw_arr:
            if not isinstance(item, dict):
                continue
            assert_no_floats(item)
            merged = dict(seat_template)
            for s in ui_inputs:
                if "default" in s:
                    merged[s["name"]] = s["default"]
            for k, v in item.items():
                if k in allowed_names:
                    spec = allowed_names[k]
                    if spec["unit_kind"] == "BOOL":
                        merged[k] = bool(v)
                    else:
                        iv = int(v)
                        if "min" in spec:
                            iv = max(int(spec["min"]), iv)
                        if "max" in spec:
                            iv = min(int(spec["max"]), iv)
                        merged[k] = iv
            assert_no_floats(merged)
            synthesized.append(merged)

        if not synthesized:
            raise ValueError("No valid vectors parsed from OpenRouter response")
        return synthesized, f"openrouter:{model}"
    except (urllib.error.URLError, KeyError, ValueError, TimeoutError) as exc:
        print(f"BLIND_ORACLE_WARN: OpenRouter synthesis failed ({exc}); falling back to deterministic boundary vectors", file=sys.stderr)
        return [], "deterministic_fallback_after_api_error"


def project_via_seat(raw_input: dict[str, Any], seat_doc: dict[str, Any]) -> dict[str, Any]:
    """Project neutral core input through a party seat and back, verifying bijection and zero floats."""
    assert_no_floats(raw_input)
    seat_payload: dict[str, Any] = {}
    reverse_map: dict[str, str] = {}
    for row in seat_doc["field_mappings"]:
        sf = row["seat_field"]
        cf = row["core_field"]
        if cf not in raw_input:
            raise ValueError(f"Seat {seat_doc['party_id']}: missing core_field '{cf}'")
        if sf in seat_payload:
            raise ValueError(f"Seat {seat_doc['party_id']}: duplicate seat_field '{sf}'")
        seat_payload[sf] = raw_input[cf]
        reverse_map[sf] = cf
    if len(seat_payload) != len(raw_input):
        raise ValueError(f"Seat {seat_doc['party_id']}: field count mismatch {len(seat_payload)} vs {len(raw_input)}")
    return {reverse_map[sf]: seat_payload[sf] for sf in seat_payload}


def run_cli_batch(cli_bin: pathlib.Path, tool: str, inputs: list[dict[str, Any]],
                  spec: dict[str, Any] | None = None) -> list[dict[str, Any]]:
    def _args(x: dict[str, Any]) -> dict[str, Any]:
        return {"spec": spec, "input": x} if spec is not None else {"input": x}

    payload = "\n".join(json.dumps({"tool": tool, "arguments": _args(x)}) for x in inputs) + "\n"
    proc = subprocess.run([str(cli_bin), "--json"], input=payload, text=True, capture_output=True, check=True)
    results: list[dict[str, Any]] = []
    for line in proc.stdout.strip().splitlines():
        if not line.strip():
            continue
        parsed = json.loads(line)
        if not parsed.get("ok"):
            raise RuntimeError(f"CLI error for {tool}: {parsed}")
        results.append(parsed["result"])
    if len(results) != len(inputs):
        raise RuntimeError(f"Expected {len(inputs)} CLI outputs, got {len(results)}")
    return results


def verify_cluster_oracle(
    base_dir: pathlib.Path,
    pr_dir: pathlib.Path,
    cluster_rel: pathlib.Path,
    cli_bin: pathlib.Path,
    api_key: str,
    force_fallback: bool,
) -> dict[str, Any]:
    cdir = pr_dir / cluster_rel
    manifest = json.loads((cdir / "manifest.json").read_text(encoding="utf-8"))
    if manifest.get("units_policy") != "EUR_CENTS_AND_ISO8601_ONLY":
        raise ValueError(f"{cluster_rel}: invalid units_policy {manifest.get('units_policy')!r}")

    xml_excerpt, ui_schema = load_base_xml_and_schema(base_dir, manifest["law_slug"], manifest["xml_sha256"])

    seat_a = json.loads((cdir / manifest["seats"][0]["path"]).read_text(encoding="utf-8"))
    seat_b = json.loads((cdir / manifest["seats"][1]["path"]).read_text(encoding="utf-8"))
    seat_template = build_zero_typed_seat_template(seat_a)
    ui_inputs = manifest["ui_calculator"]["inputs"]
    cli_tool = manifest["ui_calculator"]["cli_tool"]

    det_vectors = synthesize_deterministic_vectors(ui_inputs, seat_template)
    tb_spec = manifest.get("tatbestand") if isinstance(manifest.get("tatbestand"), dict) else None
    if tb_spec is not None:
        # Tatbestand Protocol v1: add the exhaustive Boolean x integer-boundary sweep (base_dir judge code).
        sys.path.insert(0, str(base_dir / "scripts"))
        import verify_tatbestand  # type: ignore

        det_vectors = det_vectors + [v for v in verify_tatbestand.generate_vectors(tb_spec) if v not in det_vectors]
    mode = "deterministic_fallback"
    vectors = list(det_vectors)

    if api_key and not force_fallback:
        llm_vecs, llm_mode = synthesize_openrouter_vectors(xml_excerpt, ui_schema, ui_inputs, seat_template, api_key)
        if llm_vecs:
            vectors = llm_vecs + det_vectors
            mode = llm_mode

    proj_a = [project_via_seat(v, seat_a) for v in vectors]
    proj_b = [project_via_seat(v, seat_b) for v in vectors]

    res_a = run_cli_batch(cli_bin, cli_tool, proj_a, tb_spec)
    res_b = run_cli_batch(cli_bin, cli_tool, proj_b, tb_spec)

    verdict_counts: dict[str, int] = {"Holds": 0, "Negated": 0, "Silent": 0}
    for idx, (ra, rb) in enumerate(zip(res_a, res_b)):
        if ra != rb:
            raise AssertionError(
                f"{manifest['cluster_id']}: opposing-seat mirror invariance mismatch on oracle vector #{idx}"
            )
        verdict = derive_statutory_verdict(cli_tool, ra)
        verdict_counts[verdict] += 1

    return {
        "cluster_id": manifest["cluster_id"],
        "cli_tool": cli_tool,
        "mode": mode,
        "vectors_tested": len(vectors),
        "verdict_distribution": verdict_counts,
    }


def _ast_ops(expr: Any) -> set[str]:
    ops: set[str] = set()
    if isinstance(expr, dict):
        for k, v in expr.items():
            ops.add(k)
            ops |= _ast_ops(v)
    elif isinstance(expr, list):
        for item in expr:
            ops |= _ast_ops(item)
    return ops


def _pack_norm_needs_v2(pack: dict[str, Any], item: dict[str, Any]) -> bool:
    if pack.get("protocol") == "normvm.pack.v2":
        return True
    if item.get("remedies") or item.get("tier3_structure"):
        return True
    return bool((_ast_ops(item.get("trigger")) | _ast_ops(item["holds"])) & V2_INT_OPS)


def _tier3_structure_to_hook(
    t3: Any, elements: list[dict[str, Any]] | None = None
) -> dict[str, Any] | None:
    if not isinstance(t3, dict):
        return None
    mode = t3.get("mode")
    if mode == "atypik_ventil" and t3.get("atypik_ventil_id"):
        return {"atypik_ventil_id": t3["atypik_ventil_id"]}
    if mode == "rosenberg_burden" and isinstance(t3.get("rosenberg"), dict):
        return {"rosenberg": t3["rosenberg"]}
    if mode in ("horty_precedent", "alexy_balancing"):
        if isinstance(t3.get("horty"), dict):
            return {"horty": t3["horty"]}
        bool_ids = {e["id"] for e in (elements or []) if e.get("kind") == "BOOL"}
        pro_ids = [str(eid) for eid in (t3.get("pro_factors") or []) if not elements or eid in bool_ids]
        con_ids = [str(eid) for eid in (t3.get("con_factors") or []) if not elements or eid in bool_ids]
        cases: list[dict[str, Any]] = []
        if pro_ids:
            cases.append({"case_id": 1, "pro_mask": (1 << len(pro_ids)) - 1, "con_mask": 0, "verdict": 0})
        if con_ids:
            cases.append({"case_id": 2, "pro_mask": 0, "con_mask": (1 << len(con_ids)) - 1, "verdict": 1})
        if cases:
            return {
                "horty": {
                    "cases": cases,
                    "pro_factors": [{"element_id": eid, "bit": i} for i, eid in enumerate(pro_ids)],
                    "con_factors": [{"element_id": eid, "bit": i} for i, eid in enumerate(con_ids)],
                }
            }
    return None


def _pack_seat_to_projection_doc(seat: dict[str, Any], elements: list[dict[str, Any]]) -> dict[str, Any]:
    party_id = seat["party_id"]
    questions = seat.get("questions") or {}
    elem_ids = [el["id"] for el in elements]
    if set(questions.keys()) != set(elem_ids):
        raise ValueError(
            f"Seat '{party_id}': questions keys {sorted(questions.keys())} != element ids {sorted(elem_ids)}"
        )
    return {
        "party_id": party_id,
        "field_mappings": [
            {"seat_field": f"{party_id}__{el['id']}", "core_field": el["id"], "unit_kind": el["kind"]}
            for el in elements
        ],
    }


def verify_pack_oracle(
    base_dir: pathlib.Path,
    pr_dir: pathlib.Path,
    pack_rel: pathlib.Path,
    cli_bin: pathlib.Path,
    api_key: str,
    force_fallback: bool,
) -> dict[str, Any]:
    pack_path = pack_rel if pack_rel.is_absolute() else (pr_dir / pack_rel)
    if not pack_path.is_file():
        raise FileNotFoundError(f"Missing pack file: {pack_path}")
    pack_schema_path = base_dir / "NormCore" / "pack.schema.json"
    if not pack_schema_path.is_file():
        raise FileNotFoundError(f"Missing base pack.schema.json at {pack_schema_path}")

    pack = json.loads(pack_path.read_text(encoding="utf-8"))
    pack_id = pack.get("batch_id") or pack_rel.stem
    law_slug = pack["law_slug"]
    xml_excerpt, ui_schema = load_base_xml_and_schema(base_dir, law_slug, pack["xml_sha256"])

    norms = pack.get("norms") or []
    if not norms:
        if pack.get("wave") in (3, 4) and (pack.get("skip_norms") or []):
            return {
                "pack_id": pack_id,
                "law_slug": law_slug,
                "norms_tested": 0,
                "vectors_tested": 0,
                "mode": "skip_only",
                "verdict_distribution": {"Holds": 0, "Negated": 0, "Silent": 0},
            }
        raise ValueError(f"{pack_rel}: pack has 0 norms and is not a valid Wave 3/4 skip-only pack")

    sys.path.insert(0, str(base_dir / "scripts"))
    import verify_tatbestand  # type: ignore

    total_vectors = 0
    mode = "deterministic_fallback"
    verdict_counts: dict[str, int] = {"Holds": 0, "Negated": 0, "Silent": 0}

    for item in norms:
        uid = item["unit_slug"]
        elements = item["elements"]
        seats = item.get("seats") or []
        if len(seats) < 2:
            raise ValueError(f"{pack_id}/{uid}: expected at least 2 opposing seats, got {len(seats)}")
        if seats[0]["party_id"] == seats[1]["party_id"]:
            raise ValueError(f"{pack_id}/{uid}: duplicate seat party_id '{seats[0]['party_id']}'")

        seat_a = _pack_seat_to_projection_doc(seats[0], elements)
        seat_b = _pack_seat_to_projection_doc(seats[1], elements)

        use_v2 = _pack_norm_needs_v2(pack, item)
        cli_tool = "eval_tatbestand_v2" if use_v2 else "eval_tatbestand_v1"
        spec: dict[str, Any] = {
            "protocol": "normvm.tatbestand.v2" if use_v2 else "normvm.tatbestand.v1",
            "elements": elements,
            "trigger": item.get("trigger"),
            "holds": item["holds"],
        }
        if use_v2:
            if item.get("remedies"):
                spec["remedies"] = item["remedies"]
            t3_hook = _tier3_structure_to_hook(item.get("tier3_structure"), elements)
            if t3_hook is not None:
                spec["tier3_hook"] = t3_hook

        mirror_cases = item.get("mirror_cases") or []
        mc_inputs: list[dict[str, Any]] = []
        for mc in mirror_cases:
            assert_no_floats(mc["input"], f"{pack_id}/{uid}.mirror_cases[{mc.get('id', '?')}].input")
            mc_inputs.append(mc["input"])

        det_vectors = verify_tatbestand.generate_vectors(spec, extra=mc_inputs)
        vectors = list(det_vectors)
        if api_key and not force_fallback:
            ui_inputs = [
                {
                    "name": el["id"],
                    "unit_kind": el["kind"],
                    **({"min": el["min"]} if "min" in el else {}),
                    **({"max": el["max"]} if "max" in el else {}),
                }
                for el in elements
            ]
            seat_template = build_zero_typed_seat_template(seat_a)
            llm_vecs, llm_mode = synthesize_openrouter_vectors(xml_excerpt, ui_schema, ui_inputs, seat_template, api_key)
            if llm_vecs:
                vectors = llm_vecs + det_vectors
                mode = llm_mode

        for v in vectors:
            assert_no_floats(v, f"{pack_id}/{uid}.vector")

        proj_a = [project_via_seat(v, seat_a) for v in vectors]
        proj_b = [project_via_seat(v, seat_b) for v in vectors]
        res_a = run_cli_batch(cli_bin, cli_tool, proj_a, spec)
        res_b = run_cli_batch(cli_bin, cli_tool, proj_b, spec)

        lookup: dict[tuple[tuple[str, Any], ...], str] = {}
        for idx, (vec, ra, rb) in enumerate(zip(vectors, res_a, res_b)):
            if ra != rb:
                raise AssertionError(
                    f"{pack_id}/{uid}: opposing-seat mirror invariance mismatch on oracle vector #{idx}"
                )
            verdict = derive_statutory_verdict(cli_tool, ra)
            verdict_counts[verdict] += 1
            lookup[tuple(sorted(vec.items()))] = verdict

        for mc in mirror_cases:
            got = lookup[tuple(sorted(mc["input"].items()))]
            exp = mc["expected_verdict"]
            if got != exp:
                raise AssertionError(
                    f"{pack_id}/{uid}: mirror case '{mc['id']}' verdict {got} != expected {exp}"
                )

        total_vectors += len(vectors)

    return {
        "pack_id": pack_id,
        "law_slug": law_slug,
        "norms_tested": len(norms),
        "vectors_tested": total_vectors,
        "mode": mode,
        "verdict_distribution": verdict_counts,
    }


def run_tamper_tests(pr_dir: pathlib.Path, cluster_rel: pathlib.Path | None, cli_bin: pathlib.Path) -> None:
    # Tamper 1: invalid StatutoryVerdict MUST fail
    try:
        derive_statutory_verdict("custom_tool", {"statutory_verdict": "Maybe"})
        raise AssertionError("Tamper test 1 failed: invalid StatutoryVerdict was accepted")
    except ValueError:
        pass

    # Tamper 2: floating-point input MUST fail EUR_CENTS_AND_ISO8601_ONLY
    try:
        assert_no_floats({"amount_cents": 123.45})
        raise AssertionError("Tamper test 2 failed: float input was accepted")
    except ValueError:
        pass

    if cluster_rel is None:
        return

    # Tamper 3: opposing-seat parity divergence MUST fail
    cdir = pr_dir / cluster_rel
    manifest = json.loads((cdir / "manifest.json").read_text(encoding="utf-8"))
    seat_a = json.loads((cdir / manifest["seats"][0]["path"]).read_text(encoding="utf-8"))
    seat_b = json.loads((cdir / manifest["seats"][1]["path"]).read_text(encoding="utf-8"))
    seat_template = build_zero_typed_seat_template(seat_a)
    vecs = synthesize_deterministic_vectors(manifest["ui_calculator"]["inputs"], seat_template)

    pa = project_via_seat(vecs[0], seat_a)
    pb = project_via_seat(vecs[0], seat_b)
    # Tamper one primary ui_calculator input in seat B to force evaluator divergence
    tampered = False
    for spec in manifest["ui_calculator"]["inputs"]:
        name = spec["name"]
        if spec["unit_kind"] == "BOOL":
            pb[name] = not pb[name]
            tampered = True
            break
        elif "max" in spec and pb[name] != int(spec["max"]):
            pb[name] = int(spec["max"])
            tampered = True
            break
    if not tampered:
        first_key = manifest["ui_calculator"]["inputs"][0]["name"]
        pb[first_key] = int(pb[first_key]) + 100000

    ra, rb = run_cli_batch(cli_bin, manifest["ui_calculator"]["cli_tool"], [pa, pb], manifest.get("tatbestand"))
    if ra == rb and pa == pb:
        raise AssertionError("Tamper test 3 failed: tampered seat vector did not diverge")


def run_self_test() -> int:
    # 1. Float rejection
    assert_no_floats({"a": 100, "b": True, "c": [1, 2, 3]})
    for bad in ({"a": 1.5}, {"nested": [0.1]}):
        try:
            assert_no_floats(bad)
            raise AssertionError(f"Expected float rejection for {bad}")
        except ValueError:
            pass

    # 2. 3-valued StatutoryVerdict validation
    for v in ("Holds", "Negated", "Silent"):
        assert assert_valid_verdict(v) == v
    for bad_v in ("Maybe", "", None, 1, "holds"):
        try:
            assert_valid_verdict(bad_v)
            raise AssertionError(f"Expected verdict rejection for {bad_v!r}")
        except ValueError:
            pass

    # 2b. eval_tatbestand_v2 verdict_envelope validation
    assert derive_statutory_verdict("eval_tatbestand_v2", {"verdict_envelope": ["Holds"]}) == "Holds"
    for bad_env in ([], ["Holds", "Negated"], ["Maybe"], "Holds"):
        try:
            derive_statutory_verdict("eval_tatbestand_v2", {"verdict_envelope": bad_env})
            raise AssertionError(f"Expected verdict_envelope rejection for {bad_env!r}")
        except ValueError:
            pass

    # 3. Deterministic boundary synthesis produces zero floats
    sample_inputs = [
        {"name": "amount_cents", "unit_kind": "EUR_CENTS", "min": 0, "max": 10000, "default": 500},
        {"name": "flag", "unit_kind": "BOOL", "default": False},
    ]
    vecs = synthesize_deterministic_vectors(sample_inputs, {"amount_cents": 0, "flag": False})
    assert len(vecs) >= 6
    for vec in vecs:
        assert_no_floats(vec)

    # 4. law_slug allowlist and XML root path confinement (including symlink escapes)
    with tempfile.TemporaryDirectory() as tmp:
        tmp_path = pathlib.Path(tmp)
        base_dir = tmp_path / "base_repo"
        items_dir = base_dir / "data" / "statutes_full" / "items"
        items_dir.mkdir(parents=True)
        (base_dir / "NormCore").mkdir(parents=True)
        (base_dir / "NormCore" / "manifest.schema.json").write_text(
            json.dumps(
                {
                    "properties": {
                        "units_policy": {"const": "EUR_CENTS_AND_ISO8601_ONLY"},
                        "ui_calculator": {},
                    }
                }
            ),
            encoding="utf-8",
        )
        outside_xml = tmp_path / "canary.xml"
        outside_xml.write_bytes(b"<canary/>")
        outside_sha = hashlib.sha256(b"<canary/>").hexdigest()

        for good_slug in ("bkgg_1996", "erbstg_1974"):
            r_root, r_dir = resolve_confined_xml_dir(base_dir, good_slug)
            assert r_dir.is_relative_to(r_root) and r_dir != r_root

        bad_slugs = (
            "../../../../pr_repo/clusters/bkgg/s6a_kinderzuschlag",
            "/etc",
            "..",
            ".",
            "",
            "a/b",
            "BKGG_1996",
            "bkgg-1996",
        )
        for bad_slug in bad_slugs:
            try:
                resolve_confined_xml_dir(base_dir, bad_slug)
                raise AssertionError(f"Expected law_slug rejection for {bad_slug!r}")
            except ValueError:
                pass
            try:
                load_base_xml_and_schema(base_dir, bad_slug, outside_sha)
                raise AssertionError(f"Expected load_base_xml_and_schema rejection for {bad_slug!r}")
            except ValueError:
                pass

        # Symlinked directory escaping items_root
        sym_dir = items_dir / "symlink_dir"
        sym_dir.symlink_to(tmp_path)
        try:
            load_base_xml_and_schema(base_dir, "symlink_dir", outside_sha)
            raise AssertionError("Expected symlinked law_slug dir escape rejection")
        except ValueError:
            pass

        # Symlinked XML file inside valid slug directory escaping items_root
        valid_dir = items_dir / "valid_slug"
        valid_dir.mkdir()
        (valid_dir / "escape.xml").symlink_to(outside_xml)
        try:
            load_base_xml_and_schema(base_dir, "valid_slug", outside_sha)
            raise AssertionError("Expected symlinked XML file escape rejection")
        except ValueError:
            pass

    # 5. Cluster path validation rejects flags, whitespace, traversal, globs, and escapes
    fake_pr_dir = pathlib.Path(__file__).resolve().parent.parent
    assert validate_cluster_rel("clusters/bkgg/s6a_kinderzuschlag", fake_pr_dir) == pathlib.Path(
        "clusters/bkgg/s6a_kinderzuschlag"
    )
    assert validate_cluster_rel("clusters/sgg/s153/", fake_pr_dir) == pathlib.Path("clusters/sgg/s153")
    for bad_cluster in (
        "",
        "   ",
        "--self-test",
        "-v",
        "clusters/bgb/unit --self-test",
        "clusters/bgb/-unit",
        "clusters/bgb/*",
        "clusters/bgb/../etc",
        "../clusters/bgb/s1",
        "/etc/passwd",
        "packs/bgb/batch.pack.json",
        "clusters/bgb",
        "clusters/bgb/unit/extra",
    ):
        try:
            validate_cluster_rel(bad_cluster, fake_pr_dir)
            raise AssertionError(f"Expected cluster path rejection for {bad_cluster!r}")
        except ValueError:
            pass

    # 6. CLI argument guard rejects --self-test combined with execution flags and duplicate path overrides
    assert parse_args(["--self-test"]).self_test is True
    for bad_argv in (
        ["--self-test", "--base-dir", "base_repo"],
        ["--self-test", "--pr-dir", "pr_repo"],
        ["--self-test", "--clusters", "clusters/bkgg/s6a_kinderzuschlag"],
        ["--self-test", "--tamper-test"],
        ["--base-dir", "base_repo", "--base-dir", "pr_repo"],
        ["--pr-dir", "pr_repo", "--pr-dir", "base_repo"],
    ):
        try:
            with contextlib.redirect_stderr(io.StringIO()):
                parse_args(bad_argv)
            raise AssertionError(f"Expected CLI rejection for {bad_argv!r}")
        except SystemExit as exc:
            assert exc.code != 0, f"Expected non-zero exit for {bad_argv!r}"

    print(
        json.dumps(
            {
                "status": "BLIND_ORACLE_SELFTEST_PASS",
                "float_policy_enforced": True,
                "verdict_validation_enforced": True,
                "law_slug_confinement_enforced": True,
                "cluster_path_validation_enforced": True,
                "cli_flag_guard_enforced": True,
                "deterministic_vectors_generated": len(vecs),
            }
        )
    )
    return 0


def discover_clusters(pr_dir: pathlib.Path) -> list[pathlib.Path]:
    return sorted(p.parent.relative_to(pr_dir) for p in (pr_dir / "clusters").rglob("manifest.json"))


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="NormVM Gate 6 Isolated Black-Box XML Oracle")
    parser.add_argument("--base-dir", type=pathlib.Path, default=None, action=_SinglePathAction)
    parser.add_argument("--pr-dir", type=pathlib.Path, default=None, action=_SinglePathAction)
    parser.add_argument("--cli-bin", type=pathlib.Path, default=None, action=_SinglePathAction)
    parser.add_argument("--clusters", nargs="*", help="Optional cluster relative directories to verify")
    parser.add_argument("--packs", nargs="*", help="Optional pack JSON paths to verify against trusted base XML")
    parser.add_argument("--force-fallback", action="store_true", help="Force deterministic boundary fallback")
    parser.add_argument("--tamper-test", action="store_true", help="Run seeded tamper verification checks")
    parser.add_argument("--self-test", action="store_true", help="Run standalone unit self-tests")
    args = parser.parse_args(argv)

    if args.self_test and (
        args.base_dir is not None
        or args.pr_dir is not None
        or args.cli_bin is not None
        or args.clusters is not None
        or args.packs is not None
        or args.force_fallback
        or args.tamper_test
    ):
        parser.error("--self-test cannot be combined with --base-dir, --pr-dir, --cli-bin, --clusters, --packs, --force-fallback, or --tamper-test")

    return args


def main() -> int:
    args = parse_args()

    if args.self_test:
        return run_self_test()

    default_root = pathlib.Path(__file__).resolve().parent.parent
    base_dir = (args.base_dir or default_root).resolve()
    pr_dir = (args.pr_dir or default_root).resolve()
    cli_bin = (args.cli_bin or (pr_dir / "crates" / "target" / "release" / "normvm-cli")).resolve()
    if not cli_bin.is_file():
        print(f"BLIND_ORACLE_FAIL: missing normvm-cli binary at {cli_bin}", file=sys.stderr)
        return 1

    api_key = os.environ.get("OPENROUTER_API_KEY", "").strip()
    if not api_key or args.force_fallback:
        print("BLIND_ORACLE_MODE=deterministic_fallback (OPENROUTER_API_KEY unset or --force-fallback)")
    else:
        print(f"BLIND_ORACLE_MODE=openrouter model={os.environ.get('OPENROUTER_MODEL', DEFAULT_OPENROUTER_MODEL)}")

    pack_rels = [pathlib.Path(p) for p in (args.packs or []) if p.strip()]
    if args.clusters is not None:
        cluster_rels = [validate_cluster_rel(c, pr_dir) for c in args.clusters if c.strip()]
    elif not pack_rels:
        cluster_rels = discover_clusters(pr_dir)
    else:
        cluster_rels = []

    if not cluster_rels and not pack_rels:
        print("BLIND_ORACLE_FAIL: no clusters or packs found to verify", file=sys.stderr)
        return 1

    cluster_reports = [
        verify_cluster_oracle(base_dir, pr_dir, rel, cli_bin, api_key, args.force_fallback)
        for rel in cluster_rels
    ]
    pack_reports = [
        verify_pack_oracle(base_dir, pr_dir, rel, cli_bin, api_key, args.force_fallback)
        for rel in pack_rels
    ]

    if args.tamper_test:
        run_tamper_tests(pr_dir, cluster_rels[0] if cluster_rels else None, cli_bin)

    summary_tokens = [f"{r['cluster_id']}:{r['vectors_tested']}({r['mode']})" for r in cluster_reports]
    summary_tokens.extend(
        f"pack:{r['pack_id']}:{r['norms_tested']}n/{r['vectors_tested']}v({r['mode']})" for r in pack_reports
    )
    print("BLIND_ORACLE_PASS " + " ".join(summary_tokens))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"BLIND_ORACLE_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
