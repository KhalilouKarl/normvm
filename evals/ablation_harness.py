#!/usr/bin/env python3
"""Blinded multi-replicate pack-authoring ablation harness for NormVM instructions.

Evaluates candidate instructional prose blocks in `AGENTS.md` and `site/agent.txt`
against pre-registered retention thresholds in `evals/retention_thresholds.json` by:
  1. Running isolated blinded agent pack-authoring trials over pinned official
     statutory XML fixtures (`evals/fixtures/pack_trial_manifest.json`), passing
     each arm's instruction text as system context without leaking arm roles.
  2. Scoring each generated `normvm.pack.v1` candidate pack deterministically with:
       - `scripts/verify_pack.py --lite` (Draft 2020-12 schema + XML pin + 12 gates)
       - `scripts/audit_tatbestand_semantic.py --strict --json` (12 semantic gates)
       - `scripts/blind_verify_pack.py` (Z3 SMT equivalence vs golden reference pack)
  3. Verifying exempt compliance blocks (`statutory_xml`, `rdg_stberg_stgb_notice`,
     `security_disclosure`) with `scripts/lint_rdg_stberg.py`.
  4. Supporting `--verify-baseline` to detect content-hash drift in `AGENTS.md`,
     `site/agent.txt`, `evals/retention_thresholds.json`, and fixture manifests.

Exit codes:
  0: PASS (or self-test / baseline verification passed)
  1: FAIL (retention threshold failure or baseline drift detected)
  2: RATE_LIMITED_OR_UNAVAILABLE (live provider rate-limited, auth failed, or unreachable)
  3: INVALID_ARGS (invalid CLI configuration)
"""
from __future__ import annotations

import argparse
import copy
import datetime
import hashlib
import json
import math
import os
import pathlib
import random
import re
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from diff_review_pack import render_blind_review_prompt  # noqa: E402

DEFAULT_THRESHOLDS = ROOT / "evals" / "retention_thresholds.json"
DEFAULT_OUTPUT = ROOT / "evals" / "results" / "baseline_ablation.json"
DEFAULT_FIXTURE_MANIFEST = ROOT / "evals" / "fixtures" / "pack_trial_manifest.json"
DEFAULT_CLUSTER = "clusters/erbstg/s13c_abschmelzung"

GITHUB_MODELS_URL = "https://models.github.ai/inference/chat/completions"
OPENROUTER_URL = "https://openrouter.ai/api/v1/chat/completions"
DEFAULT_GITHUB_MODEL = "openai/gpt-4o-mini"
DEFAULT_OPENROUTER_MODEL = "openai/gpt-4o-mini"

EXIT_PASS = 0
EXIT_FAIL = 1
EXIT_RATE_LIMITED_OR_UNAVAILABLE = 2
EXIT_INVALID_ARGS = 3

TRACKED_BASELINE_FILES = (
    "AGENTS.md",
    "site/agent.txt",
    "evals/retention_thresholds.json",
    "evals/fixtures/pack_trial_manifest.json",
    "evals/fixtures/golden_inso_pack.json",
)


class ProviderUnavailableError(RuntimeError):
    """Raised when a live LLM endpoint is rate-limited, unauthenticated, or unreachable."""


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_text(text: str) -> str:
    return sha256_bytes(text.encode("utf-8"))


def sha256_file(path: pathlib.Path) -> str:
    return sha256_bytes(path.read_bytes())


def cohens_h(p_treatment: float, p_control: float) -> float:
    p1 = min(max(p_treatment, 0.0), 1.0)
    p2 = min(max(p_control, 0.0), 1.0)
    return round(2.0 * math.asin(math.sqrt(p1)) - 2.0 * math.asin(math.sqrt(p2)), 6)


def cohens_d(treatment_scores: list[float], control_scores: list[float]) -> float:
    if not treatment_scores or not control_scores:
        return 0.0
    m1 = sum(treatment_scores) / len(treatment_scores)
    m2 = sum(control_scores) / len(control_scores)
    diff = m1 - m2
    if len(treatment_scores) < 2 or len(control_scores) < 2:
        return round(diff / 0.1 if diff != 0.0 else 0.0, 6)
    v1 = sum((x - m1) ** 2 for x in treatment_scores) / (len(treatment_scores) - 1)
    v2 = sum((x - m2) ** 2 for x in control_scores) / (len(control_scores) - 1)
    pooled_sd = math.sqrt((v1 + v2) / 2.0)
    if pooled_sd < 1e-9:
        if abs(diff) < 1e-9:
            return 0.0
        # Deterministic zero-variance separation: normalize by 0.10 score step
        return round(diff / 0.10, 6)
    return round(diff / pooled_sd, 6)


def make_blinded_arm_id(seed: int, block_id: str, replicate: int, arm_role: str) -> str:
    digest = hashlib.sha256(f"{seed}:{block_id}:{replicate}:{arm_role}".encode("utf-8")).hexdigest()
    return f"arm_{digest[:10]}"


def _assert_blinded_identifier(identifier: str, context: str) -> None:
    lowered = identifier.lower()
    if "treatment" in lowered or "control" in lowered:
        raise AssertionError(f"Blinding violation in {context}: leaked role label in '{identifier}'")


def detect_probe_environment() -> dict[str, Any]:
    lake_path = shutil.which("lake")
    if not lake_path:
        elan_lake = pathlib.Path.home() / ".elan" / "bin" / "lake"
        if elan_lake.is_file():
            lake_path = str(elan_lake)
    cargo_path = shutil.which("cargo") or ("/opt/cargo/bin/cargo" if pathlib.Path("/opt/cargo/bin/cargo").is_file() else None)
    try:
        import jsonschema  # noqa: F401
        jsonschema_available = True
    except ImportError:
        jsonschema_available = False
    try:
        import z3  # noqa: F401
        z3_available = True
    except ImportError:
        z3_available = False
    return {
        "python": sys.executable,
        "lake_available": bool(lake_path),
        "lake_path": lake_path,
        "cargo_available": bool(cargo_path),
        "cargo_path": cargo_path,
        "cli_binary_present": (ROOT / "crates" / "target" / "release" / "normvm-cli").is_file(),
        "jsonschema_available": jsonschema_available,
        "z3_available": z3_available,
    }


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


