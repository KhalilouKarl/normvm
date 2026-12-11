#!/usr/bin/env python3
"""External-agent task tool for the full federal queue (every active norm of all 6,153 statutes).

    ./normvm next [N]               top-N open norms that nobody has an open PR for (live GitHub check)
    ./normvm task <law> <norm_id>   fetch pinned XML, print the verbatim norm, scaffold the cluster dir

Queue data: site/federal/index.json, site/federal/next.json, site/federal/laws/<law>.json
(also served at https://khaliloukarl.github.io/normvm/federal/...).
"""
from __future__ import annotations

import json
import pathlib
import re
import sys
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
FED = ROOT / "site" / "federal"
REPO = "KhalilouKarl/normvm"
sys.path.insert(0, str(ROOT / "scripts"))


def _load(rel: str) -> dict:
    return json.loads((FED / rel).read_text(encoding="utf-8"))


def claimed_targets() -> set[str]:
    """Norms with an open PR (branch formalize/<law>/<norm_id> or touching clusters/<law>/<norm_id>*)."""
    claimed: set[str] = set()
    try:
        page = 1
        while page <= 10:
            url = f"https://api.github.com/repos/{REPO}/pulls?state=open&per_page=100&page={page}"
            req = urllib.request.Request(url, headers={"Accept": "application/vnd.github+json", "User-Agent": "normvm-agent"})
            with urllib.request.urlopen(req, timeout=20) as r:
                prs = json.loads(r.read().decode())
            if not prs:
                break
            for pr in prs:
                ref = pr.get("head", {}).get("ref", "")
                m = re.match(r"^(?:formalize|claude|codex|agent)/([a-z0-9_.-]+)/([a-z0-9_]+)", ref)
                if m:
                    claimed.add(f"{m.group(1)}/{m.group(2).split('_')[0]}")
                for token in re.findall(r"clusters/([a-z0-9_.-]+)/([a-z0-9]+)", (pr.get("title", "") + " " + (pr.get("body") or ""))):
                    claimed.add(f"{token[0]}/{token[1]}")
            page += 1
    except Exception as exc:
        print(f"(warning: could not query open PRs: {exc}; showing unfiltered queue)", file=sys.stderr)
    return claimed


def cmd_next(n: int = 10) -> int:
    items = _load("next.json")["items"]
    claimed = claimed_targets()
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
        print("next.json exhausted — pick any law from site/federal/index.json (priority order) and any norm with status 'open'.")
    return 0


def _ref_block(law: str, enbez: str, s: int, e: int, sha: str, body: str) -> str:
    return f"<!-- @ref({law}, {enbez}, {s}, {e}, {sha}) -->\n```xml-slice\n{body}\n```\n"


def cmd_task(law: str, norm_id: str) -> int:
    from xml_pins import ensure_xml, pin_for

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
        print(f"\nThis norm is already formalized ({norm['status']}). Pick another with ./normvm next.")
        return 0
    if tdir.exists():
        print(f"\n{rel} already exists; not overwriting.")
        return 0
    pin = pin_for(law)
    cluster_id = rel.split("/", 1)[1].replace("/", "_")
    ns = "".join(p.capitalize() for p in re.split(r"[^a-z0-9]+", f"{law}_{norm_id}") if p)
    (tdir / "seats").mkdir(parents=True)
    (tdir / "tests").mkdir()
    (tdir / "literate.norm.md").write_text(
        f"# {doc['jurabk']} {norm['enbez']} — {norm['titel']}\n\n"
        "> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).\n\n"
        "## Verbatim source (byte-exact, pinned)\n\n"
        + _ref_block(law, norm["enbez"], s, e, sha, body)
        + "\n## Tatbestand → elements\n\nTODO: map each statutory element to one `tatbestand.elements[]` entry and explain the mapping.\n",
        encoding="utf-8")
    manifest = {
        "schema_version": "1.0.0", "cluster_id": cluster_id, "law_slug": law, "sinneinheit_slug": rel.split("/")[-1],
        "statutory_citation": f"{doc['jurabk']} {norm['enbez']}", "jurisdiction": "Bund", "domain_id": "TODO_domain_id",
        "xml_sha256": sha, "pinned_commit": json.loads((ROOT / "data/federal_corpus_pins.json").read_text())["pinned_commit"],
        "units_policy": "EUR_CENTS_AND_ISO8601_ONLY", "verdict_type": "StatutoryVerdict",
        "verdict_states": ["Silent", "Holds", "Negated"], "status": "verified-auto", "verdict_outcome": "emerald",
        "contributor_handle": "@TODO", "agent_badge": "NormVM Federal Queue Agent",
        "seats": [{"party_id": "TODO_party_a", "path": "seats/party_a.json"}, {"party_id": "TODO_party_b", "path": "seats/party_b.json"}],
        "rdg_banner_required": True,
        "ui_calculator": {"title_en": f"{doc['jurabk']} {norm['enbez']}", "title_de": f"{doc['jurabk']} {norm['enbez']}",
                          "cli_tool": "eval_tatbestand_v1", "output_verdict": "StatutoryVerdict",
                          "showcase_anchor": "#" + rel.split("/")[-1].replace("_", "-")[:40], "inputs": []},
        "tatbestand": {"protocol": "normvm.tatbestand.v1", "lean_verdict_fn": f"NormVM.Clusters.{ns}.Export.evalVerdict",
                       "lean_file": "export.lean", "elements": [], "trigger": {"var": "TODO"}, "holds": {"all": [{"var": "TODO"}]}},
    }
    (tdir / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"\nScaffolded {rel}/ (manifest.json + literate.norm.md with the exact @ref block).")
    print("Next: copy the shape of clusters/vwvfg/s35_verwaltungsakt/ (core.lean, export.lean, seats/, tests/) and follow AGENTS.md.")
    return 0


def main(argv: list[str]) -> int:
    if not argv or argv[0] in ("-h", "--help"):
        print(__doc__)
        return 0
    if argv[0] == "next":
        return cmd_next(int(argv[1]) if len(argv) > 1 else 10)
    if argv[0] == "task" and len(argv) == 3:
        return cmd_task(argv[1], argv[2])
    print(__doc__, file=sys.stderr)
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
