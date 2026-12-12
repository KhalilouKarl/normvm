#!/usr/bin/env python3
"""Prune verified unread fields and split browser forensics data into lazy-loaded chunks.

Reads canonical JSON telemetry artifacts (site/data/showcase_data.json and
site/data/forensics_v2.json) without modifying them, and emits:
  - site/data/showcase_data.js  (minimal above-the-fold bootstrap payload)
  - site/data/statutes_6153.js  (unified 6,153-statute catalog shared by atlas & forensics)
  - site/data/progress_atlas.js (pruned browser atlas omitting statutes_catalog, fuzz_summary, domain_id, waves)
  - site/data/forensics_core.js (Acts I-VI core forensics + deferred showcase tables)
  - site/data/forensics_graph.js (compact_6153.edges + paragraph_jenga; rows moved to statutes_6153.js)
  - site/data/forensics_dna.js  (dna_barcodes with monsters[1:] pruned)
"""
from __future__ import annotations

import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "site" / "data"

ATLAS_PRUNE_KEYS = frozenset({"statutes_catalog", "fuzz_summary", "domain_id", "waves"})


def dump_compact(obj: object) -> str:
    return json.dumps(obj, ensure_ascii=False, separators=(",", ":"))


def prune_atlas_for_browser(obj: object) -> object:
    """Recursively omit unused browser fields from canonical progress_atlas.json."""
    if isinstance(obj, dict):
        return {
            k: prune_atlas_for_browser(v)
            for k, v in obj.items()
            if k not in ATLAS_PRUNE_KEYS
        }
    if isinstance(obj, list):
        return [prune_atlas_for_browser(item) for item in obj]
    return obj