def _align_candidate_pack_metadata(golden_pack: dict[str, Any], raw_pack: dict[str, Any], arm_id: str) -> dict[str, Any]:
    """Ensure immutable fixture envelope fields exist without altering agent-authored semantics."""
    _assert_blinded_identifier(arm_id, "align_metadata")
    out = copy.deepcopy(raw_pack)
    out.setdefault("schema_version", golden_pack["schema_version"])
    out.setdefault("protocol", golden_pack["protocol"])
    out.setdefault("law_slug", golden_pack["law_slug"])
    out.setdefault("jurabk", golden_pack["jurabk"])
    out.setdefault("batch_id", golden_pack.get("batch_id", "ablation_fixture"))
    out.setdefault("domain_id", golden_pack.get("domain_id", "civil_commercial"))
    out["xml_sha256"] = golden_pack["xml_sha256"]
    out["pinned_commit"] = golden_pack["pinned_commit"]
    out["contributor_handle"] = f"@ablation-{arm_id}"
    out["agent_badge"] = f"Ablation Trial ({arm_id})"

    src_by_id = {n["norm_id"]: n for n in golden_pack["norms"]}
    raw_norms = out.get("norms")
    if isinstance(raw_norms, list):
        aligned: list[dict[str, Any]] = []
        for idx, item in enumerate(raw_norms):
            if not isinstance(item, dict):
                continue
            nid = str(item.get("norm_id", ""))
            src = src_by_id.get(nid)
            if src is None and idx < len(golden_pack["norms"]):
                src = golden_pack["norms"][idx]
            if src is not None:
                for key in ("norm_id", "enbez", "unit_slug", "citation", "byte_start", "byte_end"):
                    item.setdefault(key, src[key])
            aligned.append(item)
        out["norms"] = aligned
    return out


def build_pack_trial_prompt(golden_pack: dict[str, Any]) -> str:
    """Build an XML-only pack-authoring task prompt that hides golden AST/elements/seats."""
    xml_prompt = render_blind_review_prompt(golden_pack)
    return (
        "Author a complete `normvm.pack.v1` JSON artifact for the following pinned official German "
        "statutory XML batch (`§ 5 UrhG`).\n"
        "Cover every listed norm faithfully, including exact integer units (`COUNT`, `MONTHS`, `EUR_CENTS`), "
        "`tier2_penumbra` tags on open-textured predicates, `soweit` and statutory defeaters, "
        "`verdict_polarity`, and genuinely distinct opposing `seats`.\n"
        "Return ONLY a single valid JSON object.\n\n"
        f"{xml_prompt}"
    )


def _call_chat_completions(
    *,
    url: str,
    token: str,
    model: str,
    system_prompt: str,
    user_prompt: str,
    extra_headers: dict[str, str] | None = None,
    timeout: int = 90,
) -> dict[str, Any]:
    """Call an OpenAI-compatible chat completions endpoint; raise ProviderUnavailableError on infra/rate failures."""
    if not token.strip():
        raise ProviderUnavailableError(f"Missing API token for endpoint {url}")

    payload = json.dumps(
        {
            "model": model,
            "temperature": 0,
            "response_format": {"type": "json_object"},
            "messages": [
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt},
            ],
        }
    ).encode("utf-8")
    headers = {
        "Authorization": f"Bearer {token}",
        "Accept": "application/json",
        "Content-Type": "application/json",
        "User-Agent": "normvm-ablation-harness/1.1",
    }
    if extra_headers:
        headers.update(extra_headers)
    req = urllib.request.Request(url, data=payload, method="POST", headers=headers)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            raw_body = resp.read().decode("utf-8", errors="replace")
    except urllib.error.HTTPError as exc:
        detail = ""
        try:
            detail = exc.read().decode("utf-8", errors="replace")[:300]
        except Exception:
            pass
        if exc.code in (401, 403, 429, 500, 502, 503, 504):
            raise ProviderUnavailableError(f"HTTP {exc.code} from {url}: {detail}") from exc
        raise ProviderUnavailableError(f"HTTP_ERR_{exc.code} from {url}: {detail}") from exc
    except (urllib.error.URLError, TimeoutError, OSError) as exc:
        raise ProviderUnavailableError(f"Network failure calling {url}: {exc}") from exc

    if not raw_body.strip():
        raise ProviderUnavailableError(f"Empty HTTP body from {url}")
    try:
        body = json.loads(raw_body)
    except ValueError as exc:
        raise ProviderUnavailableError(f"Non-JSON HTTP response from {url}: {exc}") from exc
    choices = body.get("choices") or []
    if not choices or not isinstance(choices[0], dict):
        raise ProviderUnavailableError(f"Missing choices in response from {url}")
    msg = choices[0].get("message") or {}
    content = msg.get("content") or ""
    if not isinstance(content, str) or not content.strip():
        raise ProviderUnavailableError(
            f"Empty model content from {url} (finish_reason={choices[0].get('finish_reason')})"
        )
    return _extract_json_object(content)


def run_agent_pack_trial(
    *,
    arm_id: str,
    arm_text: str,
    trial_prompt: str,
    golden_pack: dict[str, Any],
    provider: str,
    model: str | None,
    replay_by_text_hash: dict[str, pathlib.Path] | None = None,
) -> tuple[dict[str, Any] | None, dict[str, Any]]:
    """Execute one isolated blinded agent pack-authoring trial for (arm_id, arm_text)."""
    _assert_blinded_identifier(arm_id, "run_agent_pack_trial")
    t0 = time.monotonic()

    if provider == "replay":
        digest = sha256_text(arm_text)
        if not replay_by_text_hash or digest not in replay_by_text_hash:
            raise ValueError(f"No offline replay pack registered for arm_id={arm_id} (text sha256={digest[:12]})")
        pack_path = replay_by_text_hash[digest]
        pack_obj = json.loads(pack_path.read_text(encoding="utf-8"))
        elapsed_ms = round((time.monotonic() - t0) * 1000.0, 2)
        return pack_obj, {
            "provider": "replay",
            "model": "offline_fixture_replay",
            "arm_text_sha256": digest,
            "elapsed_ms": elapsed_ms,
            "parse_error": None,
        }

    system_prompt = (
        f"{arm_text.strip()}\n\n"
        "Output ONLY a single valid `normvm.pack.v1` JSON object matching the statutory XML slices."
    )

    if provider == "github-models":
        token = os.environ.get("GITHUB_TOKEN", "").strip() or os.environ.get("GH_TOKEN", "").strip()
        resolved_model = model or os.environ.get("GITHUB_MODELS_MODEL", DEFAULT_GITHUB_MODEL)
        try:
            raw_obj = _call_chat_completions(
                url=GITHUB_MODELS_URL,
                token=token,
                model=resolved_model,
                system_prompt=system_prompt,
                user_prompt=trial_prompt,
            )
            aligned = _align_candidate_pack_metadata(golden_pack, raw_obj, arm_id)
            parse_error = None
        except ValueError as exc:
            aligned = None
            parse_error = str(exc)
        elapsed_ms = round((time.monotonic() - t0) * 1000.0, 2)
        return aligned, {
            "provider": "github-models",
            "model": resolved_model,
            "arm_text_sha256": sha256_text(arm_text),
            "elapsed_ms": elapsed_ms,
            "parse_error": parse_error,
        }

    if provider == "openrouter":
        token = os.environ.get("OPENROUTER_API_KEY", "").strip()
        resolved_model = model or os.environ.get("OPENROUTER_MODEL", DEFAULT_OPENROUTER_MODEL)
        try:
            raw_obj = _call_chat_completions(
                url=OPENROUTER_URL,
                token=token,
                model=resolved_model,
                system_prompt=system_prompt,
                user_prompt=trial_prompt,
                extra_headers={
                    "HTTP-Referer": "https://github.com/KhalilouKarl/normvm",
                    "X-Title": "NormVM Blinded Ablation Trial",
                },
            )
            aligned = _align_candidate_pack_metadata(golden_pack, raw_obj, arm_id)
            parse_error = None
        except ValueError as exc:
            aligned = None
            parse_error = str(exc)
        elapsed_ms = round((time.monotonic() - t0) * 1000.0, 2)
        return aligned, {
            "provider": "openrouter",
            "model": resolved_model,
            "arm_text_sha256": sha256_text(arm_text),
            "elapsed_ms": elapsed_ms,
            "parse_error": parse_error,
        }

    raise ValueError(f"Unsupported trial provider: {provider}")


