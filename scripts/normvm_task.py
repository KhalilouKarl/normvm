#!/usr/bin/env python3
"""External-agent task & batch tool for the full federal queue (all 6,153 statutes).

    ./normvm next-batch [N]            top-N open 15-35-norm batches (Lane 2/3 substantive only)
    ./normvm batch <law> [batch_id]    fetch pinned XML once, print verbatim norms, scaffold pack JSON
    ./normvm next [N]                  legacy per-norm view (prefer next-batch)
    ./normvm task <law> <norm_id>      legacy per-norm scaffold

Queue data: site/federal/batches.json, site/federal/index.json, site/federal/laws/<law>.json.
"""
from __future__ import annotations

import json
import pathlib
import re
import subprocess
import sys
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
FED = ROOT / "site" / "federal"
REPO = "KhalilouKarl/normvm"
sys.path.insert(0, str(ROOT / "scripts"))

DOMAIN_DEFAULT_BY_LAW = {
    "bgb": "civil_commercial", "hgb": "civil_commercial", "gmbhg": "civil_commercial",
    "aktg": "civil_commercial", "inso": "civil_commercial", "umwg_1995": "civil_commercial",
    "famfg": "procedure_courts", "zpo": "procedure_courts", "vwgo": "procedure_courts",
    "sgg": "procedure_courts", "fgo": "procedure_courts", "arbgg": "procedure_courts", "gvg": "procedure_courts",
    "estg": "tax_fiscal", "kstg_1977": "tax_fiscal", "ustg_1980": "tax_fiscal",
    "ao_1977": "tax_fiscal", "gewstg": "tax_fiscal", "erbstg_1974": "tax_fiscal",
    "stgb": "criminal_misdemeanor", "stpo": "criminal_misdemeanor", "owig_1968": "criminal_misdemeanor", "jgg": "criminal_misdemeanor",
    "sgb_2": "social_labor", "sgb_5": "social_labor", "sgb_6": "social_labor",
    "betrvg": "social_labor", "kschg": "social_labor", "arbzg": "social_labor", "tzbfg": "social_labor", "milog": "social_labor",
    "vwvfg": "constitutional_state", "gg": "constitutional_state",
    "gwb": "banking_markets_econ", "kwg": "banking_markets_econ", "wphg": "banking_markets_econ",
    "ifsg": "transport_health_misc", "stvg": "transport_health_misc",
}


def _load(rel: str) -> dict:
    return json.loads((FED / rel).read_text(encoding="utf-8"))


def open_pr_refs() -> list[str]:
    """Fetch ALL open PR head branch names across all pages without truncation."""
    from concurrent.futures import ThreadPoolExecutor

    def _fetch_rest_page(page: int) -> list[str]:
        p = subprocess.run(
            ["gh", "api", f"/repos/{REPO}/pulls?state=open&per_page=100&page={page}", "--jq", ".[].head.ref"],
            text=True,
            capture_output=True,
            timeout=15,
        )
        if p.returncode != 0:
            raise RuntimeError(p.stderr)
        return [line.strip() for line in p.stdout.splitlines() if line.strip()]

    try:
        refs: list[str] = []
        batch_size = 8
        for start in range(1, 57, batch_size):
            pages = list(range(start, start + batch_size))
            with ThreadPoolExecutor(max_workers=batch_size) as ex:
                results = list(ex.map(_fetch_rest_page, pages))
            for page_refs in results:
                refs.extend(page_refs)
            if len(results[-1]) < 100:
                return list(dict.fromkeys(refs))
        return list(dict.fromkeys(refs))
    except Exception:
        pass
    try:
        refs = []
        cursor = None
        for _ in range(30):
            after = f', after: "{cursor}"' if cursor else ""
            q = (
                f'{{ repository(owner:"KhalilouKarl", name:"normvm") '
                f'{{ pullRequests(states:OPEN, first:100, orderBy:{{field:CREATED_AT, direction:DESC}}{after}) '
                f'{{ pageInfo {{ hasNextPage endCursor }} nodes {{ headRefName }} }} }} }}'
            )
            p = subprocess.run(["gh", "api", "graphql", "-f", f"query={q}"], text=True, capture_output=True, timeout=15)
            if p.returncode != 0:
                raise RuntimeError(p.stderr)
            conn = json.loads(p.stdout)["data"]["repository"]["pullRequests"]
            refs.extend(n["headRefName"] for n in conn["nodes"] if n.get("headRefName"))
            if not conn["pageInfo"]["hasNextPage"]:
                return list(dict.fromkeys(refs))
            cursor = conn["pageInfo"]["endCursor"]
        return list(dict.fromkeys(refs))
    except Exception:
        pass
    refs = []
    try:
        import re as _re
        url: str | None = f"https://api.github.com/repos/{REPO}/pulls?state=open&per_page=100&page=1"
        for _ in range(30):
            if not url:
                break
            req = urllib.request.Request(url, headers={"Accept": "application/vnd.github+json", "User-Agent": "normvm-agent"})
            with urllib.request.urlopen(req, timeout=15) as r:
                prs = json.loads(r.read().decode())
                link = r.headers.get("Link", "")
            if not prs:
                break
            refs.extend(pr.get("head", {}).get("ref", "") for pr in prs if pr.get("head", {}).get("ref"))
            m = _re.search(r'<([^>]+)>;\s*rel="next"', link)
            url = m.group(1) if m else None
    except Exception as exc:
        print(f"(warning: could not query open PRs: {exc}; showing local open queue)", file=sys.stderr)
    return list(dict.fromkeys(refs))


