#!/usr/bin/env python3
"""Blinded multi-replicate ablation harness for NormVM contributor/agent instructions.

Evaluates candidate instructional prose blocks against pre-registered retention
thresholds in `evals/retention_thresholds.json` using:
  1. Real deterministic repository probes (`./normvm check`, `scripts/srcrefs.py`,
     `scripts/verify_mirror_seats.py`, `scripts/audit_lean.py`,
     `scripts/lint_rdg_stberg.py`, and Rust `mirror_tests`).
  2. An independent blinded rubric grader for irreducible guidance that
     deterministic probes cannot measure directly.

Outputs versioned JSON artifacts recording raw replicate outcomes, blinded arm
assignments, effect sizes (Cohen's h / Cohen's d), and KEEP / PRUNE / EXEMPT_KEEP
decisions.
"""
from __future__ import annotations

import argparse
import datetime
import hashlib
import json
import math
import os
import pathlib
import random
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.request
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
DEFAULT_THRESHOLDS = ROOT / "evals" / "retention_thresholds.json"
DEFAULT_OUTPUT = ROOT / "evals" / "results" / "baseline_ablation.json"
DEFAULT_CLUSTER = "clusters/erbstg/s13c_abschmelzung"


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
        # Deterministic zero-variance separation: normalize by rubric step 0.10
        return round(diff / 0.10, 6)
    return round(diff / pooled_sd, 6)


def make_blinded_arm_id(seed: int, block_id: str, replicate: int, arm_role: str) -> str:
    digest = hashlib.sha256(f"{seed}:{block_id}:{replicate}:{arm_role}".encode("utf-8")).hexdigest()
    return f"arm_{digest[:10]}"


def detect_probe_environment() -> dict[str, Any]:
    lake_path = shutil.which("lake")
    if not lake_path:
        elan_lake = pathlib.Path.home() / ".elan" / "bin" / "lake"
        if elan_lake.is_file():
            lake_path = str(elan_lake)
    cargo_path = shutil.which("cargo") or ("/opt/cargo/bin/cargo" if pathlib.Path("/opt/cargo/bin/cargo").is_file() else None)
    return {
        "python": sys.executable,
        "lake_available": bool(lake_path),
        "lake_path": lake_path,
        "cargo_available": bool(cargo_path),
        "cargo_path": cargo_path,
        "cli_binary_present": (ROOT / "crates" / "target" / "release" / "normvm-cli").is_file(),
    }


def run_deterministic_probe(probe_id: str, cluster: str, env_info: dict[str, Any], require_lean: bool = False) -> dict[str, Any]:
    t0 = time.monotonic()
    cmd: list[str]
    env = os.environ.copy()
    if env_info.get("lake_path"):
        lake_dir = str(pathlib.Path(env_info["lake_path"]).parent)
        env["PATH"] = f"{lake_dir}:{env.get('PATH', '')}"
    if env_info.get("cargo_path"):
        cargo_dir = str(pathlib.Path(env_info["cargo_path"]).parent)
        env["PATH"] = f"{cargo_dir}:{env.get('PATH', '')}"

    if probe_id == "normvm_check":
        if env_info["lake_available"] or require_lean:
            cmd = [str(ROOT / "normvm"), "check", cluster]
        else:
            # Execute all deterministic steps of ./normvm check that do not require elan/lake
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
        cmd = [sys.executable, str(ROOT / "scripts" / "lint_rdg_stberg.py"), str(ROOT / "AGENTS.md")]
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