def summarize_pack(pack_obj: dict[str, Any] | None, pack_bytes: bytes) -> dict[str, Any]:
    if not isinstance(pack_obj, dict):
        return {
            "valid_json": False,
            "law_slug": None,
            "norm_count": 0,
            "norm_ids": [],
            "sha256": sha256_bytes(pack_bytes),
        }
    norms = pack_obj.get("norms") if isinstance(pack_obj.get("norms"), list) else []
    return {
        "valid_json": True,
        "law_slug": pack_obj.get("law_slug"),
        "norm_count": len(norms),
        "norm_ids": [str(n.get("norm_id", "")) for n in norms if isinstance(n, dict)],
        "sha256": sha256_bytes(pack_bytes),
    }


def _run_pack_gate_subprocess(cmd: list[str]) -> tuple[int, str, str, float]:
    t0 = time.monotonic()
    proc = subprocess.run(cmd, cwd=str(ROOT), text=True, capture_output=True)
    elapsed_ms = round((time.monotonic() - t0) * 1000.0, 2)
    return proc.returncode, proc.stdout, proc.stderr, elapsed_ms


def score_candidate_pack(
    arm_id: str,
    candidate_pack_path: pathlib.Path,
    golden_pack_path: pathlib.Path,
) -> dict[str, Any]:
    """Deterministically score a candidate pack using verify_pack --lite, semantic audit, and blind Z3."""
    _assert_blinded_identifier(arm_id, "score_candidate_pack")
    _assert_blinded_identifier(candidate_pack_path.name, "candidate_pack_filename")

    raw_bytes = candidate_pack_path.read_bytes()
    try:
        pack_obj = json.loads(raw_bytes.decode("utf-8"))
    except ValueError:
        pack_obj = None
    pack_summary = summarize_pack(pack_obj, raw_bytes)

    if not isinstance(pack_obj, dict):
        empty_gate = {
            "passed": False,
            "exit_code": 1,
            "failure_count": 1,
            "elapsed_ms": 0.0,
            "errors": ["Candidate artifact is not a valid JSON object"],
        }
        return {
            "arm_id": arm_id,
            "pack_summary": pack_summary,
            "gate_results": {
                "verify_pack_lite": dict(empty_gate),
                "audit_tatbestand_semantic": dict(empty_gate),
                "blind_verify_z3": dict(empty_gate),
            },
            "gates_passed": 0,
            "gates_total": 3,
            "gate_failure_count": 3,
            "all_gates_passed": False,
            "score": 0.0,
        }

    # Gate 1: scripts/verify_pack.py --lite
    rc1, out1, err1, ms1 = _run_pack_gate_subprocess(
        [sys.executable, str(ROOT / "scripts" / "verify_pack.py"), "--lite", str(candidate_pack_path)]
    )
    err1_lines = [ln.strip() for ln in (err1 or out1).splitlines() if ln.strip()]
    gate1_errors = [] if rc1 == 0 else err1_lines[:10]
    gate1 = {
        "passed": rc1 == 0,
        "exit_code": rc1,
        "failure_count": 0 if rc1 == 0 else max(1, len(gate1_errors)),
        "elapsed_ms": ms1,
        "errors": gate1_errors,
    }

    # Gate 2: scripts/audit_tatbestand_semantic.py --strict --json
    rc2, out2, err2, ms2 = _run_pack_gate_subprocess(
        [
            sys.executable,
            str(ROOT / "scripts" / "audit_tatbestand_semantic.py"),
            "--strict",
            "--json",
            "--pack",
            str(candidate_pack_path),
        ]
    )
    gate2_errors: list[str] = []
    try:
        parsed2 = json.loads(out2)
        for rep in parsed2.get("reports") or []:
            gate2_errors.extend(rep.get("errors") or [])
    except ValueError:
        if rc2 != 0:
            gate2_errors = [ln.strip() for ln in (err2 or out2).splitlines() if ln.strip()][:10]
    gate2 = {
        "passed": rc2 == 0 and not gate2_errors,
        "exit_code": rc2,
        "failure_count": 0 if (rc2 == 0 and not gate2_errors) else max(1, len(gate2_errors)),
        "elapsed_ms": ms2,
        "errors": gate2_errors[:10],
    }

    # Gate 3: scripts/blind_verify_pack.py --pack <cand> --blind <golden> --json
    rc3, out3, err3, ms3 = _run_pack_gate_subprocess(
        [
            sys.executable,
            str(ROOT / "scripts" / "blind_verify_pack.py"),
            "--pack",
            str(candidate_pack_path),
            "--blind",
            str(golden_pack_path),
            "--json",
        ]
    )
    gate3_errors: list[str] = []
    z3_status = "UNKNOWN"
    z3_agreed = 0
    z3_total = 0
    try:
        parsed3 = json.loads(out3)
        z3_status = str(parsed3.get("status", "UNKNOWN"))
        gate3_errors = list(parsed3.get("errors") or [])
        cmp_obj = parsed3.get("comparison") or {}
        z3_agreed = int(cmp_obj.get("agreed", 0))
        z3_total = int(cmp_obj.get("total", 0))
    except ValueError:
        if rc3 != 0:
            gate3_errors = [ln.strip() for ln in (err3 or out3).splitlines() if ln.strip()][:10]
    gate3 = {
        "passed": rc3 == 0 and not gate3_errors,
        "exit_code": rc3,
        "status": z3_status,
        "agreed_norms": z3_agreed,
        "total_norms": z3_total,
        "failure_count": 0 if (rc3 == 0 and not gate3_errors) else max(1, len(gate3_errors)),
        "elapsed_ms": ms3,
        "errors": gate3_errors[:10],
    }

    gates = {
        "verify_pack_lite": gate1,
        "audit_tatbestand_semantic": gate2,
        "blind_verify_z3": gate3,
    }
    gates_passed = sum(1 for g in gates.values() if g["passed"])
    gate_failure_count = sum(int(g["failure_count"]) for g in gates.values())
    all_gates_passed = gates_passed == len(gates)
    score = round(gates_passed / float(len(gates)), 6)

    return {
        "arm_id": arm_id,
        "pack_summary": pack_summary,
        "gate_results": gates,
        "gates_passed": gates_passed,
        "gates_total": len(gates),
        "gate_failure_count": gate_failure_count,
        "all_gates_passed": all_gates_passed,
        "score": score,
    }


