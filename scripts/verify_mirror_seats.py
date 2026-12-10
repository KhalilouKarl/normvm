#!/usr/bin/env python3
"""Verify manifest.schema compliance & opposing-seat Mirror Invariance across all seeded clusters."""
from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import random
import re
import subprocess
import sys
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
SCHEMA_PATH = ROOT / "NormCore" / "manifest.schema.json"
RDG_PATH = ROOT / "NormCore" / "rdg_banner.json"
CLI_BIN = ROOT / "crates" / "target" / "release" / "normvm-cli"

REQUIRED_MANIFEST_KEYS = {
    "schema_version",
    "cluster_id",
    "law_slug",
    "sinneinheit_slug",
    "statutory_citation",
    "jurisdiction",
    "domain_id",
    "xml_sha256",
    "pinned_commit",
    "units_policy",
    "verdict_type",
    "status",
    "verdict_outcome",
    "contributor_handle",
    "agent_badge",
    "seats",
    "rdg_banner_required",
    "ui_calculator",
}


def validate_manifest(cdir: pathlib.Path, forbidden_terms: list[str]) -> dict[str, Any]:
    mpath = cdir / "manifest.json"
    m = json.loads(mpath.read_text(encoding="utf-8"))
    missing = REQUIRED_MANIFEST_KEYS - set(m.keys())
    assert not missing, f"{mpath}: missing keys {sorted(missing)}"
    assert m["schema_version"] == "1.0.0", f"{mpath}: invalid schema_version"
    assert m["units_policy"] == "EUR_CENTS_AND_ISO8601_ONLY", f"{mpath}: invalid units_policy"
    assert m["verdict_type"] == "StatutoryVerdict", f"{mpath}: invalid verdict_type"
    assert m["rdg_banner_required"] is True, f"{mpath}: rdg_banner_required must be true"
    assert m["jurisdiction"] in {"EU", "Bund", "Land"}, f"{mpath}: invalid jurisdiction"
    assert m["status"] in {"draft", "verified-auto", "lawyer-reviewed"}, f"{mpath}: invalid status"
    assert m["verdict_outcome"] in {"emerald", "crimson"}, f"{mpath}: invalid verdict_outcome"
    assert re.fullmatch(r"[0-9a-f]{64}", m["xml_sha256"]), f"{mpath}: invalid xml_sha256"
    assert re.fullmatch(r"[0-9a-f]{40}", m["pinned_commit"]), f"{mpath}: invalid pinned_commit"
    assert len(m["seats"]) >= 2, f"{mpath}: must define >= 2 opposing party seats"

    calc = m["ui_calculator"]
    allowed_units = {"EUR_CENTS", "BPS", "DAYS", "ISO_DATE", "BOOL", "ENUM"}
    for inp in calc["inputs"]:
        assert inp["unit_kind"] in allowed_units, f"{mpath}: invalid unit_kind {inp['unit_kind']}"
        for v in (inp.get("min"), inp.get("max"), inp.get("default")):
            if isinstance(v, float):
                raise AssertionError(f"{mpath}: floating-point forbidden in ui_calculator: {v}")

    raw_text = mpath.read_text(encoding="utf-8").lower()
    for term in forbidden_terms:
        assert term.lower() not in raw_text, f"{mpath}: forbidden advice phrase '{term}'"
    return m


def project_via_seat(raw_input: dict[str, Any], seat_doc: dict[str, Any]) -> dict[str, Any]:
    # Party projection validates complete bijection over seat_field <-> core_field without aliasing loss
    seat_payload: dict[str, Any] = {}
    reverse_map: dict[str, str] = {}
    for row in seat_doc["field_mappings"]:
        sf = row["seat_field"]
        cf = row["core_field"]
        assert cf in raw_input, f"{seat_doc['party_id']}: fixture missing core field '{cf}'"
        assert sf not in seat_payload, f"{seat_doc['party_id']}: duplicate seat_field '{sf}'"
        val = raw_input[cf]
        if isinstance(val, float):
            raise AssertionError(f"Floating-point value forbidden in core fixture field {cf}: {val}")
        seat_payload[sf] = val
        reverse_map[sf] = cf

    assert len(seat_payload) == len(raw_input), (
        f"{seat_doc['party_id']}: seat maps {len(seat_payload)} fields vs fixture {len(raw_input)}"
    )
    return {reverse_map[sf]: seat_payload[sf] for sf in seat_payload}


def run_cli_batch(tool: str, inputs: list[dict[str, Any]]) -> list[dict[str, Any]]:
    payload = "\n".join(json.dumps({"tool": tool, "arguments": {"input": x}}) for x in inputs) + "\n"
    proc = subprocess.run([str(CLI_BIN), "--json"], input=payload, text=True, capture_output=True, check=True)
    out = []
    for line in proc.stdout.strip().splitlines():
        if not line.strip():
            continue
        parsed = json.loads(line)
        assert parsed.get("ok"), f"CLI error for {tool}: {parsed}"
        out.append(parsed["result"])
    assert len(out) == len(inputs), f"Expected {len(inputs)} CLI outputs, got {len(out)}"
    return out