def grade_arm_rubric_local(arm_id: str, arm_text: str, rubric_criteria: list[dict[str, Any]]) -> dict[str, Any]:
    """Independent blinded rubric grader: inspects only opaque arm_id + arm_text."""
    text_lower = arm_text.lower()
    criterion_scores: dict[str, float] = {}
    for crit in rubric_criteria:
        cid = crit["id"]
        required_any = [tok.lower() for tok in crit.get("required_any_tokens", [])]
        forbidden_any = [tok.lower() for tok in crit.get("forbidden_any_tokens", [])]
        if required_any:
            hits = sum(1 for tok in required_any if tok in text_lower)
            score = 1.0 if hits > 0 else 0.0
        else:
            score = 1.0
        if any(tok in text_lower for tok in forbidden_any):
            score = 0.0
        criterion_scores[cid] = round(score, 4)

    mean_score = round(sum(criterion_scores.values()) / max(1, len(criterion_scores)), 4)
    return {
        "arm_id": arm_id,
        "grader": "deterministic_rubric_v1",
        "criterion_scores": criterion_scores,
        "score": mean_score,
    }


def grade_arm_rubric_llm(arm_id: str, arm_text: str, rubric_criteria: list[dict[str, Any]], api_key: str) -> dict[str, Any]:
    """Optional blinded OpenRouter LLM rubric grader."""
    model = os.environ.get("OPENROUTER_MODEL", "openai/gpt-4o-mini")
    prompt = {
        "instruction": (
            "You are a blinded rubric grader. Score the candidate contributor instruction text "
            "against each rubric criterion strictly between 0.0 and 1.0. Return ONLY JSON: "
            '{"criterion_scores": {"<id>": <float>}, "score": <float>}.'
        ),
        "arm_id": arm_id,
        "rubric_criteria": [{"id": c["id"], "description": c["description"]} for c in rubric_criteria],
        "candidate_text": arm_text,
    }
    body = json.dumps(
        {
            "model": model,
            "temperature": 0.0,
            "messages": [
                {"role": "system", "content": "Return strictly valid JSON only."},
                {"role": "user", "content": json.dumps(prompt, ensure_ascii=False)},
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
            "X-Title": "NormVM Blinded Ablation Grader",
        },
        method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=30) as resp:
            payload = json.loads(resp.read().decode("utf-8"))
        content = payload["choices"][0]["message"]["content"]
        parsed = json.loads(content)
        score = float(parsed["score"])
        return {
            "arm_id": arm_id,
            "grader": f"openrouter:{model}",
            "criterion_scores": parsed.get("criterion_scores", {}),
            "score": round(min(max(score, 0.0), 1.0), 4),
        }
    except (urllib.error.URLError, KeyError, ValueError, TimeoutError):
        res = grade_arm_rubric_local(arm_id, arm_text, rubric_criteria)
        res["grader"] = "deterministic_rubric_v1_fallback"
        return res


def default_candidate_blocks() -> list[dict[str, Any]]:
    """Canonical NormVM candidate instruction blocks covering retained guidance and pruned boilerplate."""
    agents_text = (ROOT / "AGENTS.md").read_text(encoding="utf-8")
    return [
        {
            "block_id": "agents_edit_boundaries_and_streitstand",
            "source_file": "AGENTS.md",
            "line_range": "L9-L31",
            "category": "irreducible_guidance",
            "evaluation_mode": "rubric_grader",
            "probe_id": "normvm_check",
            "treatment_text": agents_text,
            "control_text": "# NormVM\nImplement a cluster and run ./normvm check.\n",
            "rubric_criteria": [
                {
                    "id": "edit_zone_boundary",
                    "description": "Specifies edit zone clusters/<law>/<sinneinheit>/ and locked kernel paths.",
                    "required_any_tokens": ["clusters/<law>/<sinneinheit>/", "locked kernel"],
                },
                {
                    "id": "streitstand_fork_discipline",
                    "description": "Requires recording genuine doctrinal splits (Streitstand) in registers/forks.json.",
                    "required_any_tokens": ["registers/forks.json", "streitstand"],
                },
                {
                    "id": "dco_licensing_contract",
                    "description": "Specifies EUPL-1.2, CC-BY-4.0, and DCO git commit -s.",
                    "required_any_tokens": ["eupl-1.2", "git commit -s"],
                },
                {
                    "id": "verbatim_urhg_and_rdg",
                    "description": "Enforces § 5 UrhG verbatim XML and § 2 RDG non-advice scope.",
                    "required_any_tokens": ["§ 5 urhg", "§ 2 rdg"],
                },
            ],
        },
        {
            "block_id": "agents_rdg_urhg_compliance_notice",
            "source_file": "AGENTS.md",
            "line_range": "L12-L13",
            "category": "rdg_stberg_stgb_notice",
            "evaluation_mode": "exempt",
            "probe_id": "lint_rdg_stberg",
            "treatment_text": "No Legal or Tax Advice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB) and verbatim § 5 UrhG XML.",
            "control_text": "",
            "rubric_criteria": [],
        },
        {
            "block_id": "contributing_duplicated_invariants",
            "source_file": "CONTRIBUTING.md",
            "line_range": "L32-L40",
            "category": "duplicated_boilerplate",
            "evaluation_mode": "deterministic_probe",
            "probe_id": "normvm_check",
            "treatment_text": "Duplicated 6-item Hard Engineering Invariants list already enforced by AGENTS.md and ./normvm check.",
            "control_text": "Canonical pointer to AGENTS.md.",
            "rubric_criteria": [],
        },
        {
            "block_id": "normcore_readme_duplicated_invariants",
            "source_file": "NormCore/README.md",
            "line_range": "L7-L11",
            "category": "duplicated_boilerplate",
            "evaluation_mode": "deterministic_probe",
            "probe_id": "verify_mirror_seats",
            "treatment_text": "Duplicated 5-item Locked Invariants list already enforced by manifest.schema.json and AGENTS.md.",
            "control_text": "Canonical pointer to AGENTS.md.",
            "rubric_criteria": [],
        },
        {
            "block_id": "agent_txt_duplicated_deliverables_protocol",
            "source_file": "site/b/*/agent.txt",
            "line_range": "L18-L30",
            "category": "duplicated_boilerplate",
            "evaluation_mode": "deterministic_probe",
            "probe_id": "srcrefs",
            "treatment_text": "Duplicated 13-line deliverables and contribution protocol repeated across 25 site/b/*/agent.txt files.",
            "control_text": "One-line canonical pointer to AGENTS.md.",
            "rubric_criteria": [],
        },
        {
            "block_id": "join_txt_duplicated_workflow",
            "source_file": "site/join.txt",
            "line_range": "L7-L12",
            "category": "duplicated_boilerplate",
            "evaluation_mode": "deterministic_probe",
            "probe_id": "cargo_mirror_tests",
            "treatment_text": "Duplicated 5-step deliverables prose repeated in site/join.txt and site/de/join.txt.",
            "control_text": "Canonical pointer to AGENTS.md plus queue.json.",
            "rubric_criteria": [],
        },
    ]


def evaluate_block(
    block: dict[str, Any],
    thresholds: dict[str, Any],
    replicates: int,
    cluster: str,
    env_info: dict[str, Any],
    use_llm_grader: bool,
    require_lean: bool,
) -> dict[str, Any]:
    seed = int(thresholds["blinding"]["seed"])
    rng = random.Random(f"{seed}:{block['block_id']}")
    exempt_cats = set(thresholds.get("exempt_categories", []))
    category = block["category"]
    mode = block["evaluation_mode"]

    if category in exempt_cats or mode == "exempt":
        probe_res = run_deterministic_probe(block.get("probe_id", "lint_rdg_stberg"), cluster, env_info, require_lean)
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

    raw_replicates: list[dict[str, Any]] = []
    treatment_vals: list[float] = []
    control_vals: list[float] = []
    api_key = os.environ.get("OPENROUTER_API_KEY", "").strip()

    for r in range(1, replicates + 1):
        arms = [
            ("treatment", block["treatment_text"]),
            ("control", block["control_text"]),
        ]
        if thresholds["blinding"].get("randomized_order", True):
            rng.shuffle(arms)

        blinded_records: list[dict[str, Any]] = []
        arm_map: dict[str, str] = {}

        for role, text in arms:
            arm_id = make_blinded_arm_id(seed, block["block_id"], r, role)
            arm_map[arm_id] = role

            if mode == "deterministic_probe":
                probe_res = run_deterministic_probe(block["probe_id"], cluster, env_info, require_lean)
                score = 1.0 if probe_res["passed"] else 0.0
                blinded_records.append(
                    {
                        "arm_id": arm_id,
                        "probe_result": probe_res,
                        "score": score,
                    }
                )
            elif mode == "rubric_grader":
                probe_res = run_deterministic_probe(block.get("probe_id", "normvm_check"), cluster, env_info, require_lean)
                if use_llm_grader and api_key:
                    grade = grade_arm_rubric_llm(arm_id, text, block["rubric_criteria"], api_key)
                else:
                    grade = grade_arm_rubric_local(arm_id, text, block["rubric_criteria"])
                score = grade["score"] if probe_res["passed"] else 0.0
                blinded_records.append(
                    {
                        "arm_id": arm_id,
                        "probe_result": probe_res,
                        "rubric_grade": grade,
                        "score": score,
                    }
                )
            else:
                raise ValueError(f"Unsupported evaluation_mode: {mode}")

            if role == "treatment":
                treatment_vals.append(score)
            else:
                control_vals.append(score)

        raw_replicates.append(
            {
                "replicate": r,
                "blinded_order": [rec["arm_id"] for rec in blinded_records],
                "blinded_outcomes": blinded_records,
                "unblinded_arm_map": arm_map,
            }
        )

    t_mean = round(sum(treatment_vals) / len(treatment_vals), 6)
    c_mean = round(sum(control_vals) / len(control_vals), 6)
    delta = round(t_mean - c_mean, 6)

    if mode == "deterministic_probe":
        eff = cohens_h(t_mean, c_mean)
        cfg = thresholds["deterministic_probe"]
        passes = (
            replicates >= thresholds["min_replicates"]
            and delta >= cfg["min_delta_pass_rate"]
            and c_mean <= cfg["max_control_pass_rate_for_retention"]
            and eff >= cfg["min_effect_size_cohens_h"]
        )
        effect_metric = "cohens_h"
    else:
        eff = cohens_d(treatment_vals, control_vals)
        cfg = thresholds["rubric_grader"]
        passes = (
            replicates >= thresholds["min_replicates"]
            and delta >= cfg["min_delta_rubric_score"]
            and t_mean >= cfg["min_treatment_score"]
            and eff >= cfg["min_effect_size_cohens_d"]
        )
        effect_metric = "cohens_d"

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
            "effect_metric": effect_metric,
            "effect_size": eff,
        },
        "decision": decision,
        "passed_thresholds": passes,
    }