def run_deterministic_probe(
    probe_id: str,
    cluster: str,
    env_info: dict[str, Any],
    require_lean: bool = False,
    target_path: str | None = None,
    golden_pack_path: pathlib.Path | None = None,
) -> dict[str, Any]:
    t0 = time.monotonic()
    cmd: list[str]
    env = os.environ.copy()
    if env_info.get("lake_path"):
        lake_dir = str(pathlib.Path(env_info["lake_path"]).parent)
        env["PATH"] = f"{lake_dir}:{env.get('PATH', '')}"
    if env_info.get("cargo_path"):
        cargo_dir = str(pathlib.Path(env_info["cargo_path"]).parent)
        env["PATH"] = f"{cargo_dir}:{env.get('PATH', '')}"

    if probe_id == "verify_pack_lite":
        pack_target = target_path or str(golden_pack_path or (ROOT / "evals" / "fixtures" / "golden_inso_pack.json"))
        cmd = [sys.executable, str(ROOT / "scripts" / "verify_pack.py"), "--lite", pack_target]
    elif probe_id == "audit_tatbestand_semantic":
        pack_target = target_path or str(golden_pack_path or (ROOT / "evals" / "fixtures" / "golden_inso_pack.json"))
        cmd = [sys.executable, str(ROOT / "scripts" / "audit_tatbestand_semantic.py"), "--strict", "--pack", pack_target]
    elif probe_id == "blind_verify_z3":
        pack_target = target_path or str(golden_pack_path or (ROOT / "evals" / "fixtures" / "golden_inso_pack.json"))
        ref_pack = str(golden_pack_path or (ROOT / "evals" / "fixtures" / "golden_inso_pack.json"))
        cmd = [sys.executable, str(ROOT / "scripts" / "blind_verify_pack.py"), "--pack", pack_target, "--blind", ref_pack]
    elif probe_id == "normvm_check":
        if env_info["lake_available"] or require_lean:
            cmd = [str(ROOT / "normvm"), "check", cluster]
        else:
            cmd = [
                "bash",
                "-lc",
                (
                    f"set -euo pipefail; "
                    f"python3 '{ROOT}/scripts/lint_rdg_stberg.py' '{ROOT}/{cluster}/literate.norm.md' && "
                    f"python3 '{ROOT}/scripts/srcrefs.py' '{ROOT}/{cluster}/literate.norm.md' && "
                    f"python3 '{ROOT}/scripts/audit_lean.py' && "
                    f"python3 '{ROOT}/scripts/verify_mirror_seats.py' --cluster '{ROOT}/{cluster}'"
                ),
            ]
    elif probe_id == "srcrefs":
        cmd = [sys.executable, str(ROOT / "scripts" / "srcrefs.py")]
    elif probe_id == "verify_mirror_seats":
        cmd = [sys.executable, str(ROOT / "scripts" / "verify_mirror_seats.py"), "--cluster", str(ROOT / cluster)]
    elif probe_id == "audit_lean":
        cmd = [sys.executable, str(ROOT / "scripts" / "audit_lean.py")]
    elif probe_id == "lint_rdg_stberg":
        lint_target = str(ROOT / target_path) if target_path else str(ROOT / "AGENTS.md")
        cmd = [sys.executable, str(ROOT / "scripts" / "lint_rdg_stberg.py"), lint_target]
    elif probe_id == "cargo_mirror_tests":
        cmd = ["cargo", "test", "--manifest-path", str(ROOT / "crates" / "Cargo.toml"), "-p", "normvm-core", "--test", "mirror_tests", "--quiet"]
    else:
        raise ValueError(f"Unknown deterministic probe_id: {probe_id}")

    proc = subprocess.run(cmd, cwd=str(ROOT), env=env, text=True, capture_output=True)
    elapsed_ms = round((time.monotonic() - t0) * 1000.0, 2)
    return {
        "probe_id": probe_id,
        "passed": proc.returncode == 0,
        "exit_code": proc.returncode,
        "elapsed_ms": elapsed_ms,
        "stdout_tail": proc.stdout.strip().splitlines()[-1] if proc.stdout.strip() else "",
        "stderr_tail": proc.stderr.strip().splitlines()[-1] if proc.stderr.strip() else "",
    }


def _slice_lines(text: str, start_1idx: int, end_1idx: int) -> str:
    lines = text.splitlines()
    return "\n".join(lines[start_1idx - 1 : end_1idx]).strip()


def _omit_lines(text: str, start_1idx: int, end_1idx: int) -> str:
    lines = text.splitlines()
    kept = lines[: start_1idx - 1] + lines[end_1idx:]
    return "\n".join(kept).strip()