def claimed_batches_and_targets() -> tuple[set[str], set[str]]:
    claimed_batches: set[str] = set()
    claimed_norms: set[str] = set()
    for ref in open_pr_refs():
        mb = re.match(r"^batch/([a-z0-9_.-]+)-([a-z0-9_.-]+)$", ref)
        if mb:
            claimed_batches.add(mb.group(2))
            claimed_batches.add(f"{mb.group(1)}/{mb.group(2)}")
        mb2 = re.match(r"^batch/([a-z0-9_.-]+)$", ref)
        if mb2:
            claimed_batches.add(mb2.group(1))
        mn = re.match(r"^(?:formalize|claude|codex|agent)/([a-z0-9_.-]+)/([a-z0-9_]+)", ref)
        if mn:
            claimed_norms.add(f"{mn.group(1)}/{mn.group(2).split('_')[0]}")
    return claimed_batches, claimed_norms


def cmd_next_batch(n: int = 10) -> int:
    batches_doc = _load("batches.json")
    claimed_b, _ = claimed_batches_and_targets()
    batches = sorted(
        batches_doc.get("batches", []),
        key=lambda b: (int(b.get("wave", 2)), int(b.get("priority", 999999))),
    )
    shown = 0
    for b in batches:
        if b["status"] != "open":
            continue
        if (ROOT / b["pack_path"]).exists():
            continue
        bid = b["batch_id"]
        if bid in claimed_b or f"{b['law_slug']}/{bid}" in claimed_b:
            continue
        wave = int(b.get("wave", 1))
        print(f"#{b['priority']:>4}  {b['jurabk']:16s}  batch={bid:22s}  norms={b['norm_count']:>2d}  wave=w{wave}  lane={b['lane']}")
        print(f"       ./normvm batch {b['law_slug']} {bid}   &&   git checkout -b batch/{b['law_slug']}-{bid}")
        shown += 1
        if shown >= n:
            break
    if not shown:
        print("All Lane 2/3 batches in batches.json are claimed, staged, or done!")
    return 0


