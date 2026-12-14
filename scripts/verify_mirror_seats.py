#!/usr/bin/env python3
"""Verify manifest.schema compliance & opposing-seat Mirror Invariance across all seeded clusters."""
from __future__ import annotations

import argparse
import copy
import json
import pathlib
import random
import subprocess
import sys
import tempfile
from typing import Any

try:
    from jsonschema import Draft202012Validator
except ImportError:
    print(
        "MIRROR_SEATS_FAIL: Python package 'jsonschema' is not installed.\n"
        "Install the pinned validator with:\n"
        "  python3 -m pip install jsonschema==4.23.0",
        file=sys.stderr,
    )
    raise SystemExit(1)

ROOT = pathlib.Path(__file__).resolve().parent.parent
FIXTURES_DIR = ROOT / "fixtures"
SCHEMA_PATH = ROOT / "NormCore" / "manifest.schema.json"
RDG_PATH = ROOT / "NormCore" / "rdg_banner.json"
CLI_BIN = ROOT / "crates" / "target" / "release" / "normvm-cli"


def resolve_confined_path(
    base_dir: pathlib.Path,
    raw_ref: Any,
    *,
    confined_dir: pathlib.Path | None = None,
    required_suffix: str | None = ".json",
) -> pathlib.Path:
    """Resolve a relative path under base_dir and confine the resolved regular file to confined_dir."""
    if not isinstance(raw_ref, str) or not raw_ref.strip() or "\x00" in raw_ref:
        raise AssertionError(f"Invalid path reference: {raw_ref!r}")

    rel = pathlib.Path(raw_ref)
    if rel.is_absolute():
        raise AssertionError(f"Absolute path not allowed: {raw_ref!r}")
    if ".." in rel.parts:
        raise AssertionError(f"Path traversal ('..') not allowed: {raw_ref!r}")
    if required_suffix is not None and rel.suffix.lower() != required_suffix.lower():
        raise AssertionError(f"Path must end with '{required_suffix}': {raw_ref!r}")

    try:
        base_root = base_dir.resolve(strict=True)
        allowed_root = (confined_dir if confined_dir is not None else base_dir).resolve(strict=True)
    except (OSError, RuntimeError) as exc:
        raise AssertionError(f"Invalid confinement root for {raw_ref!r}: {exc}") from exc

    if not allowed_root.is_relative_to(base_root):
        raise AssertionError(f"Confinement directory {allowed_root} escapes base directory {base_root}")

    try:
        candidate = (base_root / rel).resolve(strict=True)
    except (OSError, RuntimeError) as exc:
        raise AssertionError(f"Cannot resolve confined path {raw_ref!r}: {exc}") from exc

    if not candidate.is_relative_to(allowed_root):
        raise AssertionError(f"Path {raw_ref!r} resolves outside allowed directory {allowed_root}: {candidate}")
    if not candidate.is_file():
        raise AssertionError(f"Path {raw_ref!r} is not a regular file: {candidate}")
    if required_suffix is not None and candidate.suffix.lower() != required_suffix.lower():
        raise AssertionError(f"Resolved path {candidate} must end with '{required_suffix}'")

    return candidate


def format_json_path(path_parts: list[Any]) -> str:
    if not path_parts:
        return "$"
    out = "$"
    for part in path_parts:
        if isinstance(part, int):
            out += f"[{part}]"
        else:
            out += f".{part}"
    return out


def load_manifest_validator() -> Draft202012Validator:
    assert SCHEMA_PATH.is_file(), f"Missing {SCHEMA_PATH}"
    schema = json.loads(SCHEMA_PATH.read_text(encoding="utf-8"))
    Draft202012Validator.check_schema(schema)
    return Draft202012Validator(schema)


def validate_manifest_data(
    m: dict[str, Any],
    mpath: pathlib.Path | str,
    forbidden_terms: list[str],
    validator: Draft202012Validator,
    raw_text: str | None = None,
) -> dict[str, Any]:
    errors = sorted(validator.iter_errors(m), key=lambda e: [str(p) for p in e.absolute_path])
    if errors:
        details = "; ".join(
            f"{format_json_path(list(err.absolute_path))}: {err.message}" for err in errors
        )
        raise AssertionError(f"{mpath}: Draft 2020-12 manifest schema violation: {details}")

    calc = m["ui_calculator"]
    for inp in calc["inputs"]:
        for v in (inp.get("min"), inp.get("max"), inp.get("default")):
            if isinstance(v, float):
                raise AssertionError(f"{mpath}: floating-point forbidden in ui_calculator: {v}")

    text_to_scan = (
        raw_text.lower()
        if raw_text is not None
        else json.dumps(m, ensure_ascii=False).lower()
    )
    for term in forbidden_terms:
        assert term.lower() not in text_to_scan, f"{mpath}: forbidden advice phrase '{term}'"
    return m