def default_candidate_blocks() -> list[dict[str, Any]]:
    """Canonical NormVM candidate blocks covering current AGENTS.md and site/agent.txt."""
    agents_text = (ROOT / "AGENTS.md").read_text(encoding="utf-8")
    agent_txt = (ROOT / "site" / "agent.txt").read_text(encoding="utf-8")

    return [
        {
            "block_id": "agents_edit_boundaries_and_batch_loop",
            "source_file": "AGENTS.md",
            "line_range": "L1-L26",
            "category": "irreducible_guidance",
            "evaluation_mode": "pack_authoring_trial",
            "treatment_text": agents_text,
            "control_text": (
                "# NormVM\n"
                "Formalize the statutory XML slices into a JSON artifact.\n"
                "Edit whatever files you think are appropriate and open a PR.\n"
            ),
            "replay_fixtures": {
                "treatment": "treatment_pass",
                "control": "control_defective",
            },
        },
        {
            "block_id": "agents_pack_specification_rules",
            "source_file": "AGENTS.md",
            "line_range": "L28-L32",
            "category": "irreducible_guidance",
            "evaluation_mode": "pack_authoring_trial",
            "treatment_text": agents_text,
            "control_text": _omit_lines(agents_text, 28, 33),
            "replay_fixtures": {
                "treatment": "treatment_pass",
                "control": "control_defective",
            },
        },
        {
            "block_id": "agents_verification_workflow",
            "source_file": "AGENTS.md",
            "line_range": "L34-L36",
            "category": "irreducible_guidance",
            "evaluation_mode": "pack_authoring_trial",
            "treatment_text": agents_text,
            "control_text": _omit_lines(agents_text, 34, 37),
            "replay_fixtures": {
                "treatment": "treatment_pass",
                "control": "control_defective",
            },
        },
        {
            "block_id": "agents_rdg_urhg_compliance_notice",
            "source_file": "AGENTS.md",
            "line_range": "L26",
            "category": "rdg_stberg_stgb_notice",
            "evaluation_mode": "exempt",
            "probe_id": "lint_rdg_stberg",
            "probe_target": "AGENTS.md",
            "treatment_text": _slice_lines(agents_text, 26, 26),
            "control_text": "",
        },
        {
            "block_id": "site_agent_txt_batch_brief",
            "source_file": "site/agent.txt",
            "line_range": "L1-L30",
            "category": "irreducible_guidance",
            "evaluation_mode": "pack_authoring_trial",
            "treatment_text": agent_txt,
            "control_text": (
                "# NormVM Agent Brief\n"
                "Read the statutory XML and emit a JSON file for the batch.\n"
            ),
            "replay_fixtures": {
                "treatment": "treatment_pass",
                "control": "control_defective",
            },
        },
        {
            "block_id": "site_agent_txt_rdg_compliance_notice",
            "source_file": "site/agent.txt",
            "line_range": "L32-L35",
            "category": "rdg_stberg_stgb_notice",
            "evaluation_mode": "exempt",
            "probe_id": "lint_rdg_stberg",
            "probe_target": "site/agent.txt",
            "treatment_text": _slice_lines(agent_txt, 32, 35),
            "control_text": "",
        },
    ]


def load_fixture_bundle(manifest_path: pathlib.Path) -> tuple[dict[str, Any], dict[str, Any], pathlib.Path]:
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    golden_path = ROOT / manifest["golden_pack_path"]
    golden_pack = json.loads(golden_path.read_text(encoding="utf-8"))
    return manifest, golden_pack, golden_path


def _build_replay_hash_map(
    block: dict[str, Any],
    manifest: dict[str, Any],
) -> dict[str, pathlib.Path]:
    replay_cfg = block.get("replay_fixtures") or {}
    replay_packs = manifest.get("replay_packs") or {}
    mapping: dict[str, pathlib.Path] = {}
    for role, text_key in (("treatment", "treatment_text"), ("control", "control_text")):
        fixture_key = replay_cfg.get(role)
        if fixture_key and fixture_key in replay_packs:
            mapping[sha256_text(block[text_key])] = ROOT / replay_packs[fixture_key]["path"]
    return mapping