def cmd_batch(law: str, batch_id: str | None = None) -> int:
    from xml_pins import ensure_xml

    batches_doc = _load("batches.json")
    law_file = FED / "laws" / f"{law}.json"
    if not law_file.is_file():
        print(f"BATCH_FAIL: unknown law '{law}' (see site/federal/index.json)", file=sys.stderr)
        return 1
    law_doc = json.loads(law_file.read_text(encoding="utf-8"))
    by_id = {x["norm_id"]: x for x in law_doc["norms"]}

    candidates = sorted(
        (b for b in batches_doc.get("batches", []) if b["law_slug"] == law),
        key=lambda b: (int(b.get("wave", 2)), int(b.get("priority", 999999))),
    )
    if batch_id:
        b = next((x for x in candidates if x["batch_id"] == batch_id), None)
        if b is None:
            print(f"BATCH_FAIL: batch '{batch_id}' not found for '{law}'. Available: {[x['batch_id'] for x in candidates[:12]]}", file=sys.stderr)
            return 1
    else:
        b = next((x for x in candidates if x["status"] == "open" and not (ROOT / x["pack_path"]).exists()), None) or (candidates[0] if candidates else None)
        if b is None:
            print(f"BATCH_FAIL: '{law}' has no LLM batches (likely 0-LLM Lane 0/1; pick from ./normvm next-batch)", file=sys.stderr)
            return 1

    bid = b["batch_id"]
    wave = int(b.get("wave", 1))
    sha = law_doc["xml"]["sha256"]
    xml = ensure_xml(law, sha)
    if xml is None:
        print(f"BATCH_FAIL: could not fetch pinned XML for {law} from {law_doc['xml']['raw_url']}", file=sys.stderr)
        return 1
    raw = xml.read_bytes()

    norm_indices = [i for i, x in enumerate(law_doc["norms"]) if x["norm_id"] in set(b["norm_ids"])]
    lo, hi = (min(norm_indices), max(norm_indices)) if norm_indices else (0, -1)
    skips = []
    reason_map = {"definition_only": "definition_only", "delegation_vo": "delegation_vo", "repealed_or_meta": "meta_entry_force"}
    for x in law_doc["norms"][lo : hi + 1]:
        if x["norm_id"] not in set(b["norm_ids"]):
            skips.append({"norm_id": x["norm_id"], "enbez": x["enbez"], "reason": reason_map.get(x.get("norm_class", ""), "procedural_housekeeping")})

    print(f"== BATCH {law} / {bid} ({law_doc['jurabk']}) — {len(b['norm_ids'])} substantive norms [wave=w{wave}, {b['lane']}]")
    print(f"== target pack: {b['pack_path']}   sha256={sha}")
    if skips:
        print(f"== pre-triaged non-rule skips in slice: {[(s['enbez'], s['reason']) for s in skips[:8]]}")
    print("=" * 72)

    import re as _re
    _defeater_rx = _re.compile(
        r"\b(?:es\s+sei\s+denn|sofern\s+nicht|außer\s+wenn|findet\s+keine\s+Anwendung|nicht\s+anwendbar|"
        r"gilt\s+(?:dies\s+)?nicht|gelten\s+nicht|ausgenommen\s+(?:sind|ist)|soweit\s+nicht|es\s+wäre\s+denn|"
        r"tritt\s+nicht\s+ein|nicht\s+entgegenzusetzen)\b",
        _re.IGNORECASE,
    )
    _bar_rx = _re.compile(
        r"(?:\bnicht\s+begehrt\s+werden\b|\bausgeschlossen\b|\bunzulässig\b|\bzu\s+verwerfen\b|"
        r"\bverboten\b|\bnichtig\b|\bunwirksam\b|\bentfällt\b|\berlischt\b|\bgesperrt\b|\bversagt\b)",
        _re.IGNORECASE,
    )
    pack_norms = []
    for nid in b["norm_ids"]:
        n = by_id[nid]
        s, e = int(n["byte_start"]), int(n["byte_end"])
        body = raw[s:e].decode("utf-8", errors="replace")
        plain = " ".join(_re.sub(r"<[^>]+>", " ", body).split())
        def_cues = list(dict.fromkeys(m.group(0) for m in _defeater_rx.finditer(plain)))[:6]
        bar_cues = list(dict.fromkeys(m.group(0) for m in _bar_rx.finditer(plain)))[:4]
        polarity_hint = "LEGAL_BAR (negated/barred consequence)" if bar_cues else "POSITIVE_HOLDS (condition->holds)"
        absaetze = n.get("absaetze") or []
        nums = n.get("xml_numbers") or []
        unit_slug = n["target_dir"].split("/")[-1]
        print(f"\n--- {law_doc['jurabk']} {n['enbez']} ({n['titel']})  [norm_id={nid}  unit={unit_slug}  bytes={s}..{e}]")
        print(f"    tier={n.get('tier')}  class={n.get('norm_class')}  abs={absaetze}  nums={nums}  defeater={n.get('has_defeater')}")
        print(f"    hints: absaetze={absaetze}  xml_numbers={nums}  defeaters={def_cues}  likely_polarity={polarity_hint}" + (f"  bar_cues={bar_cues}" if bar_cues else ""))
        print(body)
        pack_norms.append({
            "norm_id": nid,
            "enbez": n["enbez"],
            "unit_slug": unit_slug,
            "citation": f"{law_doc['jurabk']} {n['enbez']}",
            "byte_start": s,
            "byte_end": e,
            "scope": {
                "mode": "full_norm",
                "covered_absaetze": absaetze,
                "verdict_polarity": "positive_consequence",
                "consequence_de": "TODO: Rechtsfolge aus dem Normtext",
                "consequence_en": "TODO: Statutory consequence",
            },
            "elements": [
                {
                    "id": "todo_trigger",
                    "kind": "BOOL",
                    "label_de": "TODO",
                    "label_en": "TODO",
                    "xml_anchor": "TODO verbatim substring from xml-slice",
                    "epistemic": "tier1_fact",
                }
            ],
            "trigger": {"var": "todo_trigger"},
            "holds": {"all": [{"var": "todo_trigger"}]},
            "seats": [
                {"party_id": "partei_a", "role_de": "Anspruchsteller / Behörde", "role_en": "Claimant / Authority",
                 "questions": {"todo_trigger": {"de": "TODO Partei A Frage", "en": "TODO party A question"}}},
                {"party_id": "partei_b", "role_de": "Anspruchsgegner / Betroffener", "role_en": "Respondent / Affected party",
                 "questions": {"todo_trigger": {"de": "TODO Partei B Frage", "en": "TODO party B question"}}},
            ],
        })

    pack_path = ROOT / b["pack_path"]
    if pack_path.exists():
        print(f"\n{b['pack_path']} already exists; not overwriting.")
        return 0
    pinned_commit = json.loads((ROOT / "data/federal_corpus_pins.json").read_text(encoding="utf-8"))["pinned_commit"]
    pack_doc = {
        "schema_version": "1.0.0",
        "protocol": "normvm.pack.v1",
        "law_slug": law,
        "jurabk": law_doc["jurabk"],
        "batch_id": bid,
        "wave": wave,
        "domain_id": DOMAIN_DEFAULT_BY_LAW.get(law, "civil_commercial"),
        "xml_sha256": sha,
        "pinned_commit": pinned_commit,
        "contributor_handle": "@TODO",
        "agent_badge": "NormVM Batch Agent",
        "skip_norms": skips,
        "norms": pack_norms,
    }
    pack_path.parent.mkdir(parents=True, exist_ok=True)
    pack_path.write_text(json.dumps(pack_doc, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"\nScaffolded {b['pack_path']} ({len(pack_norms)} norms, {len(skips)} skips).")
    print(f"Next: fill {b['pack_path']} -> ./normvm check --lite {b['pack_path']} -> ./normvm review-prompt {b['pack_path']} -> ./normvm diff-review -> commit -s & gh pr create")
    return 0


def cmd_next(n: int = 10) -> int:
    print("(Tip: `./normvm next-batch` formalizes 15-35 norms per PR and is ~100x faster!)", file=sys.stderr)
    items = _load("next.json")["items"]
    _, claimed = claimed_batches_and_targets()
    shown = 0
    for it in items:
        key = f"{it['law_slug']}/{it['norm_id']}"
        if key in claimed or (ROOT / it["target_dir"]).exists():
            continue
        print(f"#{it['priority']:>4}  {it['jurabk']} {it['enbez']}  {it['titel'][:60]}")
        print(f"       ./normvm task {it['law_slug']} {it['norm_id']}     -> {it['target_dir']}")
        shown += 1
        if shown >= n:
            break
    if not shown:
        print("next.json exhausted — use `./normvm next-batch` or pick from site/federal/index.json.")
    return 0


def _ref_block(law: str, enbez: str, s: int, e: int, sha: str, body: str) -> str:
    return f"<!-- @ref({law}, {enbez}, {s}, {e}, {sha}) -->\n```xml-slice\n{body}\n```\n"


def cmd_task(law: str, norm_id: str) -> int:
    from xml_pins import ensure_xml

    law_file = FED / "laws" / f"{law}.json"
    if not law_file.is_file():
        print(f"TASK_FAIL: unknown law '{law}' (see site/federal/index.json)", file=sys.stderr)
        return 1
    doc = json.loads(law_file.read_text(encoding="utf-8"))
    norm = next((x for x in doc["norms"] if x["norm_id"] == norm_id), None)
    if not norm:
        ids = ", ".join(x["norm_id"] for x in doc["norms"][:40])
        print(f"TASK_FAIL: '{norm_id}' not found in {law}. First ids: {ids} ...", file=sys.stderr)
        return 1
    sha = doc["xml"]["sha256"]
    xml = ensure_xml(law, sha)
    if xml is None:
        print(f"TASK_FAIL: could not fetch pinned XML for {law} from {doc['xml']['raw_url']}", file=sys.stderr)
        return 1
    raw = xml.read_bytes()
    s, e = norm["byte_start"], norm["byte_end"]
    body = raw[s:e].decode("utf-8")
    tdir = ROOT / norm["target_dir"]
    rel = norm["target_dir"]
    print(f"== {doc['jurabk']} {norm['enbez']} {norm['titel']}")
    print(f"== target_dir: {rel}   status: {norm['status']}")
    print(f"== pinned XML: {xml.relative_to(ROOT)} sha256={sha}")
    print(f"== verbatim slice bytes {s}..{e}:\n")
    print(body)
    if norm["status"] in ("done", "staged"):
        print(f"\nThis norm is already formalized ({norm['status']}). Pick another with ./normvm next-batch.")
        return 0
    if tdir.exists():
        print(f"\n{rel} already exists; not overwriting.")
        return 0
    cluster_id = rel.split("/", 1)[1].replace("/", "_")
    ns = "".join(p.capitalize() for p in re.split(r"[^a-z0-9]+", f"{law}_{norm_id}") if p)
    (tdir / "seats").mkdir(parents=True)
    (tdir / "tests").mkdir()
    (tdir / "literate.norm.md").write_text(
        f"# {doc['jurabk']} {norm['enbez']} — {norm['titel']}\n\n"
        "> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB).\n\n"
        "## Verbatim source (byte-exact, pinned)\n\n"
        + _ref_block(law, norm["enbez"], s, e, sha, body)
        + "\n## Tatbestand → elements\n\nTODO: map each statutory element to one `tatbestand.elements[]` entry and explain the mapping.\n",
        encoding="utf-8",
    )
    manifest = {
        "schema_version": "1.0.0", "cluster_id": cluster_id, "law_slug": law, "sinneinheit_slug": rel.split("/")[-1],
        "statutory_citation": f"{doc['jurabk']} {norm['enbez']}", "jurisdiction": "Bund",
        "domain_id": DOMAIN_DEFAULT_BY_LAW.get(law, "civil_commercial"),
        "xml_sha256": sha, "pinned_commit": json.loads((ROOT / "data/federal_corpus_pins.json").read_text())["pinned_commit"],
        "units_policy": "EUR_CENTS_AND_ISO8601_ONLY", "verdict_type": "StatutoryVerdict",
        "verdict_states": ["Silent", "Holds", "Negated"], "status": "verified-auto", "verdict_outcome": "emerald",
        "contributor_handle": "@TODO", "agent_badge": "NormVM Federal Queue Agent",
        "seats": [{"party_id": "TODO_party_a", "path": "seats/party_a.json"}, {"party_id": "TODO_party_b", "path": "seats/party_b.json"}],
        "rdg_banner_required": True,
        "ui_calculator": {"title_en": f"{doc['jurabk']} {norm['enbez']}", "title_de": f"{doc['jurabk']} {norm['enbez']}",
                          "cli_tool": "eval_tatbestand_v1", "output_verdict": "StatutoryVerdict",
                          "showcase_anchor": "#" + re.sub(r"[^a-z0-9_-]+", "-", rel.split("/")[-1])[:40].strip("-"), "inputs": []},
        "tatbestand": {"protocol": "normvm.tatbestand.v1", "lean_verdict_fn": f"NormVM.Clusters.{ns}.Export.evalVerdict",
                       "lean_file": "export.lean", "elements": [], "trigger": {"var": "TODO"}, "holds": {"all": [{"var": "TODO"}]}},
    }
    (tdir / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"\nScaffolded {rel}/ (manifest.json + literate.norm.md with the exact @ref block).")
    print("Hint: `./normvm batch <law>` is ~100x faster and uses the canonical compiler.")
    return 0


def main(argv: list[str]) -> int:
    if not argv or argv[0] in ("-h", "--help"):
        print(__doc__)
        return 0
    if argv[0] == "next-batch":
        return cmd_next_batch(int(argv[1]) if len(argv) > 1 else 10)
    if argv[0] == "batch" and len(argv) in (2, 3):
        return cmd_batch(argv[1], argv[2] if len(argv) == 3 else None)
    if argv[0] == "next":
        return cmd_next(int(argv[1]) if len(argv) > 1 else 10)
    if argv[0] == "task" and len(argv) == 3:
        return cmd_task(argv[1], argv[2])
    print(__doc__, file=sys.stderr)
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
