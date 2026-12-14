#!/usr/bin/env python3
"""Safely strip verified non-batch interstitial skip_norms from Wave 1/2 packs.

Only removes `skip_norms` on temporary/checked pack copies when ALL strict
completeness invariants hold:
  1. wave in (1, 2)
  2. skip_norms is a non-empty list
  3. batch_id exists in site/federal/batches.json with non-empty norm_ids
  4. every required batch norm_id is already formalized in norms[]
  5. zero skip_norms norm_ids overlap required batch norm_ids

If any required batch norm is missing or skipped, the pack is left untouched so
Gate 13 continues to fail closed.
"""
from __future__ import annotations

import argparse
import json
import pathlib
import tempfile
from typing import Any


def load_batches_map(batches_path: pathlib.Path) -> dict[str, dict[str, Any]]:
    doc = json.loads(batches_path.read_text(encoding="utf-8"))
    out: dict[str, dict[str, Any]] = {}
    for b in doc.get("batches") or []:
        bid = b.get("batch_id")
        if bid:
            out[str(bid)] = b
    return out


def strip_pack_file(pack_path: pathlib.Path, batches_map: dict[str, dict[str, Any]]) -> dict[str, Any]:
    try:
        doc = json.loads(pack_path.read_text(encoding="utf-8"))
    except Exception:
        return {"stripped": False, "count": 0, "batch_id": None}
    if not isinstance(doc, dict):
        return {"stripped": False, "count": 0, "batch_id": None}

    bid = str(doc.get("batch_id") or "")
    bmeta = batches_map.get(bid)
    if not bmeta:
        return {"stripped": False, "count": 0, "batch_id": bid}

    wave = doc.get("wave")
    if wave is None:
        wave = bmeta.get("wave")
    if wave not in (1, 2):
        return {"stripped": False, "count": 0, "batch_id": bid}

    skips = doc.get("skip_norms")
    if not isinstance(skips, list) or len(skips) == 0:
        return {"stripped": False, "count": 0, "batch_id": bid}

    req_nids = {str(x) for x in (bmeta.get("norm_ids") or []) if x}
    if not req_nids:
        return {"stripped": False, "count": 0, "batch_id": bid}

    got_nids = {str(n.get("norm_id", "")) for n in (doc.get("norms") or []) if isinstance(n, dict)}
    if not (req_nids <= got_nids):
        return {"stripped": False, "count": 0, "batch_id": bid}

    skip_nids = {str(s.get("norm_id", "")) for s in skips if isinstance(s, dict)}
    if not skip_nids.isdisjoint(req_nids):
        return {"stripped": False, "count": 0, "batch_id": bid}

    n_stripped = len(doc.pop("skip_norms"))
    pack_path.write_text(json.dumps(doc, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return {"stripped": True, "count": n_stripped, "batch_id": bid}


def self_test() -> int:
    with tempfile.TemporaryDirectory() as tmp:
        root = pathlib.Path(tmp)
        batches_path = root / "batches.json"
        batches_path.write_text(
            json.dumps({
                "batches": [
                    {"batch_id": "b1", "wave": 1, "norm_ids": ["s1", "s2"]},
                    {"batch_id": "b3", "wave": 3, "norm_ids": ["s1"]},
                ]
            }),
            encoding="utf-8",
        )
        batches_map = load_batches_map(batches_path)

        # Case 1: Wave 1 with all req_nids present + interstitial non-batch skip -> stripped
        p1 = root / "p1.pack.json"
        p1.write_text(
            json.dumps({
                "batch_id": "b1",
                "wave": 1,
                "norms": [{"norm_id": "s1"}, {"norm_id": "s2"}],
                "skip_norms": [{"norm_id": "s99", "note": "interstitial non-batch"}],
            }),
            encoding="utf-8",
        )
        r1 = strip_pack_file(p1, batches_map)
        d1 = json.loads(p1.read_text(encoding="utf-8"))
        assert r1["stripped"] is True and r1["count"] == 1 and "skip_norms" not in d1, (r1, d1)

        # Case 2: Wave 1 where a required norm_id is in skip_norms -> NOT modified
        p2 = root / "p2.pack.json"
        raw2 = json.dumps({
            "batch_id": "b1",
            "wave": 1,
            "norms": [{"norm_id": "s1"}],
            "skip_norms": [{"norm_id": "s2", "note": "required norm illegally skipped"}],
        })
        p2.write_text(raw2, encoding="utf-8")
        r2 = strip_pack_file(p2, batches_map)
        assert r2["stripped"] is False and p2.read_text(encoding="utf-8") == raw2, r2

        # Case 3: Wave 3 pack with skip_norms -> NOT modified
        p3 = root / "p3.pack.json"
        raw3 = json.dumps({
            "batch_id": "b3",
            "wave": 3,
            "norms": [{"norm_id": "s1"}],
            "skip_norms": [{"norm_id": "s88", "note": "repealed non-rule section in wave 3"}],
        })
        p3.write_text(raw3, encoding="utf-8")
        r3 = strip_pack_file(p3, batches_map)
        assert r3["stripped"] is False and p3.read_text(encoding="utf-8") == raw3, r3

    print("STRIP_INTERSTITIAL_SELFTEST_PASS")
    return 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--batches", type=pathlib.Path, help="Path to site/federal/batches.json")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("packs", nargs="*", type=pathlib.Path)
    args = ap.parse_args(argv)

    if args.self_test:
        return self_test()
    if not args.batches:
        ap.error("--batches is required unless --self-test is set")
    if not args.batches.is_file():
        return 0

    batches_map = load_batches_map(args.batches)
    for pp in args.packs:
        if not pp.is_file():
            continue
        res = strip_pack_file(pp, batches_map)
        if res["stripped"]:
            print(f"STRIPPED_VERIFIED_INTERSTITIAL_SKIPS {pp} batch_id={res['batch_id']} stripped={res['count']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
