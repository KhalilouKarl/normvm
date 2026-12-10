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
FORENSICS_JSON = ROOT / "site" / "data" / "forensics_v2.json"
FORENSICS_JS = ROOT / "site" / "data" / "forensics_v2.js"
INDEX_EN = ROOT / "site" / "index.html"
INDEX_DE = ROOT / "site" / "de" / "index.html"
ABOUT_EN = ROOT / "site" / "about.html"
ABOUT_DE = ROOT / "site" / "de" / "about.html"
BOUNTIES_JSON = ROOT / "bounties" / "BOUNTY_PACKS.json"
FORKS_JSON = ROOT / "registers" / "forks.json"
LEAN_THM_RX = re.compile(r"^(?:theorem|lemma)\s+", re.M)


def fmt_en(n: int) -> str:
    return f"{n:,}"


def fmt_de(n: int) -> str:
    return f"{n:,}".replace(",", ".")


def verify_html_parity(bund: dict, eu: dict, laender: dict) -> None:
    v_stat = int(bund["statutes_verified"])
    tot_stat = int(bund["statutes_total"])
    o_stat = int(bund["statutes_open"])
    prov = int(bund["norms_proved"])
    form_open = int(bund["norms_formalizable_open"])
    thms = int(bund["lean_public_theorems"])
    eu_ver = int(eu["verified"])
    eu_tot = int(eu["total"])
    eu_open = int(eu["open"])
    la_ver = int(laender["laws_verified"])
    la_tot = int(laender["states_total"])

    en_index = INDEX_EN.read_text(encoding="utf-8")
    for snippet in (
        f"<strong>{v_stat} core statutes</strong> ({prov} specific provisions, {thms} Lean 4 theorems) alongside <strong>{eu_ver}/{eu_tot} EU acts</strong>",
        f"<strong>{fmt_en(o_stat)} statutes</strong> transparently open",
        f'id="heroVerifiedStatutes">{v_stat}<span class="mute" style="font-size:1.05rem;font-weight:400"> / {fmt_en(tot_stat)}</span>',
        f"Statutes with Lean 4 proofs ({prov} provisions, {thms} theorems)",
        f"<strong>{v_stat} / {fmt_en(tot_stat)} Bund laws</strong> · {prov} provisions",
        f"· {eu_ver}/{eu_tot} EU · {la_ver}/{la_tot} states",
        f"({fmt_en(form_open)} open across {fmt_en(o_stat)} laws)",
        f"EU ({eu_ver}/{eu_tot})",
        f"Verified Core Clauses ({v_stat} Statutes) vs. Open Statutory Backlog ({fmt_en(o_stat)} Statutes)",
        f"Verified Core ({v_stat} Laws · {prov} Provisions)",
        f"EU Regulations ({eu_ver} Verified · {eu_open} Open)",
        f"Verification Progress ({v_stat} Proved Core)",
    ):
        assert snippet in en_index, f"site/index.html missing expected synced snippet: {snippet!r}"

    de_index = INDEX_DE.read_text(encoding="utf-8")
    for snippet in (
        f"<strong>{v_stat} Kerngesetze</strong> ({prov} geprüfte Einzelvorschriften, {thms} Theoreme in Lean 4) sowie <strong>{eu_ver}/{eu_tot} EU-Rechtsakte</strong>",
        f"<strong>{fmt_de(o_stat)} Gesetze</strong> noch offen stehen",
        f'id="heroVerifiedStatutes">{v_stat}<span class="mute" style="font-size:1.05rem;font-weight:400"> / {fmt_de(tot_stat)}</span>',
        f"Gesetze mit Lean-4-Beweisen ({prov} Normen, {thms} Theoreme)",
        f"<strong>{v_stat} / {fmt_de(tot_stat)} Bundesgesetze</strong> · {prov} Normen",
        f"· {eu_ver}/{eu_tot} EU · {la_ver}/{la_tot} Länder",
        f"({fmt_de(form_open)} noch offen in {fmt_de(o_stat)} Gesetzen)",
        f"EU ({eu_ver}/{eu_tot})",
        f"Geprüfte Kernnormen ({v_stat} Gesetze) im Vergleich zum offenen Bestand ({fmt_de(o_stat)} Gesetze)",
        f"Verifizierter Kern ({v_stat} Gesetze · {prov} Normen)",
        f"EU-Verordnungen ({eu_ver} geprüft · {eu_open} offen)",
        f"Beweisstand ({v_stat} Kerngesetze)",
    ):
        assert snippet in de_index, f"site/de/index.html missing expected synced snippet: {snippet!r}"

    en_about = ABOUT_EN.read_text(encoding="utf-8")
    for snippet in (
        f"Current Verified Snapshot ({v_stat} / {fmt_en(tot_stat)} Bund · {eu_ver}/{eu_tot} EU · {la_ver}/{la_tot} states",
        f"{thms} public Lean 4 theorems",
        f"{prov} verified federal provisions, {eu_ver} of {eu_tot} tracked EU acts",
        f"Only {v_stat} of {fmt_en(tot_stat)} federal statutes currently have machine-checked Lean 4 proofs, leaving {fmt_en(o_stat)} open.",
    ):
        assert snippet in en_about, f"site/about.html missing expected synced snippet: {snippet!r}"

    de_about = ABOUT_DE.read_text(encoding="utf-8")
    for snippet in (
        f"Aktueller Projektstand ({v_stat} / {fmt_de(tot_stat)} Bund · {eu_ver}/{eu_tot} EU · {la_ver}/{la_tot} Länder",
        f"{thms} öffentliche Lean-4-Theoreme",
        f"{prov} geprüfte Bundesvorschriften, {eu_ver} von {eu_tot} EU-Rechtsakten",
        f"Von {fmt_de(tot_stat)} Bundesgesetzen verfügen derzeit erst {v_stat} über maschinengeprüfte Lean-4-Beweise.",
    ):
        assert snippet in de_about, f"site/de/about.html missing expected synced snippet: {snippet!r}"


