#!/usr/bin/env python3
"""Deterministic generator and drift checker for NormVM bounty briefs and onboarding contracts.

Reads `bounties/BOUNTY_PACKS.json` and:
  - Generates minimal data-only `site/b/<id>/agent.txt` briefs pointing to `AGENTS.md`.
  - Syncs individual `bounties/<id>/BOUNTY_PACK.json` files and `site/queue.json`.
  - In `--check` mode, verifies zero contract drift across `bounties/BOUNTY_PACKS.json`,
    `bounties/*/BOUNTY_PACK.json`, `site/b/*/agent.txt`, `site/queue.json`, `site/join.txt`,
    and `site/de/join.txt`, verifies RDG/StBerG/§ 203 StGB notices, and checks XML slice
    resolvability.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import re
import sys
from typing import Any

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
SCRIPTS_DIR = REPO_ROOT / "scripts"
if str(SCRIPTS_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPTS_DIR))

import lint_rdg_stberg  # noqa: E402

BOUNTY_PACKS_PATH = REPO_ROOT / "bounties" / "BOUNTY_PACKS.json"
BOUNTIES_DIR = REPO_ROOT / "bounties"
SITE_B_DIR = REPO_ROOT / "site" / "b"
QUEUE_PATH = REPO_ROOT / "site" / "queue.json"
JOIN_PATHS = (
    REPO_ROOT / "site" / "join.txt",
    REPO_ROOT / "site" / "de" / "join.txt",
)
AGENT_BRIEF_PATH = REPO_ROOT / "site" / "agent.txt"
XML_ROOT = REPO_ROOT / "data" / "statutes_full" / "items"
FEDERAL_LAWS_DIR = REPO_ROOT / "site" / "federal" / "laws"

REPO_URL = "https://github.com/KhalilouKarl/normvm"
AGENTS_CONTRACT_URL = f"{REPO_URL}/blob/main/AGENTS.md"
PAGES_BASE_URL = "https://khaliloukarl.github.io/normvm"

SHA256_RE = re.compile(r"^[0-9a-f]{64}$")

FORBIDDEN_CONTRACT_PATTERNS: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("core.rs", re.compile(r"\bcore\.rs\b")),
    ("tests/mirror_tests.rs", re.compile(r"tests/mirror_tests\.rs")),
    ("*.norm.md", re.compile(r"\*\.norm\.md")),
    ("#![no_std]", re.compile(r"#!\[no_std\]")),
    ("core.lean", re.compile(r"\bcore\.lean\b")),
    ("export.lean", re.compile(r"\bexport\.lean\b")),
    ("literate.norm.md", re.compile(r"\bliterate\.norm\.md\b")),
    ("tests/mirror_cases.json", re.compile(r"tests/mirror_cases\.json")),
    ("./normvm task", re.compile(r"\./normvm\s+task\b")),
    ("./normvm next", re.compile(r"\./normvm\s+next\b(?!-batch)")),
    ("./normvm check clusters/", re.compile(r"\./normvm\s+check\s+clusters/")),
)

REQUIRED_BATCH_CONTRACT_TOKENS: tuple[str, ...] = (
    "AGENTS.md",
    "packs/<law>/<batch_id>.pack.json",
    "site/agent.txt",
    "site/federal/batches.json",
    "./normvm check --lite",
)


def render_agent_brief(entry: dict[str, Any]) -> str:
    bounty_id = str(entry["bounty_id"])
    law_slug = str(entry["law_slug"])
    jurabk = str(entry["jurabk"])
    sinneinheit = str(entry["sinneinheit"])
    jurisdiction = str(entry["jurisdiction"])
    domain_id = str(entry["domain_id"])
    good_first = "true" if entry.get("good_first_agent_task") else "false"
    status = str(entry.get("claim_status", "open"))
    xml_rel_path = str(entry["xml_rel_path"])
    xml_sha256 = str(entry["xml_sha256"])
    byte_start = int(entry["byte_start"])
    byte_end = int(entry["byte_end"])
    verbatim_xml_slice = str(entry["verbatim_xml_slice"])
    deps = entry.get("dependencies_merged") or []
    deps_str = ", ".join(str(d) for d in deps) if deps else "none"

    lines = [
        f"# NormVM Batch-Pack Pointer — {jurabk} · {sinneinheit}",
        f"bounty_id: {bounty_id}",
        f"law_slug: {law_slug} | jurisdiction: {jurisdiction} | domain_id: {domain_id} | status: {status} | good_first: {good_first}",
        f"xml_rel_path: {xml_rel_path}",
        f"xml_sha256: {xml_sha256}",
        f"byte_range: {byte_start}..{byte_end} | dependencies_merged: {deps_str}",
        f"pack_metadata: bounties/{bounty_id}/BOUNTY_PACK.json",
        f"batch_queue: site/federal/batches.json ({PAGES_BASE_URL}/federal/batches.json)",
        f"agent_brief: site/agent.txt ({PAGES_BASE_URL}/agent.txt) | contract: AGENTS.md ({AGENTS_CONTRACT_URL})",
        "deliverable: packs/<law>/<batch_id>.pack.json | verify: ./normvm check --lite packs/<law>/<batch_id>.pack.json",
        "",
        "## Verbatim Official Statutory Text (§ 5 UrhG)",
        verbatim_xml_slice,
        "",
        "## Mandatory Legal Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB)",
        "NormVM is an open-source symbolic verification research artifact. Outputs provide no individualized",
        "legal or tax advice (keine Rechtsberatung, keine Steuerberatung) and create no privileged counsel relation under § 203 StGB.",
        "",
    ]
    return "\n".join(lines)


def render_queue_json(bounties: list[dict[str, Any]]) -> str:
    ranked = sorted(
        bounties,
        key=lambda b: (
            bool(b.get("good_first_agent_task")),
            int(b.get("active_norms_count", 0)),
            str(b["bounty_id"]),
        ),
        reverse=True,
    )
    items: list[dict[str, Any]] = []
    for idx, entry in enumerate(ranked, start=1):
        bounty_id = str(entry["bounty_id"])
        agent_url = f"{PAGES_BASE_URL}/b/{bounty_id}/agent.txt"
        items.append(
            {
                "rank": idx,
                "bounty_id": bounty_id,
                "jurabk": entry["jurabk"],
                "law_slug": entry["law_slug"],
                "sinneinheit": entry["sinneinheit"],
                "jurisdiction": entry["jurisdiction"],
                "domain_id": entry["domain_id"],
                "good_first_agent_task": bool(entry.get("good_first_agent_task")),
                "active_norms_count": int(entry.get("active_norms_count", 0)),
                "target_dir": entry["target_dir"],
                "xml_sha256": entry["xml_sha256"],
                "byte_start": int(entry["byte_start"]),
                "byte_end": int(entry["byte_end"]),
                "agent_url": agent_url,
                "one_line_prompt_en": f"Read {agent_url} and follow it.",
                "one_line_prompt_de": f"Lies {agent_url} und führe die Schritte aus.",
                "points_estimate": 175,
                "status": entry.get("claim_status", "open"),
            }
        )

    open_count = sum(1 for it in items if it["status"] == "open")
    payload = {
        "schema_version": "1.0.0",
        "protocol_version": "normvm.pack.v2",
        "backward_compatible_with": ["normvm.pack.v1"],
        "priority_mission": "federal_foundation_top200_first",
        "agent_lessons_url": f"{PAGES_BASE_URL}/federal/agent_lessons.json",
        "license": "EUPL-1.2 (Code) / CC-BY-4.0 (Data & Showcase)",
        "total_open": open_count,
        "join_url": f"{PAGES_BASE_URL}/join.txt",
        "agent_url": f"{PAGES_BASE_URL}/agent.txt",
        "batches_url": f"{PAGES_BASE_URL}/federal/batches.json",
        "repository": REPO_URL,
        "verification_command": "./normvm check --lite packs/<law>/<batch_id>.pack.json",
        "full_corpus_queues": {
            "recommended_command": "./normvm claim",
            "federal_batches_url": f"{PAGES_BASE_URL}/federal/batches.json",
            "federal_index_url": f"{PAGES_BASE_URL}/federal/index.json",
            "laender_batches_url": f"{PAGES_BASE_URL}/laender/batches.json",
            "laender_index_url": f"{PAGES_BASE_URL}/laender/index.json",
            "coverage_policy": "100% of active norms across Waves 1-4 (Bund + active Länder); the 25 items below are featured showcase bounties.",
        },
        "items": items,
    }
    return json.dumps(payload, indent=2, ensure_ascii=False) + "\n"


def render_bounty_pack_json(entry: dict[str, Any]) -> str:
    return json.dumps(entry, indent=2, ensure_ascii=False) + "\n"


def _find_forbidden_patterns(text: str) -> list[str]:
    hits: list[str] = []
    for label, rx in FORBIDDEN_CONTRACT_PATTERNS:
        if rx.search(text):
            hits.append(label)
    return hits


def _validate_xml_reference(
    entry: dict[str, Any],
    *,
    allow_missing_local_xml: bool = False,
) -> tuple[list[str], str]:
    errors: list[str] = []
    bid = str(entry.get("bounty_id", "<unknown>"))
    law_slug = str(entry.get("law_slug", ""))
    xml_rel_path = str(entry.get("xml_rel_path", ""))
    xml_sha256 = str(entry.get("xml_sha256", ""))
    byte_start = int(entry.get("byte_start", -1))
    byte_end = int(entry.get("byte_end", -1))
    verbatim = str(entry.get("verbatim_xml_slice", ""))

    if not law_slug:
        errors.append(f"{bid}: missing law_slug")
    if not xml_rel_path:
        errors.append(f"{bid}: missing xml_rel_path")
    if not SHA256_RE.match(xml_sha256):
        errors.append(f"{bid}: invalid xml_sha256 '{xml_sha256}'")
    if byte_start < 0 or byte_end <= byte_start:
        errors.append(f"{bid}: invalid byte range {byte_start}..{byte_end}")

    verbatim_bytes = verbatim.encode("utf-8")
    if len(verbatim_bytes) != byte_end - byte_start:
        errors.append(
            f"{bid}: verbatim_xml_slice UTF-8 byte length {len(verbatim_bytes)} != {byte_end - byte_start}"
        )

    xml_path = REPO_ROOT / xml_rel_path if xml_rel_path else None
    if xml_path and xml_path.is_file():
        raw = xml_path.read_bytes()
        actual_sha = hashlib.sha256(raw).hexdigest()
        if actual_sha != xml_sha256:
            errors.append(f"{bid}: full XML sha256 mismatch {actual_sha} != {xml_sha256}")
            return errors, "failed"
        if raw[byte_start:byte_end] != verbatim_bytes:
            errors.append(f"{bid}: full XML byte slice {byte_start}..{byte_end} does not match verbatim_xml_slice")
            return errors, "failed"
        return errors, "failed" if errors else "local_xml"

    if not xml_rel_path:
        return errors, "failed"

    xml_parent = pathlib.Path(xml_rel_path).parent.name
    xml_name = pathlib.Path(xml_rel_path).name
    if not xml_parent:
        errors.append(f"{bid}: xml_rel_path '{xml_rel_path}' has no parent law directory")
        return errors, "failed"

    law_meta_path = FEDERAL_LAWS_DIR / f"{law_slug}.json"
    if not law_meta_path.is_file():
        law_meta_path = FEDERAL_LAWS_DIR / f"{xml_parent}.json"

    if law_meta_path.is_file():
        try:
            law_meta = json.loads(law_meta_path.read_text(encoding="utf-8"))
        except json.JSONDecodeError as exc:
            errors.append(f"{bid}: invalid pinned corpus metadata {law_meta_path.relative_to(REPO_ROOT)}: {exc}")
            return errors, "failed"

        pinned_slug = str(law_meta.get("law_slug", ""))
        pinned_xml = law_meta.get("xml") or {}
        pinned_sha = str(pinned_xml.get("sha256", ""))
        pinned_rel = str(pinned_xml.get("rel_path", ""))
        expected_rel = f"{xml_parent}/{xml_name}"
        pinned_bytes = pinned_xml.get("bytes")

        if pinned_slug not in {law_slug, xml_parent}:
            errors.append(
                f"{bid}: pinned corpus law_slug '{pinned_slug}' does not match '{law_slug}' or '{xml_parent}'"
            )
        if pinned_sha != xml_sha256:
            errors.append(
                f"{bid}: pinned corpus sha256 mismatch {pinned_sha} != {xml_sha256} ({law_meta_path.relative_to(REPO_ROOT)})"
            )
        if pinned_rel != expected_rel:
            errors.append(
                f"{bid}: pinned corpus rel_path mismatch '{pinned_rel}' != '{expected_rel}' ({law_meta_path.relative_to(REPO_ROOT)})"
            )
        if pinned_bytes is not None and byte_end > int(pinned_bytes):
            errors.append(
                f"{bid}: byte_end {byte_end} exceeds pinned XML size {pinned_bytes} ({law_meta_path.relative_to(REPO_ROOT)})"
            )
        return errors, "failed" if errors else "pinned_corpus"

    if allow_missing_local_xml:
        return errors, "failed" if errors else "unverified_fallback"

    errors.append(
        f"{bid}: local XML '{xml_rel_path}' missing and no pinned corpus metadata found at "
        f"site/federal/laws/{law_slug}.json (or site/federal/laws/{xml_parent}.json); "
        f"pass --allow-missing-local-xml to permit unverified fallback"
    )
    return errors, "failed"


def load_bounty_packs() -> tuple[dict[str, Any], list[dict[str, Any]]]:
    data = json.loads(BOUNTY_PACKS_PATH.read_text(encoding="utf-8"))
    bounties = data.get("bounties", [])
    if not isinstance(bounties, list) or not bounties:
        raise ValueError("bounties/BOUNTY_PACKS.json must contain a non-empty 'bounties' list")
    return data, bounties


def run_sync() -> int:
    _, bounties = load_bounty_packs()
    for entry in bounties:
        bounty_id = str(entry["bounty_id"])
        brief_path = SITE_B_DIR / bounty_id / "agent.txt"
        brief_path.parent.mkdir(parents=True, exist_ok=True)
        brief_path.write_text(render_agent_brief(entry), encoding="utf-8")

        pack_path = BOUNTIES_DIR / bounty_id / "BOUNTY_PACK.json"
        pack_path.parent.mkdir(parents=True, exist_ok=True)
        pack_path.write_text(render_bounty_pack_json(entry), encoding="utf-8")

    QUEUE_PATH.write_text(render_queue_json(bounties), encoding="utf-8")
    print(f"BOUNTY_BRIEFS_SYNC_OK briefs={len(bounties)} queue={QUEUE_PATH.relative_to(REPO_ROOT)}")
    return 0


def run_check(*, allow_missing_local_xml: bool = False) -> int:
    errors: list[str] = []
    data, bounties = load_bounty_packs()

    if int(data.get("total_bounties", -1)) != len(bounties):
        errors.append(
            f"bounties/BOUNTY_PACKS.json: total_bounties={data.get('total_bounties')} != {len(bounties)}"
        )
    good_first_live = sum(1 for b in bounties if b.get("good_first_agent_task"))
    if int(data.get("good_first_count", -1)) != good_first_live:
        errors.append(
            f"bounties/BOUNTY_PACKS.json: good_first_count={data.get('good_first_count')} != {good_first_live}"
        )

    packs_raw = BOUNTY_PACKS_PATH.read_text(encoding="utf-8")
    for hit in _find_forbidden_patterns(packs_raw):
        errors.append(f"bounties/BOUNTY_PACKS.json: forbidden stale pattern '{hit}'")

    seen_ids: set[str] = set()
    xml_counts = {"local_xml": 0, "pinned_corpus": 0, "unverified_fallback": 0, "failed": 0}
    for entry in bounties:
        bounty_id = str(entry["bounty_id"])
        if bounty_id in seen_ids:
            errors.append(f"bounties/BOUNTY_PACKS.json: duplicate bounty_id '{bounty_id}'")
        seen_ids.add(bounty_id)

        xml_errs, xml_mode = _validate_xml_reference(
            entry, allow_missing_local_xml=allow_missing_local_xml
        )
        errors.extend(xml_errs)
        xml_counts[xml_mode] += 1

        prompt = str(entry.get("agent_prompt_3line", ""))
        if re.search(r"\bRust\b", prompt):
            errors.append(f"bounties/BOUNTY_PACKS.json ({bounty_id}): agent_prompt_3line mentions Rust inside clusters/")

        # Check individual BOUNTY_PACK.json
        pack_path = BOUNTIES_DIR / bounty_id / "BOUNTY_PACK.json"
        expected_pack = render_bounty_pack_json(entry)
        if not pack_path.is_file():
            errors.append(f"missing {pack_path.relative_to(REPO_ROOT)}")
        elif pack_path.read_text(encoding="utf-8") != expected_pack:
            errors.append(f"stale {pack_path.relative_to(REPO_ROOT)} (run python3 scripts/sync_bounty_briefs.py)")

        # Check generated site/b/<id>/agent.txt
        brief_path = SITE_B_DIR / bounty_id / "agent.txt"
        expected_brief = render_agent_brief(entry)
        if not brief_path.is_file():
            errors.append(f"missing {brief_path.relative_to(REPO_ROOT)}")
        else:
            actual_brief = brief_path.read_text(encoding="utf-8")
            if actual_brief != expected_brief:
                errors.append(f"stale {brief_path.relative_to(REPO_ROOT)} (run python3 scripts/sync_bounty_briefs.py)")
            for hit in _find_forbidden_patterns(actual_brief):
                errors.append(f"{brief_path.relative_to(REPO_ROOT)}: forbidden stale pattern '{hit}'")
            for token in REQUIRED_BATCH_CONTRACT_TOKENS:
                if token not in actual_brief:
                    errors.append(f"{brief_path.relative_to(REPO_ROOT)}: missing required batch-pack token '{token}'")
            rdg_findings = lint_rdg_stberg.lint_text(actual_brief, brief_path.suffix)
            if rdg_findings:
                errors.append(
                    f"{brief_path.relative_to(REPO_ROOT)}: RDG/StBerG lint violations: {[f['code'] for f in rdg_findings]}"
                )

    # Detect orphan site/b/<id>/agent.txt or bounties/<id>/BOUNTY_PACK.json
    if SITE_B_DIR.is_dir():
        for child in sorted(SITE_B_DIR.iterdir()):
            if child.is_dir() and child.name not in seen_ids:
                errors.append(f"orphan brief directory {child.relative_to(REPO_ROOT)}")
    if BOUNTIES_DIR.is_dir():
        for child in sorted(BOUNTIES_DIR.iterdir()):
            if child.is_dir() and child.name not in seen_ids:
                errors.append(f"orphan bounty pack directory {child.relative_to(REPO_ROOT)}")

    # Check site/queue.json
    expected_queue = render_queue_json(bounties)
    if not QUEUE_PATH.is_file():
        errors.append(f"missing {QUEUE_PATH.relative_to(REPO_ROOT)}")
    elif QUEUE_PATH.read_text(encoding="utf-8") != expected_queue:
        errors.append(f"stale {QUEUE_PATH.relative_to(REPO_ROOT)} (run python3 scripts/sync_bounty_briefs.py)")

    # Check site/join.txt and site/de/join.txt
    for join_path in JOIN_PATHS:
        rel = join_path.relative_to(REPO_ROOT)
        if not join_path.is_file():
            errors.append(f"missing {rel}")
            continue
        text = join_path.read_text(encoding="utf-8")
        for hit in _find_forbidden_patterns(text):
            errors.append(f"{rel}: forbidden stale pattern '{hit}'")
        for token in REQUIRED_BATCH_CONTRACT_TOKENS:
            if token not in text:
                errors.append(f"{rel}: missing required batch-pack token '{token}'")
        rdg_findings = lint_rdg_stberg.lint_text(text, join_path.suffix)
        if rdg_findings:
            errors.append(f"{rel}: RDG/StBerG lint violations: {[f['code'] for f in rdg_findings]}")

    # Check primary agent brief site/agent.txt
    agent_rel = AGENT_BRIEF_PATH.relative_to(REPO_ROOT)
    if not AGENT_BRIEF_PATH.is_file():
        errors.append(f"missing {agent_rel}")
    else:
        agent_text = AGENT_BRIEF_PATH.read_text(encoding="utf-8")
        for hit in _find_forbidden_patterns(agent_text):
            errors.append(f"{agent_rel}: forbidden stale pattern '{hit}'")
        rdg_findings = lint_rdg_stberg.lint_text(agent_text, AGENT_BRIEF_PATH.suffix)
        if rdg_findings:
            errors.append(
                f"{agent_rel}: RDG/StBerG lint violations: {[f['code'] for f in rdg_findings]}"
            )

    if errors:
        print("BOUNTY_BRIEFS_CHECK_FAIL:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        print(
            f"XML verification summary: local_verified={xml_counts['local_xml']} "
            f"pinned_corpus_verified={xml_counts['pinned_corpus']} "
            f"unverified_fallback={xml_counts['unverified_fallback']} "
            f"failed={xml_counts['failed']}",
            file=sys.stderr,
        )
        return 1

    print(
        f"BOUNTY_BRIEFS_CHECK_PASS briefs={len(bounties)} packs={len(bounties)} "
        f"join_files={len(JOIN_PATHS)} agent_brief={agent_rel} queue={QUEUE_PATH.relative_to(REPO_ROOT)} "
        f"xml_local_verified={xml_counts['local_xml']} "
        f"xml_pinned_corpus_verified={xml_counts['pinned_corpus']} "
        f"xml_unverified_fallback={xml_counts['unverified_fallback']}"
    )
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Sync or check NormVM minimal bounty briefs, queue.json, and join.txt contracts."
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Verify briefs, packs, queue.json, and join.txt match bounties/BOUNTY_PACKS.json with zero drift.",
    )
    parser.add_argument(
        "--allow-missing-local-xml",
        action="store_true",
        help="Allow missing local XML files when no pinned site/federal/laws/<law>.json fallback exists.",
    )
    args = parser.parse_args()
    return run_check(allow_missing_local_xml=args.allow_missing_local_xml) if args.check else run_sync()


if __name__ == "__main__":
    raise SystemExit(main())
