#!/usr/bin/env python3
"""Verify registers/forks.json integrity, XML SHA-256 pins, and Minimax corner divergence."""
from __future__ import annotations

import hashlib
import json
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
FORKS_PATH = ROOT / "registers" / "forks.json"
XML_ROOT = ROOT / "data" / "statutes_full" / "items"
CLI_BIN = ROOT / "crates" / "target" / "release" / "normvm-cli"
LAW_SLUG_RE = re.compile(r"^[a-z0-9_]+$")


def resolve_confined_xml_dir(items_root: pathlib.Path, slug: str) -> tuple[pathlib.Path, pathlib.Path]:
    """Validate law_slug allowlist and confine XML directory strictly inside items_root."""
    if not isinstance(slug, str) or not LAW_SLUG_RE.fullmatch(slug):
        raise ValueError(f"Invalid law_slug {slug!r}: must match ^[a-z0-9_]+$")
    resolved_root = items_root.resolve()
    xml_dir = (resolved_root / slug).resolve()
    if not xml_dir.is_relative_to(resolved_root) or xml_dir == resolved_root:
        raise ValueError(f"XML directory escapes official items root for law_slug {slug!r}: {xml_dir}")
    return resolved_root, xml_dir


def main() -> int:
    data = json.loads(FORKS_PATH.read_text(encoding="utf-8"))
    clusters = data.get("clusters", {})
    forks = data.get("forks", [])
    if len(forks) < 10:
        raise AssertionError(f"Expected >= 10 registered forks, got {len(forks)}")

    bits_by_cluster: dict[str, set[int]] = {}
    seen_ids: set[str] = set()
    for fk in forks:
        fid = fk["fork_id"]
        assert fid not in seen_ids, f"Duplicate fork_id: {fid}"
        seen_ids.add(fid)
        cref = fk["cluster_ref"]
        assert cref in clusters, f"{fid}: unknown cluster_ref {cref}"
        k = int(clusters[cref]["k"])
        bit = int(fk["bit_index"])
        assert 0 <= bit < k, f"{fid}: bit_index {bit} outside 0..{k-1}"
        bits_by_cluster.setdefault(cref, set()).add(bit)

        for field in ("bit_name", "bridge_ref", "minimax_parameter"):
            assert fk.get(field), f"{fid}: missing {field}"
        for reading_key in ("reading_true", "reading_false"):
            rd = fk.get(reading_key, {})
            for sub in ("label", "authority", "effect"):
                assert rd.get(sub), f"{fid}.{reading_key}: missing {sub}"

        for slug, exp_sha in fk.get("xml_sha256", {}).items():
            resolved_root, xml_dir = resolve_confined_xml_dir(XML_ROOT, slug)
            if xml_dir.is_dir():
                xmls = sorted(xml_dir.glob("*.xml"))
                for xml_file in xmls:
                    if not xml_file.resolve().is_relative_to(resolved_root):
                        raise ValueError(f"{fid}: XML file escapes official items root for {slug!r}: {xml_file}")
                assert len(xmls) == 1, f"{fid}: expected 1 XML for {slug}, found {len(xmls)}"
                got_sha = hashlib.sha256(xmls[0].resolve().read_bytes()).hexdigest()
                assert got_sha == exp_sha, f"{fid}: {slug} sha mismatch {got_sha} != {exp_sha}"

    for cref, cfg in clusters.items():
        expected = set(range(int(cfg["k"])))
        got = bits_by_cluster.get(cref, set())
        assert got == expected, f"{cref}: expected bits {sorted(expected)}, got {sorted(got)}"
        assert 2 ** int(cfg["k"]) == int(cfg["world_count"]), f"{cref}: world_count mismatch"

    if not CLI_BIN.is_file():
        raise FileNotFoundError(f"Missing CLI binary: {CLI_BIN}")

    c1_fix = json.loads((ROOT / "fixtures" / "cluster_1.json").read_text(encoding="utf-8"))["fixtures"][0]
    c2_fixs = json.loads((ROOT / "fixtures" / "cluster_2.json").read_text(encoding="utf-8"))["fixtures"]
    c2_ten = next(x for x in c2_fixs if x["id"] == "C2-10")

    reqs = (
        json.dumps({"tool": "eval_director_insolvency_2026", "arguments": {"input": c1_fix["input"]}})
        + "\n"
        + json.dumps({"tool": "eval_corporate_deal_2026", "arguments": {"input": c2_ten["input"]}})
        + "\n"
    )
    proc = subprocess.run([str(CLI_BIN), "--json"], input=reqs, text=True, capture_output=True, check=True)
    lines = [json.loads(line) for line in proc.stdout.strip().splitlines() if line.strip()]
    assert len(lines) == 2 and all(x.get("ok") for x in lines), f"CLI eval failed: {proc.stdout}"

    r1 = lines[0]["result"]
    r2 = lines[1]["result"]
    assert r1["safe_corners_sv_count"] == 8 and r1["double_bind_corners_count"] == 24, (
        f"Unexpected C1-01 Minimax divergence: {r1}"
    )
    assert r2["safe_corners_count"] == 16 and r2["deal_valid_corners_count"] == 16, (
        f"Unexpected C2-10 Minimax divergence: {r2}"
    )
    print(
        f"FORKS_REGISTER_PASS forks={len(forks)} clusters={len(clusters)} "
        f"c1_01_safe={r1['safe_corners_sv_count']}/32 c2_10_safe={r2['safe_corners_count']}/32"
    )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"FORKS_REGISTER_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
