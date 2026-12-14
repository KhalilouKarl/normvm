#!/usr/bin/env python3
"""Prune verified unread fields and split browser forensics & atlas data into lazy-loaded chunks.

Reads canonical JSON telemetry artifacts (site/data/showcase_data.json,
site/data/forensics_v2.json, and site/data/progress_atlas.json) without modifying them,
and emits:
  - site/data/showcase_data.js              (minimal above-the-fold bootstrap payload)
  - site/data/progress_atlas_core.{en,de}.js (Article I atlas + unified 12-col 6,153 catalog)
  - site/data/progress_atlas_ir.{en,de}.js   (quarantined IR drafts, fuzz_summary stripped)
  - site/data/progress_atlas_timeline.{en,de}.js (verification_feed + timeline_series)
  - site/data/forensics_progress.{en,de}.js  (Article I totals, progress_ledger, deferred statutes)
  - site/data/forensics_defects.js           (Article II defect explorer + deferred traps)
  - site/data/forensics_cliffs.js            (Article III transfer_mountains + waterfall_curves)
  - site/data/forensics_corpus.js            (Article V era_scorecard, gg_ring, laender, phrase, defs)
  - site/data/forensics_jenga.js             (Article V paragraph_jenga + remapped compact_6153.edges)
  - site/data/forensics_dna.js               (Article V dna_barcodes + hardest_sentence)
  - site/data/forensics_contrast.js          (Article VI architectural contrast)
"""
from __future__ import annotations

import gzip
import json
import pathlib
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "site" / "data"


def dump_compact(obj: object) -> str:
    return json.dumps(obj, ensure_ascii=False, separators=(",", ":"))


def strip_locale(obj: Any, lang: str) -> Any:
    """Recursively strip opposite-language keys from dicts.

    For lang == 'en', strips keys ending with '_de' or equal to 'de'.
    For lang == 'de', strips keys ending with '_en' or equal to 'en'.
    """
    drop_suffix = "_de" if lang == "en" else "_en"
    drop_exact = "de" if lang == "en" else "en"
    if isinstance(obj, dict):
        return {
            k: strip_locale(v, lang)
            for k, v in obj.items()
            if k != drop_exact and not k.endswith(drop_suffix)
        }
    if isinstance(obj, list):
        return [strip_locale(v, lang) for v in obj]
    return obj


def build_unified_catalog_and_edges(
    atlas_raw: dict[str, Any],
    forensics_raw: dict[str, Any],
) -> tuple[list[list[Any]], list[list[Any]]]:
    """Unify progress_atlas.statutes_catalog and compact_6153.rows into a 12-column array.

    Columns:
      [0:slug, 1:jurabk, 2:domIdx, 3:active_norms, 4:form, 5:proved,
       6:st, 7:year, 8:in_deg, 9:depth, 10:words, 11:wstf]

    Uses statutes_catalog as the canonical source for row order and jurabk labels,
    and remaps compact_6153.edges to the unified catalog row indices.
    """
    raw_c6153 = forensics_raw["compact_6153"]
    c6153_rows = raw_c6153["rows"]
    c6153_by_slug = {r[0]: r for r in c6153_rows}

    atlas_catalog = atlas_raw.get("statutes_catalog", [])
    unified_catalog: list[list[Any]] = []
    new_idx_by_slug: dict[str, int] = {}

    for idx, row in enumerate(atlas_catalog):
        slug = row[0]
        c_row = c6153_by_slug.get(slug)
        depth = c_row[3] if c_row else "D0"
        words = c_row[8] if c_row else 0
        wstf = c_row[10] if c_row else 0
        unified_catalog.append([
            row[0],  # 0: slug
            row[1],  # 1: jurabk (canonical from statutes_catalog)
            row[2],  # 2: domIdx
            row[3],  # 3: active_norms
            row[4],  # 4: form
            row[5],  # 5: proved
            row[6],  # 6: st
            row[7],  # 7: year
            row[8],  # 8: in_deg
            depth,   # 9: depth
            words,   # 10: words
            wstf,    # 11: wstf
        ])
        new_idx_by_slug[slug] = idx

    old_idx_to_new_idx = {
        old_i: new_idx_by_slug[r[0]]
        for old_i, r in enumerate(c6153_rows)
        if r[0] in new_idx_by_slug
    }

    remapped_edges: list[list[Any]] = []
    for edge in raw_c6153["edges"]:
        src, tgt = edge[0], edge[1]
        if src in old_idx_to_new_idx and tgt in old_idx_to_new_idx:
            remapped_edges.append([old_idx_to_new_idx[src], old_idx_to_new_idx[tgt], *edge[2:]])

    return unified_catalog, remapped_edges


