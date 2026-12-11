#!/usr/bin/env python3
"""Toolchain-free structural gate for one cluster (used by `./normvm check --lite <dir>`)."""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
from verify_mirror_seats import load_manifest_validator, validate_manifest  # noqa: E402


def main(cdir: pathlib.Path) -> int:
    rdg = json.loads((ROOT / "NormCore/rdg_banner.json").read_text(encoding="utf-8"))
    m = validate_manifest(cdir, list(rdg.get("forbidden_advice_terms", [])), load_manifest_validator())
    tb = m.get("tatbestand")
    if tb:
        ids = [e["id"] for e in tb["elements"]]
        assert [i["name"] for i in m["ui_calculator"]["inputs"]] == ids, \
            "ui_calculator.inputs names must equal tatbestand element ids (same order)"
        for s in m["seats"]:
            seat = json.loads((cdir / s["path"]).read_text(encoding="utf-8"))
            assert seat["cli_tool"] == "eval_tatbestand_v1", f"seat {s['party_id']}: cli_tool must be eval_tatbestand_v1"
            assert sorted(r["core_field"] for r in seat["field_mappings"]) == sorted(ids), \
                f"seat {s['party_id']}: core_fields must equal element ids"
        cases = json.loads((cdir / "tests/mirror_cases.json").read_text(encoding="utf-8"))["cases"]
        assert {c.get("expected_verdict") for c in cases} >= {"Holds", "Negated", "Silent"}, \
            "mirror_cases needs at least one Holds, one Negated and one Silent case"
        for c in cases:
            assert sorted(c["input"]) == sorted(ids), f"case {c.get('id')}: input keys must equal element ids"
    print(f"LITE_STRUCTURE_PASS {m['cluster_id']} protocol={'tatbestand.v1' if tb else 'legacy'}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main(pathlib.Path(sys.argv[1]).resolve()))
    except Exception as exc:
        print(f"LITE_STRUCTURE_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