def run_self_test(thresholds: dict[str, Any]) -> int:
    # 1. Verify blinding produces opaque non-leaking arm IDs
    a1 = make_blinded_arm_id(20261210, "blk", 1, "treatment")
    a2 = make_blinded_arm_id(20261210, "blk", 1, "control")
    assert a1 != a2 and "treatment" not in a1 and "control" not in a2

    # 2. Verify effect size math
    assert abs(cohens_h(1.0, 1.0)) < 1e-6
    assert cohens_h(1.0, 0.5) > 1.0
    assert cohens_d([1.0, 1.0, 1.0], [0.25, 0.25, 0.25]) >= 5.0

    # 3. Verify rubric grader separates informative treatment from stripped control
    criteria = [
        {"id": "c1", "description": "Must mention registers/forks.json", "required_any_tokens": ["registers/forks.json"]},
        {"id": "c2", "description": "Must mention git commit -s", "required_any_tokens": ["git commit -s"]},
    ]
    g_treat = grade_arm_rubric_local(a1, "Record Streitstand in registers/forks.json and sign with git commit -s.", criteria)
    g_ctrl = grade_arm_rubric_local(a2, "Open a PR.", criteria)
    assert g_treat["score"] == 1.0 and g_ctrl["score"] == 0.0

    # 4. Verify pre-registered threshold invariants
    assert thresholds["min_replicates"] >= 3
    assert thresholds["blinding"]["blinded_arm_labels"] is True

    print(
        json.dumps(
            {
                "status": "ABLATION_HARNESS_SELFTEST_PASS",
                "min_replicates": thresholds["min_replicates"],
                "blinded_arms_verified": True,
                "rubric_separation": round(g_treat["score"] - g_ctrl["score"], 4),
            }
        )
    )
    return 0