def build_chunks() -> dict[str, tuple[int, int]]:
    showcase_raw = json.loads((DATA_DIR / "showcase_data.json").read_text(encoding="utf-8"))
    forensics_raw = json.loads((DATA_DIR / "forensics_v2.json").read_text(encoding="utf-8"))

    atlas_path = DATA_DIR / "progress_atlas.json"
    atlas_raw = json.loads(atlas_path.read_text(encoding="utf-8")) if atlas_path.is_file() else {}
    atlas_bund = atlas_raw.get("pyramid", {}).get("level_1_bund", {})
    feed_raw = atlas_raw.get("verification_feed", [])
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
        for ev in feed_raw[:12]
    ]

    # 1. Pruned showcase_data.js (minimal above-the-fold bootstrap)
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
        "verified_core_count": atlas_bund.get(
            "statutes_verified", forensics_raw["progress_ledger"]["summary"]["verified_statutes"]
        ),
        "ir_draft_quarantined_count": atlas_bund.get("ir_draft_quarantined_count", 0),
        "latest_verifications": feed_top12,
    }

    # 2. Unified 12-column statute catalog + remapped Jenga edges
    unified_catalog, remapped_edges = build_unified_catalog_and_edges(atlas_raw, forensics_raw)

    # 3. Progress Atlas chunks (split by drawer & locale; strips waves and fuzz_summary)
    atlas_core_base = {
        "schema_version": atlas_raw.get("schema_version"),
        "generated_utc": atlas_raw.get("generated_utc"),
        "corpus_pin": atlas_raw.get("corpus_pin"),
        "pyramid": atlas_raw.get("pyramid"),
        "domains": atlas_raw.get("domains"),
        "seeded_clusters": atlas_raw.get("seeded_clusters"),
        "bounties": atlas_raw.get("bounties"),
        "statutes_catalog": unified_catalog,
        "verification_feed_count": len(feed_raw),
    }

    ir_drafts_pruned = [
        {k: v for k, v in entry.items() if k != "fuzz_summary"}
        for entry in atlas_raw.get("ir_draft_statutes", [])
    ]
    atlas_ir_base = {
        "ir_draft_statutes": ir_drafts_pruned,
    }

    atlas_timeline_base = {
        "verification_feed": feed_raw,
        "timeline_series": atlas_raw.get("timeline_series", []),
    }

    # 4. Article-scoped Forensics chunks
    # Article I: forensics_progress.{en,de}.js
    showcase_deferred_statutes = {
        "statutes": [
            {"slug": s["slug"], "jurabk": s["jurabk"], "title": s["title"]}
            for s in showcase_raw["statutes"]
        ],
    }
    forensics_progress_base = {
        "totals": forensics_raw["totals"],
        "progress_ledger": forensics_raw["progress_ledger"],
    }

    # Article II: forensics_defects.js
    forensics_defects = {
        "zombie_sunsets": forensics_raw["zombie_sunsets"],
        "dangling_findings": forensics_raw["dangling_findings"],
        "dm_residues": forensics_raw["dm_residues"],
        "definitional_cycles": forensics_raw["definitional_cycles"],
        "ghost_cemetery": forensics_raw["ghost_cemetery"],
    }
    showcase_deferred_traps = {
        "traps": showcase_raw["traps"],
    }

    # Article III: forensics_cliffs.js
    waterfall_curves = {
        curve_key: [
            {k: v for k, v in pt.items() if k not in ("s0_cents", "vsop_cents")}
            for pt in pts
        ]
        for curve_key, pts in forensics_raw["waterfall_curves"].items()
    }
    forensics_cliffs = {
        "transfer_mountains": forensics_raw["transfer_mountains"],
        "waterfall_curves": waterfall_curves,
    }

    # Article V core: forensics_corpus.js (decade_series stripped)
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
    forensics_corpus = {
        "era_scorecard": era_scorecard,
        "grundgesetz_ring": gg_ring,
        "laender_matrix": laender_matrix,
        "phrase_index": forensics_raw["phrase_index"],
        "legal_definitions": forensics_raw["legal_definitions"],
    }

    # Article V Jenga: forensics_jenga.js
    forensics_jenga = {
        "compact_6153": {
            "edges": remapped_edges,
        },
    }
    showcase_deferred_jenga = {
        "paragraph_jenga": showcase_raw["paragraph_jenga"],
    }

    # Article V DNA: forensics_dna.js (monsters[1:] pruned + hardest_sentence)
    dna_barcodes = {}
    for slug, entry in forensics_raw["dna_barcodes"].items():
        pruned_entry = dict(entry)
        if "monsters" in pruned_entry and isinstance(pruned_entry["monsters"], list):
            pruned_entry["monsters"] = pruned_entry["monsters"][:1]
        dna_barcodes[slug] = pruned_entry
    forensics_dna = {
        "dna_barcodes": dna_barcodes,
        "hardest_sentence": forensics_raw["hardest_sentence"],
    }

    # Article VI: forensics_contrast.js
    showcase_deferred_contrast = {
        "contrast": showcase_raw["contrast"],
    }

    outputs: dict[str, str] = {
        "showcase_data.js": (
            f"window.NORMVM_DATA=Object.assign(window.NORMVM_DATA||{{}},{dump_compact(showcase_boot)});\n"
        ),
        "forensics_defects.js": (
            f"window.NORMVM_FORENSICS=Object.assign(window.NORMVM_FORENSICS||{{}},{dump_compact(forensics_defects)});\n"
            f"window.NORMVM_DATA=Object.assign(window.NORMVM_DATA||{{}},{dump_compact(showcase_deferred_traps)});\n"
        ),
        "forensics_cliffs.js": (
            f"window.NORMVM_FORENSICS=Object.assign(window.NORMVM_FORENSICS||{{}},{dump_compact(forensics_cliffs)});\n"
        ),
        "forensics_corpus.js": (
            f"window.NORMVM_FORENSICS=Object.assign(window.NORMVM_FORENSICS||{{}},{dump_compact(forensics_corpus)});\n"
        ),
        "forensics_jenga.js": (
            f"window.NORMVM_FORENSICS=Object.assign(window.NORMVM_FORENSICS||{{}},{dump_compact(forensics_jenga)});\n"
            f"window.NORMVM_DATA=Object.assign(window.NORMVM_DATA||{{}},{dump_compact(showcase_deferred_jenga)});\n"
        ),
        "forensics_dna.js": (
            f"window.NORMVM_FORENSICS=Object.assign(window.NORMVM_FORENSICS||{{}},{dump_compact(forensics_dna)});\n"
        ),
        "forensics_contrast.js": (
            f"window.NORMVM_DATA=Object.assign(window.NORMVM_DATA||{{}},{dump_compact(showcase_deferred_contrast)});\n"
        ),
    }

    for lang in ("en", "de"):
        outputs[f"progress_atlas_core.{lang}.js"] = (
            f"window.NORMVM_PROGRESS_ATLAS=Object.assign(window.NORMVM_PROGRESS_ATLAS||{{}},{dump_compact(strip_locale(atlas_core_base, lang))});\n"
        )
        outputs[f"progress_atlas_ir.{lang}.js"] = (
            f"window.NORMVM_PROGRESS_ATLAS=Object.assign(window.NORMVM_PROGRESS_ATLAS||{{}},{dump_compact(strip_locale(atlas_ir_base, lang))});\n"
        )
        outputs[f"progress_atlas_timeline.{lang}.js"] = (
            f"window.NORMVM_PROGRESS_ATLAS=Object.assign(window.NORMVM_PROGRESS_ATLAS||{{}},{dump_compact(strip_locale(atlas_timeline_base, lang))});\n"
        )
        outputs[f"forensics_progress.{lang}.js"] = (
            f"window.NORMVM_FORENSICS=Object.assign(window.NORMVM_FORENSICS||{{}},{dump_compact(strip_locale(forensics_progress_base, lang))});\n"
            f"window.NORMVM_DATA=Object.assign(window.NORMVM_DATA||{{}},{dump_compact(showcase_deferred_statutes)});\n"
        )

    sizes: dict[str, tuple[int, int]] = {}
    for fname, content in outputs.items():
        path = DATA_DIR / fname
        raw_bytes = content.encode("utf-8")
        path.write_bytes(raw_bytes)
        gz_len = len(gzip.compress(raw_bytes, compresslevel=9))
        sizes[fname] = (len(raw_bytes), gz_len)
    return sizes


def main() -> int:
    sizes = build_chunks()
    print("Generated article-, locale-, and drawer-scoped browser data chunks:")
    for fname, (raw_sz, gz_sz) in sorted(sizes.items()):
        print(
            f"  site/data/{fname:32s} {raw_sz:10,d} B raw ({raw_sz / 1024:7.2f} KB) | "
            f"{gz_sz:9,d} B gzip ({gz_sz / 1024:6.2f} KB)"
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
