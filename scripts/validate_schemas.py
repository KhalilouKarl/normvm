#!/usr/bin/env python3
"""Validate all cluster manifests and bounty packs against NormCore Draft 2020-12 JSON Schemas."""
from __future__ import annotations

import json
import pathlib
import sys
from typing import Any

try:
    from jsonschema import Draft202012Validator
except ImportError:
    print(
        "SCHEMA_VALIDATION_FAIL: Python package 'jsonschema' is not installed.\n"
        "Install the pinned validator with:\n"
        "  python3 -m pip install jsonschema==4.23.0",
        file=sys.stderr,
    )
    raise SystemExit(1)

ROOT = pathlib.Path(__file__).resolve().parent.parent
MANIFEST_SCHEMA_PATH = ROOT / "NormCore" / "manifest.schema.json"
BOUNTY_SCHEMA_PATH = ROOT / "NormCore" / "bounty_pack.schema.json"
PACK_SCHEMA_PATH = ROOT / "NormCore" / "pack.schema.json"
AGENT_LESSONS_SCHEMA_PATH = ROOT / "NormCore" / "agent_lessons.schema.json"
LAENDER_CORPUS_PINS_SCHEMA_PATH = ROOT / "NormCore" / "laender_corpus_pins.schema.json"
LAENDER_INDEX_SCHEMA_PATH = ROOT / "NormCore" / "laender_index.schema.json"
LAENDER_BATCHES_SCHEMA_PATH = ROOT / "NormCore" / "laender_batches.schema.json"
FEDERAL_INDEX_SCHEMA_PATH = ROOT / "NormCore" / "federal_index.schema.json"
FEDERAL_BATCHES_SCHEMA_PATH = ROOT / "NormCore" / "federal_batches.schema.json"
FEDERAL_THROUGHPUT_SCHEMA_PATH = ROOT / "NormCore" / "federal_throughput.schema.json"
REPAIR_QUEUE_SCHEMA_PATH = ROOT / "NormCore" / "repair_queue.schema.json"
SITE_QUEUE_SCHEMA_PATH = ROOT / "NormCore" / "site_queue.schema.json"


def format_path(path_parts: Any) -> str:
    if not path_parts:
        return "$"
    out = "$"
    for part in path_parts:
        if isinstance(part, int):
            out += f"[{part}]"
        else:
            out += f".{part}"
    return out


def load_validator(schema_path: pathlib.Path) -> Draft202012Validator:
    if not schema_path.is_file():
        raise FileNotFoundError(f"Missing schema file: {schema_path}")
    schema = json.loads(schema_path.read_text(encoding="utf-8"))
    Draft202012Validator.check_schema(schema)
    return Draft202012Validator(schema)


def validate_glob(
    schema_path: pathlib.Path,
    pattern: str,
    label: str,
    allow_empty: bool = False,
) -> int:
    validator = load_validator(schema_path)
    files = sorted(ROOT.glob(pattern))
    if not files:
        if allow_empty:
            return 0
        raise AssertionError(f"No {label} files matched pattern '{pattern}'")

    failures: list[str] = []
    for path in files:
        rel = path.relative_to(ROOT).as_posix()
        try:
            doc = json.loads(path.read_text(encoding="utf-8"))
        except json.JSONDecodeError as exc:
            failures.append(f"{rel}: invalid JSON: {exc}")
            continue

        errors = sorted(validator.iter_errors(doc), key=lambda e: [str(p) for p in e.absolute_path])
        for err in errors:
            failures.append(f"{rel} at {format_path(list(err.absolute_path))}: {err.message}")

    if failures:
        raise AssertionError(
            f"{label} Draft 2020-12 schema validation failed ({len(failures)} error(s)):\n  "
            + "\n  ".join(failures)
        )
    return len(files)


def main() -> int:
    manifest_count = validate_glob(
        MANIFEST_SCHEMA_PATH,
        "clusters/*/*/manifest.json",
        "cluster manifest",
    )
    bounty_count = validate_glob(
        BOUNTY_SCHEMA_PATH,
        "bounties/*/BOUNTY_PACK.json",
        "bounty pack",
    )
    pack_count = validate_glob(
        PACK_SCHEMA_PATH,
        "packs/*/*.pack.json",
        "statute pack",
        allow_empty=True,
    )
    agent_lessons_count = validate_glob(
        AGENT_LESSONS_SCHEMA_PATH,
        "site/federal/agent_lessons.json",
        "agent lessons telemetry",
    )
    laender_pins_count = validate_glob(
        LAENDER_CORPUS_PINS_SCHEMA_PATH,
        "data/laender_corpus_pins.json",
        "laender corpus pins",
    )
    laender_index_count = validate_glob(
        LAENDER_INDEX_SCHEMA_PATH,
        "site/laender/index.json",
        "laender index",
    )
    laender_batches_count = validate_glob(
        LAENDER_BATCHES_SCHEMA_PATH,
        "site/laender/batches.json",
        "laender batches",
    )
    federal_index_count = validate_glob(
        FEDERAL_INDEX_SCHEMA_PATH,
        "site/federal/index.json",
        "federal index",
    )
    federal_batches_count = validate_glob(
        FEDERAL_BATCHES_SCHEMA_PATH,
        "site/federal/batches.json",
        "federal batches",
    )
    federal_throughput_count = validate_glob(
        FEDERAL_THROUGHPUT_SCHEMA_PATH,
        "site/federal/throughput.json",
        "federal throughput",
    )
    repair_queue_count = validate_glob(
        REPAIR_QUEUE_SCHEMA_PATH,
        "site/federal/repair_queue.json",
        "federal repair queue",
    )
    site_queue_count = validate_glob(
        SITE_QUEUE_SCHEMA_PATH,
        "site/queue.json",
        "site queue",
    )
    print(
        "SCHEMA_VALIDATION_PASS "
        f"manifests={manifest_count} "
        f"bounties={bounty_count} "
        f"packs={pack_count} "
        f"agent_lessons={agent_lessons_count} "
        f"laender_corpus_pins={laender_pins_count} "
        f"laender_index={laender_index_count} "
        f"laender_batches={laender_batches_count} "
        f"federal_index={federal_index_count} "
        f"federal_batches={federal_batches_count} "
        f"federal_throughput={federal_throughput_count} "
        f"repair_queue={repair_queue_count} "
        f"site_queue={site_queue_count}"
    )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"SCHEMA_VALIDATION_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