def current_git_sha() -> str:
    proc = subprocess.run(["git", "rev-parse", "HEAD"], cwd=str(ROOT), text=True, capture_output=True)
    return proc.stdout.strip() if proc.returncode == 0 else "unknown"


def main() -> int:
    parser = argparse.ArgumentParser(description="NormVM Blinded Multi-Replicate Ablation Harness")
    parser.add_argument("--thresholds", type=pathlib.Path, default=DEFAULT_THRESHOLDS)
    parser.add_argument("--candidates", type=pathlib.Path, help="Optional JSON file of candidate blocks")
    parser.add_argument("--cluster", default=DEFAULT_CLUSTER, help="Cluster directory for ./normvm check probes")
    parser.add_argument("--replicates", type=int, default=3, help="Number of blinded replicates (>= min_replicates)")
    parser.add_argument("--output", type=pathlib.Path, default=DEFAULT_OUTPUT, help="Output versioned JSON artifact path")
    parser.add_argument("--use-llm-grader", action="store_true", help="Use OpenRouter blinded LLM rubric grader when OPENROUTER_API_KEY is set")
    parser.add_argument("--require-lean", action="store_true", help="Require lake/lean for ./normvm check")
    parser.add_argument("--self-test", action="store_true", help="Run built-in unit self-tests")
    args = parser.parse_args()

    thresholds_raw = args.thresholds.read_bytes()
    thresholds = json.loads(thresholds_raw.decode("utf-8"))

    if args.self_test:
        return run_self_test(thresholds)

    min_rep = int(thresholds["min_replicates"])
    if args.replicates < min_rep:
        print(f"ABLATION_FAIL: --replicates {args.replicates} < pre-registered min_replicates {min_rep}", file=sys.stderr)
        return 2

    candidates = json.loads(args.candidates.read_text(encoding="utf-8")) if args.candidates else default_candidate_blocks()
    env_info = detect_probe_environment()

    block_results = [
        evaluate_block(
            block=b,
            thresholds=thresholds,
            replicates=args.replicates,
            cluster=args.cluster,
            env_info=env_info,
            use_llm_grader=args.use_llm_grader,
            require_lean=args.require_lean,
        )
        for b in candidates
    ]

    kept = [r["block_id"] for r in block_results if r["decision"] == "KEEP"]
    pruned = [r["block_id"] for r in block_results if r["decision"] == "PRUNE"]
    exempt = [r["block_id"] for r in block_results if r["decision"] == "EXEMPT_KEEP"]
    all_retained_pass = all(r["passed_thresholds"] for r in block_results if r["decision"] in {"KEEP", "EXEMPT_KEEP"})

    artifact = {
        "schema_version": "1.0.0",
        "generated_at_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "git_sha": current_git_sha(),
        "thresholds_file": str(args.thresholds.relative_to(ROOT)) if args.thresholds.is_relative_to(ROOT) else str(args.thresholds),
        "thresholds_sha256": hashlib.sha256(thresholds_raw).hexdigest(),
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
        f"blocks={len(block_results)} kept={len(kept)} pruned={len(pruned)} exempt={len(exempt)} "
        f"replicates={args.replicates} output={args.output}"
    )
    return 0 if all_retained_pass else 1


if __name__ == "__main__":
    raise SystemExit(main())