def verify_forensics_parity(atlas: dict, bund: dict, eu: dict) -> None:
    fv2 = json.loads(FORENSICS_JSON.read_text(encoding="utf-8"))
    fv2_js = FORENSICS_JS.read_text(encoding="utf-8")
    assert fv2_js.startswith("window.NORMVM_FORENSICS = "), "forensics_v2.js prefix mismatch"
    fv2_js_obj = json.loads(fv2_js[len("window.NORMVM_FORENSICS = "):].rstrip(";\n\r "))
    assert fv2_js_obj["progress_ledger"] == fv2["progress_ledger"], (
        "forensics_v2.js progress_ledger out of sync with forensics_v2.json"
    )

    pl = fv2["progress_ledger"]
    summary = pl["summary"]
    assert int(summary["verified_statutes"]) == int(bund["statutes_verified"]), "forensics verified_statutes mismatch"
    assert int(summary["open_statutes"]) == int(bund["statutes_open"]), "forensics open_statutes mismatch"
    assert int(summary["proved_sections_total"]) == int(bund["norms_proved"]), "forensics proved_sections_total mismatch"
    assert int(summary["formalizable_norms_open"]) == int(bund["norms_formalizable_open"]), (
        "forensics formalizable_norms_open mismatch"
    )
    assert int(summary["lean_public_theorems"]) == int(bund["lean_public_theorems"]), (
        "forensics lean_public_theorems mismatch"
    )
    assert int(summary["eu_tracked_open"]) == int(eu["open"]), "forensics eu_tracked_open mismatch"

    atlas_slugs = {
        vs["slug"]
        for d in atlas.get("domains", [])
        for vs in d.get("verified_statutes", [])
    }
    fv2_rows = pl.get("verified_statutes", [])
    fv2_slugs = {x["slug"] for x in fv2_rows}
    assert len(fv2_rows) == int(bund["statutes_verified"]), (
        f"forensics verified_statutes row count {len(fv2_rows)} != {bund['statutes_verified']}"
    )
    assert fv2_slugs == atlas_slugs, (
        f"forensics verified_statutes slugs mismatch: diff={atlas_slugs ^ fv2_slugs}"
    )
    assert sum(int(x["proved_sections_count"]) for x in fv2_rows) == int(bund["norms_proved"]), (
        "forensics proved_sections_count sum mismatch"
    )

    eu_tracked = pl.get("eu_tracked", [])
    fv2_eu_ver = sum(1 for x in eu_tracked if x.get("status") == "verified")
    assert fv2_eu_ver == int(eu["verified"]), f"forensics eu_tracked verified {fv2_eu_ver} != {eu['verified']}"
    crr3 = next((x for x in eu_tracked if x.get("id") == "eu_crr3"), None)
    assert crr3 is not None and crr3.get("status") == "verified", "forensics eu_crr3 must be marked verified"


def main() -> int:
    atlas = json.loads(ATLAS_JSON.read_text(encoding="utf-8"))
    atlas_js = ATLAS_JS.read_text(encoding="utf-8")
    assert atlas_js.startswith("window.NORMVM_PROGRESS_ATLAS = "), "progress_atlas.js prefix mismatch"
    atlas_js_obj = json.loads(atlas_js[len("window.NORMVM_PROGRESS_ATLAS = "):].rstrip(";\n\r "))
    assert atlas_js_obj["pyramid"] == atlas["pyramid"], "progress_atlas.js pyramid out of sync with progress_atlas.json"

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
    assert len(laender.get("states", [])) == 16, "Expected 16 Bundeslaender states"
    assert int(atlas["bounties"]["total"]) == len(bounties.get("bounties", [])) == 25, "Expected 25 bounties"
    assert len(manifests) >= 3, f"Expected >= 3 seeded clusters, found {len(manifests)}"
    assert len(forks_data.get("forks", [])) >= 10, "Expected >= 10 Streitstand forks"

    verify_forensics_parity(atlas, bund, eu)
    verify_html_parity(bund, eu, laender)

    print(
        f"PUBLIC_PROGRESS_ATLAS_VERIFY_PASS bund={bund['statutes_verified']}/{tot_stat} "
        f"norms={bund['norms_proved']}/{tot_norms} theorems={live_theorems} "
        f"eu={eu['verified']}/{eu['total']} laender={laender['laws_verified']}/{laender['laws_total']} "
        f"clusters={len(manifests)} bounties={len(bounties['bounties'])}"
    )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"PUBLIC_PROGRESS_ATLAS_VERIFY_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