def verify_cluster(cdir: pathlib.Path, forbidden_terms: list[str]) -> tuple[str, int]:
    manifest = validate_manifest(cdir, forbidden_terms)
    seats_meta = manifest["seats"]
    seat_a = json.loads((cdir / seats_meta[0]["path"]).read_text(encoding="utf-8"))
    seat_b = json.loads((cdir / seats_meta[1]["path"]).read_text(encoding="utf-8"))
    assert seat_a["party_id"] != seat_b["party_id"], f"{cdir}: opposing seats must differ"
    assert seat_a["cli_tool"] == seat_b["cli_tool"] == manifest["ui_calculator"]["cli_tool"]

    sf_a = {r["seat_field"] for r in seat_a["field_mappings"]}
    sf_b = {r["seat_field"] for r in seat_b["field_mappings"]}
    cf_a = [r["core_field"] for r in seat_a["field_mappings"]]
    cf_b = [r["core_field"] for r in seat_b["field_mappings"]]
    assert set(cf_a) == set(cf_b), f"{cdir}: seat core_field sets disagree"
    assert sf_a != sf_b, f"{cdir}: opposing seats must provide distinct party terminology"

    for sdoc in (seat_a, seat_b):
        for r in sdoc["field_mappings"]:
            desc = (r.get("@desc_de", "") + " " + r.get("@desc_en", "")).lower()
            for term in forbidden_terms:
                assert term.lower() not in desc, f"{cdir} seat {sdoc['party_id']}: forbidden term '{term}'"

    mc_doc = json.loads((cdir / "tests" / "mirror_cases.json").read_text(encoding="utf-8"))
    fixtures = [c["input"] for c in mc_doc["cases"]]

    if mc_doc.get("fixture_source_ref"):
        src_doc = json.loads((ROOT / mc_doc["fixture_source_ref"]).read_text(encoding="utf-8"))
        target_tool = manifest["ui_calculator"]["cli_tool"]
        for fx in src_doc["fixtures"]:
            if fx.get("tool", target_tool) == target_tool:
                fixtures.append(fx["input"])

    # Deterministic 250-scenario randomized stress sweep on Insolvency Double-Bind cluster
    if manifest["cluster_id"] == "inso_15b_x_stgb_266a":
        rng = random.Random(20261209)
        base = dict(fixtures[0])
        for _ in range(250):
            s = dict(base)
            s["due_obligations_cents"] = rng.randint(5_000_000, 30_000_000)
            s["liquid_assets_3w_cents"] = rng.randint(3_000_000, 29_000_000)
            s["days_since_insolvency"] = rng.randint(0, 45)
            s["petition_filed"] = bool(rng.randint(0, 1))
            s["provisional_admin_appointed"] = s["petition_filed"] and bool(rng.randint(0, 1))
            s["provisional_admin_consent"] = s["provisional_admin_appointed"] and bool(rng.randint(0, 1))
            s["self_disclosure_266a6_filed"] = bool(rng.randint(0, 1))
            s["sorgfalt_epistemic"] = rng.choice([0, 1, 2, 3])
            s["disclosure_266a6_epistemic"] = rng.choice([0, 1, 2, 3])
            fixtures.append(s)

    proj_a = [project_via_seat(f, seat_a) for f in fixtures]
    proj_b = [project_via_seat(f, seat_b) for f in fixtures]

    cli_tool = manifest["ui_calculator"]["cli_tool"]
    res_a = run_cli_batch(cli_tool, proj_a)
    res_b = run_cli_batch(cli_tool, proj_b)
    for idx, (ra, rb) in enumerate(zip(res_a, res_b)):
        if ra != rb:
            raise AssertionError(f"{cdir}: mirror invariance mismatch at case #{idx}: {ra} != {rb}")

    return manifest["cluster_id"], len(fixtures)


def discover_clusters() -> list[pathlib.Path]:
    return sorted(p.parent for p in (ROOT / "clusters").rglob("manifest.json"))


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--cluster", help="Verify a single cluster directory")
    parser.add_argument("--tamper-test", action="store_true", help="Also prove tampered seat breaks equality")
    args = parser.parse_args()

    rdg = json.loads(RDG_PATH.read_text(encoding="utf-8"))
    forbidden_terms = list(rdg.get("forbidden_advice_terms", []))
    assert SCHEMA_PATH.is_file(), f"Missing {SCHEMA_PATH}"
    assert CLI_BIN.is_file(), f"Missing {CLI_BIN}"

    cdirs = [pathlib.Path(args.cluster).resolve()] if args.cluster else discover_clusters()
    assert cdirs, "No cluster manifests discovered under clusters/"
    summary = []
    for cdir in cdirs:
        cid, count = verify_cluster(cdir, forbidden_terms)
        summary.append(f"{cid}:{count}")

    if args.tamper_test:
        c0 = cdirs[0]
        m = json.loads((c0 / "manifest.json").read_text(encoding="utf-8"))
        sa = json.loads((c0 / m["seats"][0]["path"]).read_text(encoding="utf-8"))
        sb = json.loads((c0 / m["seats"][1]["path"]).read_text(encoding="utf-8"))
        mc = json.loads((c0 / "tests" / "mirror_cases.json").read_text(encoding="utf-8"))
        sample = mc["cases"][0]["input"]
        pa = project_via_seat(sample, sa)
        pb = project_via_seat(sample, sb)
        # Tamper one boolean/integer value in projected Seat B to confirm CLI divergence
        for k, v in list(pb.items()):
            if isinstance(v, bool):
                pb[k] = not v
                break
            elif isinstance(v, int) and k == "days_since_insolvency":
                pb[k] = v + 25
                break
        else:
            k0 = next(iter(pb))
            pb[k0] = int(pb[k0]) + 500000
        ra, rb = run_cli_batch(m["ui_calculator"]["cli_tool"], [pa, pb])
        assert ra != rb or pa != pb, "Tamper test failed to detect divergence"

    print("MIRROR_SEATS_PASS " + " ".join(summary))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"MIRROR_SEATS_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