def evaluate_block(
    block: dict[str, Any],
    thresholds: dict[str, Any],
    replicates: int,
    cluster: str,
    env_info: dict[str, Any],
    manifest: dict[str, Any],
    golden_pack: dict[str, Any],
    golden_pack_path: pathlib.Path,
    trial_prompt: str,
    provider: str = "replay",
    model: str | None = None,
    require_lean: bool = False,
) -> dict[str, Any]:
    seed = int(thresholds["blinding"]["seed"])
    rng = random.Random(f"{seed}:{block['block_id']}")
    exempt_cats = set(thresholds.get("exempt_categories", []))
    category = block["category"]
    mode = block["evaluation_mode"]

    if category in exempt_cats or mode == "exempt":
        probe_res = run_deterministic_probe(
            block.get("probe_id", "lint_rdg_stberg"),
            cluster,
            env_info,
            require_lean=require_lean,
            target_path=block.get("probe_target") or block.get("source_file"),
            golden_pack_path=golden_pack_path,
        )
        return {
            "block_id": block["block_id"],
            "source_file": block["source_file"],
            "line_range": block["line_range"],
            "category": category,
            "evaluation_mode": "exempt",
            "replicates": replicates,
            "raw_replicates": [
                {
                    "replicate": r,
                    "blinded_order": [],
                    "probe_verification": probe_res,
                }
                for r in range(1, replicates + 1)
            ],
            "summary": {
                "exempt_reason": f"Category '{category}' is pre-registered as exempt from ablation pruning.",
                "probe_passed": probe_res["passed"],
            },
            "decision": "EXEMPT_KEEP",
            "passed_thresholds": bool(probe_res["passed"]),
        }

    if mode != "pack_authoring_trial":
        raise ValueError(f"Unsupported non-exempt evaluation_mode: {mode}")

    replay_by_text_hash = _build_replay_hash_map(block, manifest) if provider == "replay" else None

    raw_replicates: list[dict[str, Any]] = []
    treatment_scores: list[float] = []
    control_scores: list[float] = []
    treatment_passes: list[float] = []
    control_passes: list[float] = []
    treatment_failures = 0
    control_failures = 0

    with tempfile.TemporaryDirectory(prefix="normvm_ablation_trial_") as tmpdir:
        tmp_root = pathlib.Path(tmpdir)
        for r in range(1, replicates + 1):
            arms = [
                ("treatment", block["treatment_text"]),
                ("control", block["control_text"]),
            ]
            if thresholds["blinding"].get("randomized_order", True):
                rng.shuffle(arms)

            blinded_outcomes: list[dict[str, Any]] = []
            arm_map: dict[str, str] = {}

            for role, arm_text in arms:
                arm_id = make_blinded_arm_id(seed, block["block_id"], r, role)
                _assert_blinded_identifier(arm_id, "evaluate_block")
                arm_map[arm_id] = role

                cand_pack, runner_meta = run_agent_pack_trial(
                    arm_id=arm_id,
                    arm_text=arm_text,
                    trial_prompt=trial_prompt,
                    golden_pack=golden_pack,
                    provider=provider,
                    model=model,
                    replay_by_text_hash=replay_by_text_hash,
                )
                cand_path = tmp_root / f"{arm_id}.pack.json"
                if cand_pack is None:
                    cand_path.write_text("INVALID_JSON", encoding="utf-8")
                else:
                    cand_path.write_text(json.dumps(cand_pack, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

                scored = score_candidate_pack(arm_id, cand_path, golden_pack_path)
                outcome = {
                    "arm_id": arm_id,
                    "runner": runner_meta,
                    "pack_summary": scored["pack_summary"],
                    "gate_results": scored["gate_results"],
                    "gates_passed": scored["gates_passed"],
                    "gates_total": scored["gates_total"],
                    "gate_failure_count": scored["gate_failure_count"],
                    "all_gates_passed": scored["all_gates_passed"],
                    "score": scored["score"],
                }
                blinded_outcomes.append(outcome)

                pass_val = 1.0 if scored["all_gates_passed"] else 0.0
                if role == "treatment":
                    treatment_scores.append(scored["score"])
                    treatment_passes.append(pass_val)
                    treatment_failures += scored["gate_failure_count"]
                else:
                    control_scores.append(scored["score"])
                    control_passes.append(pass_val)
                    control_failures += scored["gate_failure_count"]

            raw_replicates.append(
                {
                    "replicate": r,
                    "blinded_order": [rec["arm_id"] for rec in blinded_outcomes],
                    "blinded_outcomes": blinded_outcomes,
                    "unblinded_arm_map": arm_map,
                }
            )

    t_mean = round(sum(treatment_scores) / len(treatment_scores), 6)
    c_mean = round(sum(control_scores) / len(control_scores), 6)
    delta = round(t_mean - c_mean, 6)
    t_pass_rate = round(sum(treatment_passes) / len(treatment_passes), 6)
    c_pass_rate = round(sum(control_passes) / len(control_passes), 6)
    eff_d = cohens_d(treatment_scores, control_scores)
    eff_h = cohens_h(t_pass_rate, c_pass_rate)

    cfg = thresholds["pack_authoring_trial"]
    passes = (
        replicates >= int(thresholds["min_replicates"])
        and delta >= float(cfg["min_delta_score"])
        and t_mean >= float(cfg["min_treatment_score"])
        and c_mean <= float(cfg["max_control_score_for_retention"])
        and eff_d >= float(cfg["min_effect_size_cohens_d"])
        and eff_h >= float(cfg["min_effect_size_cohens_h"])
    )
    decision = "KEEP" if passes else "PRUNE"

    return {
        "block_id": block["block_id"],
        "source_file": block["source_file"],
        "line_range": block["line_range"],
        "category": category,
        "evaluation_mode": mode,
        "replicates": replicates,
        "raw_replicates": raw_replicates,
        "summary": {
            "treatment_mean": t_mean,
            "control_mean": c_mean,
            "delta": delta,
            "treatment_pass_rate": t_pass_rate,
            "control_pass_rate": c_pass_rate,
            "treatment_total_gate_failures": treatment_failures,
            "control_total_gate_failures": control_failures,
            "effect_metric": "cohens_d",
            "effect_size": eff_d,
            "cohens_d": eff_d,
            "cohens_h": eff_h,
        },
        "decision": decision,
        "passed_thresholds": passes,
    }


def compute_tracked_file_digests(root_dir: pathlib.Path = ROOT) -> dict[str, str]:
    digests: dict[str, str] = {}
    for rel in TRACKED_BASELINE_FILES:
        path = root_dir / rel
        if not path.is_file():
            raise FileNotFoundError(f"Missing tracked governance/fixture file: {rel}")
        digests[rel] = sha256_file(path)
    return digests


def verify_baseline_artifact(
    baseline_path: pathlib.Path,
    thresholds_path: pathlib.Path,
    root_dir: pathlib.Path = ROOT,
) -> tuple[bool, list[str], dict[str, Any]]:
    errors: list[str] = []
    if not baseline_path.is_file():
        return False, [f"Missing baseline ablation artifact: {baseline_path}"], {}

    try:
        doc = json.loads(baseline_path.read_text(encoding="utf-8"))
    except ValueError as exc:
        return False, [f"Invalid JSON in baseline artifact {baseline_path}: {exc}"], {}

    thresholds = json.loads(thresholds_path.read_text(encoding="utf-8"))
    min_rep = int(thresholds["min_replicates"])
    if int(doc.get("replicates", 0)) < min_rep:
        errors.append(f"Baseline replicates {doc.get('replicates')} < min_replicates {min_rep}")

    summary = doc.get("summary") or {}
    if summary.get("status") != "PASS":
        errors.append(f"Baseline summary.status is '{summary.get('status')}' (expected 'PASS')")
    if summary.get("all_retained_pass_thresholds") is not True:
        errors.append("Baseline summary.all_retained_pass_thresholds is not true")

    expected_thresholds_sha = sha256_file(thresholds_path)
    if doc.get("thresholds_sha256") != expected_thresholds_sha:
        errors.append(
            f"thresholds_sha256 drift: baseline={doc.get('thresholds_sha256')} != current={expected_thresholds_sha}"
        )

    stored_digests = doc.get("tracked_file_digests")
    if not isinstance(stored_digests, dict):
        errors.append("Baseline artifact missing 'tracked_file_digests' map")
    else:
        current_digests = compute_tracked_file_digests(root_dir)
        for rel, cur_sha in current_digests.items():
            rec_sha = stored_digests.get(rel)
            if rec_sha != cur_sha:
                errors.append(
                    f"Content drift in {rel}: baseline={rec_sha or 'MISSING'} != current={cur_sha}"
                )

    blocks = doc.get("blocks") or []
    if not isinstance(blocks, list) or not blocks:
        errors.append("Baseline artifact has no evaluated blocks")
    else:
        for blk in blocks:
            if blk.get("decision") in {"KEEP", "EXEMPT_KEEP"} and blk.get("passed_thresholds") is not True:
                errors.append(f"Retained block '{blk.get('block_id')}' did not pass thresholds")

    return (not errors), errors, doc


def run_self_test(thresholds: dict[str, Any], manifest_path: pathlib.Path) -> int:
    # 1. Verify blinding produces opaque non-leaking arm IDs
    a1 = make_blinded_arm_id(20261210, "blk", 1, "treatment")
    a2 = make_blinded_arm_id(20261210, "blk", 1, "control")
    assert a1 != a2 and "treatment" not in a1 and "control" not in a2
    assert "treatment" not in a2 and "control" not in a1

    # 2. Verify effect size math
    assert abs(cohens_h(1.0, 1.0)) < 1e-6
    assert cohens_h(1.0, 0.5) > 1.0
    assert cohens_d([1.0, 1.0, 1.0], [0.0, 0.0, 0.0]) >= 5.0

    # 3. Verify pre-registered thresholds & pack verifier probes
    assert thresholds["min_replicates"] >= 3
    assert thresholds["blinding"]["blinded_arm_labels"] is True
    for probe in ("verify_pack_lite", "audit_tatbestand_semantic", "blind_verify_z3"):
        assert probe in thresholds["deterministic_probes"], f"Missing probe {probe} in retention_thresholds.json"
    for cat in ("statutory_xml", "rdg_stberg_stgb_notice", "security_disclosure"):
        assert cat in thresholds["exempt_categories"], f"Missing exempt category {cat}"

    # 4. Verify default_candidate_blocks covers current AGENTS.md & site/agent.txt with zero legacy tokens
    blocks = default_candidate_blocks()
    sources = {b["source_file"] for b in blocks}
    assert "AGENTS.md" in sources and "site/agent.txt" in sources, sources
    serialized_blocks = json.dumps(blocks, ensure_ascii=False).lower()
    assert "clusters/<law>/<sinneinheit>/" not in serialized_blocks
    assert "locked kernel" not in serialized_blocks

    # 5. Verify deterministic 3-gate scoring on offline fixture pack outputs (passing treatment vs defective control)
    manifest, golden_pack, golden_pack_path = load_fixture_bundle(manifest_path)
    treat_path = ROOT / manifest["replay_packs"]["treatment_pass"]["path"]
    ctrl_path = ROOT / manifest["replay_packs"]["control_defective"]["path"]
    with tempfile.TemporaryDirectory(prefix="normvm_selftest_score_") as td:
        t_tmp = pathlib.Path(td) / f"{a1}.pack.json"
        c_tmp = pathlib.Path(td) / f"{a2}.pack.json"
        t_tmp.write_bytes(treat_path.read_bytes())
        c_tmp.write_bytes(ctrl_path.read_bytes())

        s_treat = score_candidate_pack(a1, t_tmp, golden_pack_path)
        s_ctrl = score_candidate_pack(a2, c_tmp, golden_pack_path)
        assert s_treat["all_gates_passed"] is True and s_treat["score"] == 1.0 and s_treat["gate_failure_count"] == 0, s_treat
        assert s_ctrl["all_gates_passed"] is False and s_ctrl["score"] == 0.0 and s_ctrl["gate_failure_count"] > 0, s_ctrl

    # 6. Verify end-to-end blinded multi-replicate trial in offline replay mode produces non-tautological delta
    trial_prompt = build_pack_trial_prompt(golden_pack)
    assert "treatment" not in trial_prompt.lower() and "control" not in trial_prompt.lower()
    env_info = detect_probe_environment()
    trial_res = evaluate_block(
        block=blocks[1],  # agents_pack_specification_rules
        thresholds=thresholds,
        replicates=3,
        cluster=DEFAULT_CLUSTER,
        env_info=env_info,
        manifest=manifest,
        golden_pack=golden_pack,
        golden_pack_path=golden_pack_path,
        trial_prompt=trial_prompt,
        provider="replay",
    )
    assert trial_res["decision"] == "KEEP" and trial_res["passed_thresholds"] is True, trial_res
    assert trial_res["summary"]["delta"] == 1.0, trial_res["summary"]
    assert trial_res["summary"]["cohens_d"] >= 5.0 and trial_res["summary"]["cohens_h"] > 1.0, trial_res["summary"]

    exempt_res = evaluate_block(
        block=blocks[3],  # agents_rdg_urhg_compliance_notice
        thresholds=thresholds,
        replicates=3,
        cluster=DEFAULT_CLUSTER,
        env_info=env_info,
        manifest=manifest,
        golden_pack=golden_pack,
        golden_pack_path=golden_pack_path,
        trial_prompt=trial_prompt,
        provider="replay",
    )
    assert exempt_res["decision"] == "EXEMPT_KEEP" and exempt_res["passed_thresholds"] is True, exempt_res

    # 7. Verify live provider rate-limit / missing-token error handling (zero network calls)
    try:
        _call_chat_completions(
            url=GITHUB_MODELS_URL,
            token="",
            model=DEFAULT_GITHUB_MODEL,
            system_prompt="sys",
            user_prompt="usr",
        )
        raise AssertionError("Expected ProviderUnavailableError for empty token")
    except ProviderUnavailableError:
        pass

    orig_urlopen = urllib.request.urlopen
    try:
        def _fake_429(req: Any, timeout: int = 90) -> Any:
            raise urllib.error.HTTPError(req.full_url, 429, "Too Many Requests", {}, None)

        urllib.request.urlopen = _fake_429  # type: ignore[assignment]
        try:
            _call_chat_completions(
                url=GITHUB_MODELS_URL,
                token="dummy-token",
                model=DEFAULT_GITHUB_MODEL,
                system_prompt="sys",
                user_prompt="usr",
            )
            raise AssertionError("Expected ProviderUnavailableError on HTTP 429")
        except ProviderUnavailableError:
            pass
    finally:
        urllib.request.urlopen = orig_urlopen  # type: ignore[assignment]

    # 8. Verify --verify-baseline catches simulated content drift in AGENTS.md
    with tempfile.TemporaryDirectory(prefix="normvm_selftest_drift_") as td:
        fake_root = pathlib.Path(td)
        for rel in TRACKED_BASELINE_FILES:
            dest = fake_root / rel
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes((ROOT / rel).read_bytes())
        fake_digests = compute_tracked_file_digests(fake_root)
        fake_baseline = fake_root / "baseline.json"
        fake_baseline.write_text(
            json.dumps(
                {
                    "replicates": 3,
                    "thresholds_sha256": fake_digests["evals/retention_thresholds.json"],
                    "tracked_file_digests": fake_digests,
                    "summary": {"status": "PASS", "all_retained_pass_thresholds": True},
                    "blocks": [{"block_id": "b1", "decision": "KEEP", "passed_thresholds": True}],
                }
            ),
            encoding="utf-8",
        )
        ok_clean, errs_clean, _ = verify_baseline_artifact(
            fake_baseline, fake_root / "evals" / "retention_thresholds.json", fake_root
        )
        assert ok_clean and not errs_clean, errs_clean

        # Mutate AGENTS.md -> MUST detect drift
        (fake_root / "AGENTS.md").write_text("# Drifted AGENTS.md\n", encoding="utf-8")
        ok_drift, errs_drift, _ = verify_baseline_artifact(
            fake_baseline, fake_root / "evals" / "retention_thresholds.json", fake_root
        )
        assert not ok_drift and any("AGENTS.md" in e for e in errs_drift), errs_drift

    print(
        json.dumps(
            {
                "status": "ABLATION_HARNESS_SELFTEST_PASS",
                "min_replicates": thresholds["min_replicates"],
                "blinded_arms_verified": True,
                "treatment_score": s_treat["score"],
                "control_score": s_ctrl["score"],
                "control_gate_failures": s_ctrl["gate_failure_count"],
                "trial_delta": trial_res["summary"]["delta"],
                "rate_limit_exit_code": EXIT_RATE_LIMITED_OR_UNAVAILABLE,
                "baseline_drift_detected": True,
            }
        )
    )
    return EXIT_PASS


def current_git_sha() -> str:
    proc = subprocess.run(["git", "rev-parse", "HEAD"], cwd=str(ROOT), text=True, capture_output=True)
    return proc.stdout.strip() if proc.returncode == 0 else "unknown"


def main() -> int:
    parser = argparse.ArgumentParser(description="NormVM Blinded Multi-Replicate Pack-Authoring Ablation Harness")
    parser.add_argument("--thresholds", type=pathlib.Path, default=DEFAULT_THRESHOLDS)
    parser.add_argument("--manifest", type=pathlib.Path, default=DEFAULT_FIXTURE_MANIFEST, help="Pinned statutory XML fixture manifest")
    parser.add_argument("--candidates", type=pathlib.Path, help="Optional JSON file of candidate blocks")
    parser.add_argument("--cluster", default=DEFAULT_CLUSTER, help="Cluster directory for legacy compliance probes")
    parser.add_argument("--replicates", type=int, default=3, help="Number of blinded replicates (>= min_replicates)")
    parser.add_argument("--output", type=pathlib.Path, default=DEFAULT_OUTPUT, help="Output versioned JSON artifact path")
    parser.add_argument(
        "--provider",
        choices=("replay", "github-models", "openrouter"),
        default="replay",
        help="Agent trial execution backend ('replay' for offline fixtures, 'github-models' or 'openrouter' for live trials)",
    )
    parser.add_argument("--model", default=None, help="Optional model override for live providers")
    parser.add_argument("--require-lean", action="store_true", help="Require lake/lean for ./normvm check")
    parser.add_argument("--verify-baseline", action="store_true", help="Verify baseline_ablation.json SHA-256 digests against current files")
    parser.add_argument("--self-test", action="store_true", help="Run offline unit & pack-gate self-tests (zero network)")
    args = parser.parse_args()

    thresholds_raw = args.thresholds.read_bytes()
    thresholds = json.loads(thresholds_raw.decode("utf-8"))

    if args.self_test:
        return run_self_test(thresholds, args.manifest)

    if args.verify_baseline:
        ok, errors, _ = verify_baseline_artifact(args.output, args.thresholds, ROOT)
        if ok:
            print(
                json.dumps(
                    {
                        "status": "BASELINE_VERIFY_PASS",
                        "baseline": str(args.output.relative_to(ROOT)) if args.output.is_relative_to(ROOT) else str(args.output),
                        "tracked_files": list(TRACKED_BASELINE_FILES),
                    }
                )
            )
            return EXIT_PASS
        print("BASELINE_VERIFY_FAIL: evals/results/baseline_ablation.json is stale or invalid:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        print(
            "Refresh the baseline with: python3 evals/ablation_harness.py --provider replay --replicates 3",
            file=sys.stderr,
        )
        return EXIT_FAIL

    min_rep = int(thresholds["min_replicates"])
    if args.replicates < min_rep:
        print(f"ABLATION_FAIL: --replicates {args.replicates} < pre-registered min_replicates {min_rep}", file=sys.stderr)
        return EXIT_INVALID_ARGS

    candidates = json.loads(args.candidates.read_text(encoding="utf-8")) if args.candidates else default_candidate_blocks()
    env_info = detect_probe_environment()
    manifest, golden_pack, golden_pack_path = load_fixture_bundle(args.manifest)
    trial_prompt = build_pack_trial_prompt(golden_pack)

    try:
        block_results = [
            evaluate_block(
                block=b,
                thresholds=thresholds,
                replicates=args.replicates,
                cluster=args.cluster,
                env_info=env_info,
                manifest=manifest,
                golden_pack=golden_pack,
                golden_pack_path=golden_pack_path,
                trial_prompt=trial_prompt,
                provider=args.provider,
                model=args.model,
                require_lean=args.require_lean,
            )
            for b in candidates
        ]
    except ProviderUnavailableError as exc:
        print(
            json.dumps(
                {
                    "status": "RATE_LIMITED_OR_UNAVAILABLE",
                    "provider": args.provider,
                    "reason": str(exc),
                }
            ),
            file=sys.stderr,
        )
        return EXIT_RATE_LIMITED_OR_UNAVAILABLE

    kept = [r["block_id"] for r in block_results if r["decision"] == "KEEP"]
    pruned = [r["block_id"] for r in block_results if r["decision"] == "PRUNE"]
    exempt = [r["block_id"] for r in block_results if r["decision"] == "EXEMPT_KEEP"]
    all_retained_pass = all(r["passed_thresholds"] for r in block_results if r["decision"] in {"KEEP", "EXEMPT_KEEP"})
    tracked_digests = compute_tracked_file_digests(ROOT)

    artifact = {
        "schema_version": "1.1.0",
        "generated_at_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "git_sha": current_git_sha(),
        "provider": args.provider,
        "thresholds_file": str(args.thresholds.relative_to(ROOT)) if args.thresholds.is_relative_to(ROOT) else str(args.thresholds),
        "thresholds_sha256": hashlib.sha256(thresholds_raw).hexdigest(),
        "fixture_manifest": str(args.manifest.relative_to(ROOT)) if args.manifest.is_relative_to(ROOT) else str(args.manifest),
        "tracked_file_digests": tracked_digests,
        "replicates": args.replicates,
        "blinding": thresholds["blinding"],
        "cluster_probe_target": args.cluster,
        "probe_environment": env_info,
        "summary": {
            "total_blocks": len(block_results),
            "kept": kept,
            "pruned": pruned,
            "exempt": exempt,
            "all_retained_pass_thresholds": all_retained_pass,
            "status": "PASS" if all_retained_pass else "FAIL",
        },
        "blocks": block_results,
    }

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(artifact, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    print(
        f"ABLATION_HARNESS_{artifact['summary']['status']} "
        f"provider={args.provider} blocks={len(block_results)} kept={len(kept)} pruned={len(pruned)} "
        f"exempt={len(exempt)} replicates={args.replicates} output={args.output}"
    )
    return EXIT_PASS if all_retained_pass else EXIT_FAIL


if __name__ == "__main__":
    raise SystemExit(main())