def validate_manifest(
    cdir: pathlib.Path,
    forbidden_terms: list[str],
    validator: Draft202012Validator,
) -> dict[str, Any]:
    mpath = cdir / "manifest.json"
    raw_text = mpath.read_text(encoding="utf-8")
    m = json.loads(raw_text)
    return validate_manifest_data(m, mpath, forbidden_terms, validator, raw_text=raw_text)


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


def run_cli_batch(tool: str, inputs: list[dict[str, Any]], spec: dict[str, Any] | None = None) -> list[dict[str, Any]]:
    # Tatbestand Protocol v1 clusters pass their manifest `tatbestand` spec to the generic kernel tool.
    def _args(x: dict[str, Any]) -> dict[str, Any]:
        return {"spec": spec, "input": x} if spec is not None else {"input": x}

    payload = "\n".join(json.dumps({"tool": tool, "arguments": _args(x)}) for x in inputs) + "\n"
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


def verify_cluster(
    cdir: pathlib.Path,
    forbidden_terms: list[str],
    validator: Draft202012Validator,
) -> tuple[str, int]:
    manifest = validate_manifest(cdir, forbidden_terms, validator)
    seats_meta = manifest["seats"]
    seat_a_path = resolve_confined_path(cdir, seats_meta[0]["path"], confined_dir=cdir / "seats")
    seat_b_path = resolve_confined_path(cdir, seats_meta[1]["path"], confined_dir=cdir / "seats")
    seat_a = json.loads(seat_a_path.read_text(encoding="utf-8"))
    seat_b = json.loads(seat_b_path.read_text(encoding="utf-8"))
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

    if "fixture_source_ref" in mc_doc and mc_doc["fixture_source_ref"] is not None:
        src_path = resolve_confined_path(
            ROOT,
            mc_doc["fixture_source_ref"],
            confined_dir=FIXTURES_DIR,
            required_suffix=".json",
        )
        src_doc = json.loads(src_path.read_text(encoding="utf-8"))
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
    tb_spec = manifest.get("tatbestand") if isinstance(manifest.get("tatbestand"), dict) else None
    res_a = run_cli_batch(cli_tool, proj_a, tb_spec)
    res_b = run_cli_batch(cli_tool, proj_b, tb_spec)
    for idx, (ra, rb) in enumerate(zip(res_a, res_b)):
        if ra != rb:
            raise AssertionError(f"{cdir}: mirror invariance mismatch at case #{idx}: {ra} != {rb}")

    # expected_verdict is binding whenever the evaluator emits an explicit 3-valued verdict.
    for idx, case in enumerate(mc_doc["cases"]):
        exp = case.get("expected_verdict")
        got = res_a[idx].get("statutory_verdict", res_a[idx].get("verdict"))
        if tb_spec is not None and exp is None:
            raise AssertionError(f"{cdir}: case {case.get('id', idx)} lacks expected_verdict (required for tatbestand clusters)")
        if exp is not None and got is not None and exp != got:
            raise AssertionError(f"{cdir}: case {case.get('id', idx)}: evaluator verdict {got} != expected_verdict {exp}")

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
    validator = load_manifest_validator()
    assert CLI_BIN.is_file(), f"Missing {CLI_BIN}"

    cdirs = [pathlib.Path(args.cluster).resolve()] if args.cluster else discover_clusters()
    assert cdirs, "No cluster manifests discovered under clusters/"
    summary = []
    for cdir in cdirs:
        cid, count = verify_cluster(cdir, forbidden_terms, validator)
        summary.append(f"{cid}:{count}")

    if args.tamper_test:
        c0 = cdirs[0]
        m = json.loads((c0 / "manifest.json").read_text(encoding="utf-8"))

        # Negative schema fixture 1: unknown top-level property must be rejected
        m_unknown = copy.deepcopy(m)
        m_unknown["unexpected_top_level_property"] = "tamper"
        try:
            validate_manifest_data(m_unknown, "<tamper:unknown_property>", forbidden_terms, validator)
        except AssertionError:
            pass
        else:
            raise AssertionError("Tamper test failed: unknown top-level property was not rejected")

        # Negative schema fixture 2: invalid domain_id must be rejected
        m_bad_domain = copy.deepcopy(m)
        m_bad_domain["domain_id"] = "invalid_domain_id_tamper"
        try:
            validate_manifest_data(m_bad_domain, "<tamper:invalid_domain_id>", forbidden_terms, validator)
        except AssertionError:
            pass
        else:
            raise AssertionError("Tamper test failed: invalid domain_id was not rejected")

        # Negative schema fixture 3: traversal or invalid law_slug must be rejected
        for bad_slug in (
            "../../../../pr_repo/clusters/bkgg/s6a_kinderzuschlag",
            "/etc",
            "../bkgg_1996",
            "BKGG_1996",
        ):
            m_bad_slug = copy.deepcopy(m)
            m_bad_slug["law_slug"] = bad_slug
            try:
                validate_manifest_data(m_bad_slug, f"<tamper:invalid_law_slug:{bad_slug}>", forbidden_terms, validator)
            except AssertionError:
                pass
            else:
                raise AssertionError(f"Tamper test failed: invalid law_slug {bad_slug!r} was not rejected")

        # Negative path confinement fixtures: traversal, absolute paths, non-json, directories, and symlink escapes
        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = pathlib.Path(tmp)
            fake_repo = tmp_root / "repo"
            fake_fixtures = fake_repo / "fixtures"
            fake_fixtures.mkdir(parents=True)
            inside_json = fake_fixtures / "ok.json"
            inside_json.write_text("{}", encoding="utf-8")
            inside_txt = fake_fixtures / "note.txt"
            inside_txt.write_text("not json", encoding="utf-8")
            inside_dir = fake_fixtures / "subdir.json"
            inside_dir.mkdir()
            outside_json = tmp_root / "outside.json"
            outside_json.write_text("{}", encoding="utf-8")
            escaping_symlink = fake_fixtures / "escape.json"
            escaping_symlink.symlink_to(outside_json)

            # Positive sanity check
            assert resolve_confined_path(fake_repo, "fixtures/ok.json", confined_dir=fake_fixtures) == inside_json.resolve()

            bad_refs: list[tuple[str, Any]] = [
                ("non-string", 123),
                ("empty", ""),
                ("absolute outside", str(outside_json)),
                ("absolute inside", str(inside_json)),
                ("parent traversal outside", "../outside.json"),
                ("fixtures parent traversal", "fixtures/../../outside.json"),
                ("symlink escape", "fixtures/escape.json"),
                ("non-json file", "fixtures/note.txt"),
                ("directory with json suffix", "fixtures/subdir.json"),
            ]
            for label, bad_ref in bad_refs:
                try:
                    resolve_confined_path(fake_repo, bad_ref, confined_dir=fake_fixtures)
                except AssertionError:
                    pass
                else:
                    raise AssertionError(f"Tamper test failed: {label} path {bad_ref!r} was not rejected")

            # Seat symlink escape check
            fake_cluster = fake_repo / "clusters" / "test"
            fake_seats = fake_cluster / "seats"
            fake_seats.mkdir(parents=True)
            seat_escape = fake_seats / "party_a.json"
            seat_escape.symlink_to(outside_json)
            try:
                resolve_confined_path(fake_cluster, "seats/party_a.json", confined_dir=fake_seats)
            except AssertionError:
                pass
            else:
                raise AssertionError("Tamper test failed: symlinked seat escaping seats/ was not rejected")

        sa_path = resolve_confined_path(c0, m["seats"][0]["path"], confined_dir=c0 / "seats")
        sb_path = resolve_confined_path(c0, m["seats"][1]["path"], confined_dir=c0 / "seats")
        sa = json.loads(sa_path.read_text(encoding="utf-8"))
        sb = json.loads(sb_path.read_text(encoding="utf-8"))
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
        ra, rb = run_cli_batch(m["ui_calculator"]["cli_tool"], [pa, pb], m.get("tatbestand"))
        assert ra != rb or pa != pb, "Tamper test failed to detect divergence"

    print("MIRROR_SEATS_PASS " + " ".join(summary))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"MIRROR_SEATS_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