def build_chunks() -> dict[str, int]:
    showcase_raw = json.loads((DATA_DIR / "showcase_data.json").read_text(encoding="utf-8"))
    forensics_raw = json.loads((DATA_DIR / "forensics_v2.json").read_text(encoding="utf-8"))

    atlas_path = DATA_DIR / "progress_atlas.json"
    atlas_raw = json.loads(atlas_path.read_text(encoding="utf-8")) if atlas_path.is_file() else {}
    atlas_bund = atlas_raw.get("pyramid", {}).get("level_1_bund", {})
    feed_top12 = [
        {
            "ts_utc": ev.get("ts_utc", ""),
            "slug": ev.get("slug", ""),
            "jurabk": ev.get("jurabk", ""),
            "domain_id": ev.get("domain_id", ""),
            "sections_count": ev.get("sections_count", 0),
            "kind": ev.get("kind", "verified_core"),
            "note_en": ev.get("note_en", ""),
            "note_de": ev.get("note_de", ""),
        }
        for ev in atlas_raw.get("verification_feed", [])[:12]
    ]

    # 1. Pruned showcase_data.js (minimal above-the-fold bootstrap)
    # Removes: schema_version, morphisms_total, remainder, shockwave, tidbits, switcher,
    # unused corpus metadata, unused lean.files, unused holidays_2026 flags.
    # Defers below-the-fold statutes (pruned), traps, contrast -> forensics_core.js,
    # and paragraph_jenga -> forensics_graph.js.
    showcase_boot = {
        "corpus": {
            "abstention_pct": showcase_raw["corpus"]["abstention_pct"],
        },
        "lean": {
            "public_statements": showcase_raw["lean"]["public_statements"],
            "total_loc": showcase_raw["lean"]["total_loc"],
        },
        "holidays_2026": [
            {
                "code": h["code"],
                "mask_fronleichnam": h["mask_fronleichnam"],
                "mask_buss_bettag": h["mask_buss_bettag"],
            }
            for h in showcase_raw["holidays_2026"]
        ],
        "totals_summary": forensics_raw["totals"],
        "progress_summary": forensics_raw["progress_ledger"]["summary"],
        "atlas_synced_utc": atlas_raw.get("generated_utc", ""),
        "verified_core_count": atlas_bund.get("statutes_verified", forensics_raw["progress_ledger"]["summary"]["verified_statutes"]),
        "ir_draft_quarantined_count": atlas_bund.get("ir_draft_quarantined_count", 0),
        "latest_verifications": feed_top12,
    }

    # Deferred showcase_data fields merged into window.NORMVM_DATA when forensics_core loads
    showcase_deferred_core = {
        "statutes": [
            {"slug": s["slug"], "jurabk": s["jurabk"], "title": s["title"]}
            for s in showcase_raw["statutes"]
        ],
        "traps": showcase_raw["traps"],
        "contrast": showcase_raw["contrast"],
    }

    # Deferred showcase_data field merged into window.NORMVM_DATA when forensics_graph loads
    showcase_deferred_graph = {
        "paragraph_jenga": showcase_raw["paragraph_jenga"],
    }

    # 2. Pruned forensics_core.js
    # Removes: generated_utc, corpus_pin, karlsruhe_cemetery, grest_note, rabbit_holes,
    # stealth_inflation, cpi_note, erbstg_curve, readability_beeswarm, bundestag_prs.
    # Keeps decade_series intact (avg_words_per_sentence, exception_per_10k, cites_per_10k).
    gg_ring = dict(forensics_raw["grundgesetz_ring"])
    gg_ring["articles"] = [
        {k: v for k, v in art.items() if k not in ("last_mod_year", "bverfge")}
        for art in gg_ring["articles"]
    ]

    era_scorecard = [
        {k: v for k, v in row.items() if k != "sonstige"}
        for row in forensics_raw["era_scorecard"]
    ]

    laender_keep = {
        "code",
        "name",
        "holiday_count",
        "grest_bps",
        "grest_500k_eur",
        "fronleichnam",
        "buss_bettag",
        "statute",
    }
    laender_matrix = [
        {k: v for k, v in row.items() if k in laender_keep}
        for row in forensics_raw["laender_matrix"]
    ]

    waterfall_curves = {
        curve_key: [
            {k: v for k, v in pt.items() if k not in ("s0_cents", "vsop_cents")}
            for pt in pts
        ]
        for curve_key, pts in forensics_raw["waterfall_curves"].items()
    }

    forensics_core = {
        "totals": forensics_raw["totals"],
        "progress_ledger": forensics_raw["progress_ledger"],
        "era_scorecard": era_scorecard,
        "grundgesetz_ring": gg_ring,
        "decade_series": forensics_raw["decade_series"],
        "laender_matrix": laender_matrix,
        "zombie_sunsets": forensics_raw["zombie_sunsets"],
        "dangling_findings": forensics_raw["dangling_findings"],
        "dm_residues": forensics_raw["dm_residues"],
        "definitional_cycles": forensics_raw["definitional_cycles"],
        "ghost_cemetery": forensics_raw["ghost_cemetery"],
        "transfer_mountains": forensics_raw["transfer_mountains"],
        "waterfall_curves": waterfall_curves,
        "phrase_index": forensics_raw["phrase_index"],
        "legal_definitions": forensics_raw["legal_definitions"],
        "hardest_sentence": forensics_raw["hardest_sentence"],
    }

    # 3. Unified 6,153-statute catalog (site/data/statutes_6153.js)
    # Preserves compact_6153.rows order so compact_6153.edges indices remain valid.
    # 12 columns:
    #   [0:slug, 1:jurabk, 2:active_norms, 3:depth, 4:year, 5:in_deg,
    #    6:words, 7:wstf, 8:dom_idx, 9:form, 10:proved, 11:st]
    raw_c6153 = forensics_raw["compact_6153"]
    atlas_cat_by_slug = {r[0]: r for r in atlas_raw.get("statutes_catalog", [])}
    statutes_6153_rows = []
    for r in raw_c6153["rows"]:
        ar = atlas_cat_by_slug.get(r[0])
        if ar is None:
            raise KeyError(f"Statute {r[0]!r} missing from progress_atlas.json statutes_catalog")
        statutes_6153_rows.append([
            r[0], r[1], r[2], r[3], r[4], r[6], r[8], r[10],
            ar[2], ar[4], ar[5], ar[6],
        ])

    # 4. Pruned forensics_graph.js (edges + paragraph_jenga only; rows live in statutes_6153.js)
    forensics_graph = {
        "compact_6153": {
            "edges": raw_c6153["edges"],
        }
    }

    # 5. Pruned progress_atlas.js (omits statutes_catalog, fuzz_summary, domain_id, waves)
    pruned_atlas = prune_atlas_for_browser(atlas_raw)

    # 6. Pruned forensics_dna.js
    # Prunes dna_barcodes[*].monsters[1:] (keeping at most monsters[:1]).
    dna_barcodes = {}
    for slug, entry in forensics_raw["dna_barcodes"].items():
        pruned_entry = dict(entry)
        if "monsters" in pruned_entry and isinstance(pruned_entry["monsters"], list):
            pruned_entry["monsters"] = pruned_entry["monsters"][:1]
        dna_barcodes[slug] = pruned_entry
    forensics_dna = {
        "dna_barcodes": dna_barcodes,
    }

    outputs = {
        "showcase_data.js": (
            f"window.NORMVM_DATA=Object.assign(window.NORMVM_DATA||{{}},{dump_compact(showcase_boot)});\n"
        ),
        "statutes_6153.js": (
            f"window.NORMVM_STATUTES_6153={dump_compact(statutes_6153_rows)};\n"
        ),
        "progress_atlas.js": (
            f"window.NORMVM_PROGRESS_ATLAS = {dump_compact(pruned_atlas)};\n"
        ),
        "forensics_core.js": (
            f"window.NORMVM_FORENSICS=Object.assign(window.NORMVM_FORENSICS||{{}},{dump_compact(forensics_core)});\n"
            f"window.NORMVM_DATA=Object.assign(window.NORMVM_DATA||{{}},{dump_compact(showcase_deferred_core)});\n"
        ),
        "forensics_graph.js": (
            f"window.NORMVM_FORENSICS=Object.assign(window.NORMVM_FORENSICS||{{}},{dump_compact(forensics_graph)});\n"
            f"window.NORMVM_DATA=Object.assign(window.NORMVM_DATA||{{}},{dump_compact(showcase_deferred_graph)});\n"
        ),
        "forensics_dna.js": (
            f"window.NORMVM_FORENSICS=Object.assign(window.NORMVM_FORENSICS||{{}},{dump_compact(forensics_dna)});\n"
        ),
    }

    sizes: dict[str, int] = {}
    for fname, content in outputs.items():
        path = DATA_DIR / fname
        path.write_text(content, encoding="utf-8")
        sizes[fname] = path.stat().st_size
    return sizes


def main() -> int:
    sizes = build_chunks()
    print("Generated pruned/split browser data chunks:")
    for fname, sz in sizes.items():
        print(f"  site/data/{fname:20s} {sz:10,d} B  ({sz / 1024:7.2f} KB)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
