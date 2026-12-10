#!/usr/bin/env python3
"""Verify public progress_atlas artifacts against live Lean, cluster, and bounty sources."""
from __future__ import annotations

import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
ATLAS_JSON = ROOT / "site" / "data" / "progress_atlas.json"
ATLAS_JS = ROOT / "site" / "data" / "progress_atlas.js"
BOUNTIES_JSON = ROOT / "bounties" / "BOUNTY_PACKS.json"
FORKS_JSON = ROOT / "registers" / "forks.json"
LEAN_THM_RX = re.compile(r"^(?:theorem|lemma)\s+", re.M)


def main() -> int:
    atlas = json.loads(ATLAS_JSON.read_text(encoding="utf-8"))
    atlas_js = ATLAS_JS.read_text(encoding="utf-8")
    prefix = "window.NORMVM_PROGRESS_ATLAS = "
    assert atlas_js.startswith(prefix), "progress_atlas.js prefix mismatch"
    atlas_js_payload = atlas_js[len(prefix):].strip()
    if atlas_js_payload.endswith(";"):
        atlas_js_payload = atlas_js_payload[:-1].strip()
    atlas_from_js = json.loads(atlas_js_payload)
    assert atlas_from_js == atlas, "progress_atlas.js is out of sync with progress_atlas.json"

    bounties = json.loads(BOUNTIES_JSON.read_text(encoding="utf-8"))
    forks_data = json.loads(FORKS_JSON.read_text(encoding="utf-8"))
    manifests = sorted(ROOT.glob("clusters/*/*/manifest.json"))

    domains = atlas.get("domains", [])
    assert len(domains) == 9, f"Expected 9 federal domains, got {len(domains)}"
    tot_stat = sum(int(d["statutes_total"]) for d in domains)
    tot_norms = sum(int(d["active_norms"]) for d in domains)
    assert tot_stat == 6153, f"Domain statute sum {tot_stat} != 6153"
    assert tot_norms == 102333, f"Domain active norm sum {tot_norms} != 102333"

    pyr = atlas.get("pyramid", {})
    eu = pyr.get("level_0_eu", {})
    bund = pyr.get("level_1_bund", {})
    laender = pyr.get("level_2_laender", {})

    lean_files = list((ROOT / "lean" / "NormVM").rglob("*.lean")) + list((ROOT / "clusters").rglob("*.lean"))
    live_theorems = sum(len(LEAN_THM_RX.findall(p.read_text(encoding="utf-8"))) for p in lean_files)
    assert int(bund["lean_public_theorems"]) == live_theorems, (
        f"Atlas theorems {bund['lean_public_theorems']} != live scanned {live_theorems}"
    )

    eu_insts = eu.get("instruments", [])
    assert len(eu_insts) == 6, "Expected 6 tracked EU instruments"
    eu_live_verified = sum(1 for x in eu_insts if x.get("status") == "verified")
    assert int(eu.get("verified", -1)) == eu_live_verified and 5 <= eu_live_verified <= 6, (
        f"EU verified mismatch: verified={eu.get('verified')} live={eu_live_verified}"
    )
    for inst in eu_insts:
        for field in ("title_de", "citation_de", "agent_prompt_3line_de"):
            val = inst.get(field)
            assert isinstance(val, str) and val.strip(), (
                f"EU instrument {inst.get('id')} missing non-empty {field}"
            )

    states = laender.get("states", [])
    assert len(states) == 16, "Expected 16 Bundeslaender states"
    for st in states:
        val = st.get("agent_prompt_3line_de")
        assert isinstance(val, str) and val.strip(), (
            f"State {st.get('state_code')} missing non-empty agent_prompt_3line_de"
        )

    bounty_items = atlas.get("bounties", {}).get("items", [])
    assert int(atlas["bounties"]["total"]) == len(bounty_items) == len(bounties.get("bounties", [])) == 25, (
        "Expected 25 bounties"
    )
    bounty_by_id = {}
    for b in bounty_items:
        bid = b.get("bounty_id")
        for field in ("sinneinheit_de", "agent_prompt_3line_de"):
            val = b.get(field)
            assert isinstance(val, str) and val.strip(), (
                f"Bounty {bid} in bounties.items missing non-empty {field}"
            )
        bounty_by_id[bid] = b

    for dom in domains:
        for db in dom.get("bounties", []):
            bid = db.get("bounty_id")
            for field in ("sinneinheit_de", "agent_prompt_3line_de"):
                val = db.get(field)
                assert isinstance(val, str) and val.strip(), (
                    f"Domain {dom.get('id')} bounty {bid} missing non-empty {field}"
                )
                if bid in bounty_by_id:
                    assert val == bounty_by_id[bid][field], (
                        f"Domain {dom.get('id')} bounty {bid} {field} out of sync with bounties.items"
                    )

    assert len(manifests) >= 3, f"Expected >= 3 seeded clusters, found {len(manifests)}"
    assert len(forks_data.get("forks", [])) >= 10, "Expected >= 10 Streitstand forks"

    print(
        f"PUBLIC_PROGRESS_ATLAS_VERIFY_PASS bund={bund['statutes_verified']}/{tot_stat} "
        f"norms={bund['norms_proved']}/{tot_norms} theorems={live_theorems} "
        f"eu={eu['verified']}/{eu['total']} laender={laender['laws_verified']}/{laender['laws_total']} "
        f"clusters={len(manifests)} bounties={len(bounties['bounties'])} "
        f"de_bounties={len(bounty_items)}/25 de_eu={len(eu_insts)}/6 de_states={len(states)}/16"
    )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"PUBLIC_PROGRESS_ATLAS_VERIFY_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
