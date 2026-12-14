#!/usr/bin/env python3
"""External-agent task & batch tool for unified German laws (Bund + Landesgesetze).

    ./normvm next-batch [N] [--shard K/N] [--law <slug>] [--scope all|bund|laender] [--state XX] [--random]
    ./normvm claim [--shard K/N] [--law <slug>] [--batch [<law>] <id>] [--scope ...] [--state XX] [--random-top N] [--dry-run]
    ./normvm batch <law> [batch_id]    fetch pinned XML/Markdown, print verbatim norms, scaffold pack JSON
    ./normvm next [N]                  legacy per-norm view (prefer claim / next-batch)
    ./normvm task <law> <norm_id>      legacy per-norm scaffold

Queue data: site/federal/batches.json, site/laender/batches.json, site/federal/laws/<law>.json, site/laender/states/<st>.json.gz.
"""
from __future__ import annotations

import argparse
import gzip
import json
import os
import pathlib
import random
import re
import subprocess
import sys
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
FED = ROOT / "site" / "federal"
LAENDER = ROOT / "site" / "laender"
REPO = "KhalilouKarl/normvm"
UPSTREAM_URL = "https://github.com/KhalilouKarl/normvm.git"
sys.path.insert(0, str(ROOT / "scripts"))

_STATE_CACHE: dict[str, dict] = {}
_LATEST_QUEUE_REF_CACHE: dict[pathlib.Path, str | None] = {}
_QUEUE_DOC_CACHE: dict[tuple[pathlib.Path, str], dict] = {}
_QUEUE_BATCHES_CACHE: dict[tuple[pathlib.Path, str], list[dict]] = {}
_STANDARD_PACK_PATH_RX = re.compile(r"^packs/[^/\\]+/[^/\\]+\.pack\.json$")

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


def _git_output(args: list[str], root: pathlib.Path = ROOT, timeout: int = 10) -> str | None:
    try:
        p = subprocess.run(
            ["git", "-C", str(root), *args],
            text=True,
            capture_output=True,
            timeout=timeout,
            check=False,
        )
        if p.returncode == 0:
            return p.stdout
    except Exception:
        pass
    return None


def clear_queue_cache() -> None:
    """Clear in-process git ref and parsed queue caches."""
    _LATEST_QUEUE_REF_CACHE.clear()
    _QUEUE_DOC_CACHE.clear()
    _QUEUE_BATCHES_CACHE.clear()


def _resolve_latest_queue_ref(root: pathlib.Path = ROOT) -> str | None:
    key = root.resolve()
    if key in _LATEST_QUEUE_REF_CACHE:
        return _LATEST_QUEUE_REF_CACHE[key]
    best_ts = -1
    best_ref: str | None = None
    out = _git_output(
        [
            "log",
            "--no-walk=unsorted",
            "--ignore-missing",
            "--source",
            "--format=%S%x09%ct",
            "HEAD",
            "origin/main",
            "upstream/main",
        ],
        root=root,
    )
    if out:
        for line in out.splitlines():
            parts = line.split("\t", 1)
            if len(parts) == 2 and parts[1].strip().isdigit():
                ref = parts[0].strip()
                ts = int(parts[1].strip())
                if ref in ("HEAD", "origin/main", "upstream/main") and ts > best_ts:
                    best_ts = ts
                    best_ref = ref
    _LATEST_QUEUE_REF_CACHE[key] = best_ref
    return best_ref


def _read_latest_queue(local_rel: str, root: pathlib.Path = ROOT) -> dict:
    cache_key = (root.resolve(), local_rel)
    cached = _QUEUE_DOC_CACHE.get(cache_key)
    if cached is not None:
        return cached

    local_path = root / local_rel
    best_ref = _resolve_latest_queue_ref(root=root)
    if best_ref and best_ref != "HEAD":
        dirty = (_git_output(["status", "--porcelain", "--", local_rel], root=root) or "").strip()
        if not dirty:
            blob = _git_output(["show", f"{best_ref}:{local_rel}"], root=root)
            if blob:
                try:
                    parsed = json.loads(blob)
                    if isinstance(parsed, dict) and parsed.get("batches"):
                        _QUEUE_DOC_CACHE[cache_key] = parsed
                        return parsed
                except Exception:
                    pass
    if local_path.is_file():
        parsed = json.loads(local_path.read_text(encoding="utf-8"))
        _QUEUE_DOC_CACHE[cache_key] = parsed
        return parsed
    return {}


def _load_batches_doc(root: pathlib.Path = ROOT) -> dict:
    return _read_latest_queue("site/federal/batches.json", root=root)


def _load_queue_batches(local_rel: str, layer: int, default_jurisdiction: str, root: pathlib.Path = ROOT) -> list[dict]:
    cache_key = (root.resolve(), local_rel)
    cached = _QUEUE_BATCHES_CACHE.get(cache_key)
    if cached is not None:
        return cached
    doc = _read_latest_queue(local_rel, root=root)
    batches = doc.get("batches", [])
    for b in batches:
        b["_layer"] = layer
        b.setdefault("jurisdiction", default_jurisdiction)
    _QUEUE_BATCHES_CACHE[cache_key] = batches
    return batches


def _load_batches_for_scope(scope: str = "all", state: str | None = None, root: pathlib.Path = ROOT) -> list[dict]:
    st_filter: str | None = None
    if state:
        st_filter = state.strip().upper()
        if not re.fullmatch(r"[A-Z]{2}", st_filter):
            raise ValueError(f"Invalid state '{state}': expected 2-letter code such as BY, NW, BB, SN")
        scope = "laender"
    if scope not in ("all", "bund", "laender"):
        raise ValueError(f"Invalid scope '{scope}': expected all, bund, or laender")

    if scope == "bund":
        return list(_load_queue_batches("site/federal/batches.json", 0, "Bund", root=root))
    if scope == "laender":
        lnd_batches = _load_queue_batches("site/laender/batches.json", 1, "Land", root=root)
        if st_filter:
            return [b for b in lnd_batches if str(b.get("state") or "").upper() == st_filter]
        return list(lnd_batches)

    fed_batches = _load_queue_batches("site/federal/batches.json", 0, "Bund", root=root)
    lnd_batches = _load_queue_batches("site/laender/batches.json", 1, "Land", root=root)
    return fed_batches + lnd_batches


def _load_law_doc(law: str) -> tuple[dict | None, dict | None]:
    from xml_pins import pin_for

    law_file = FED / "laws" / f"{law}.json"
    if law_file.is_file():
        return json.loads(law_file.read_text(encoding="utf-8")), None
    pin = pin_for(law)
    if pin and pin.get("state"):
        st_low = str(pin["state"]).lower()
        if st_low not in _STATE_CACHE:
            gz_path = LAENDER / "states" / f"{st_low}.json.gz"
            if gz_path.is_file():
                _STATE_CACHE[st_low] = json.loads(gzip.decompress(gz_path.read_bytes()).decode("utf-8"))
            else:
                _STATE_CACHE[st_low] = {}
        laws = _STATE_CACHE[st_low].get("laws") or {}
        doc = laws.get(law)
        if doc is not None:
            return doc, pin
    return None, pin


def parse_shard(shard: str) -> tuple[int, int]:
    m = re.fullmatch(r"\s*(\d+)\s*/\s*(\d+)\s*", shard)
    if not m:
        raise ValueError(f"Invalid shard '{shard}': expected K/N (e.g. 1/4)")
    k, n = int(m.group(1)), int(m.group(2))
    if n < 1 or k < 1 or k > n:
        raise ValueError(f"Invalid shard '{shard}': require 1 <= K <= N and N >= 1")
    return k, n


def shard_items(items: list[dict], shard: str) -> list[dict]:
    k, n = parse_shard(shard)
    return [item for idx, item in enumerate(items) if idx % n == (k - 1)]


def _extract_batch_keys_from_ref(ref: str, out: set[str]) -> None:
    mb = re.match(r"^batch/([a-z0-9_.-]+)-([a-z0-9_.-]+)$", ref)
    if mb:
        out.add(mb.group(2))
        out.add(f"{mb.group(1)}/{mb.group(2)}")
        return
    mb2 = re.match(r"^batch/([a-z0-9_.-]+)$", ref)
    if mb2:
        out.add(mb2.group(1))


def _is_standard_pack_path(pack_path: str) -> bool:
    if not _STANDARD_PACK_PATH_RX.fullmatch(pack_path):
        return False
    parts = pack_path.split("/")
    return parts[1] not in (".", "..")


def staged_pack_paths(root: pathlib.Path = ROOT) -> set[str]:
    paths: set[str] = set()
    for p in root.glob("packs/*/*.pack.json"):
        paths.add(p.relative_to(root).as_posix())
    for ref in ("origin/federal-staging", "upstream/federal-staging"):
        out = _git_output(["ls-tree", "-r", "--name-only", ref, "packs/"], root=root)
        if out:
            for line in out.splitlines():
                rel = line.strip()
                if rel.endswith(".pack.json"):
                    paths.add(rel)
    return paths


def remote_batch_refs() -> set[str]:
    claimed: set[str] = set()
    try:
        p = subprocess.run(
            ["git", "ls-remote", "--heads", UPSTREAM_URL, "refs/heads/batch/*"],
            text=True,
            capture_output=True,
            timeout=10,
            check=False,
        )
        if p.returncode == 0:
            for line in p.stdout.splitlines():
                parts = line.split("\t", 1)
                if len(parts) == 2 and parts[1].startswith("refs/heads/"):
                    ref = parts[1][len("refs/heads/"):].strip()
                    _extract_batch_keys_from_ref(ref, claimed)
    except Exception:
        pass
    return claimed


def detect_origin_mode(root: pathlib.Path | None = None, origin_url: str | None = None) -> tuple[bool, str | None]:
    url = origin_url
    if url is None:
        url = (_git_output(["remote", "get-url", "origin"], root=root or ROOT) or "").strip()
    if not url:
        return True, None
    clean = re.sub(r"\.git/?$", "", url.strip().rstrip("/"))
    if re.search(r"github\.com[:/]KhalilouKarl/normvm$", clean, re.I):
        return True, None
    m = re.search(r"github\.com[:/]([^/]+)/[^/]+$", clean, re.I)
    if m:
        return False, m.group(1)
    return False, None


def pick_claim_winner(open_prs: list[dict], branch: str) -> int | None:
    nums: list[int] = []
    for pr in open_prs:
        head_ref = (pr.get("head") or {}).get("ref") or pr.get("headRefName")
        if head_ref == branch and pr.get("number") is not None:
            nums.append(int(pr["number"]))
    return min(nums) if nums else None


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


def _fetch_open_pr_objects(max_pages: int = 10) -> list[dict]:
    items: list[dict] = []
    for page in range(1, max_pages + 1):
        p = subprocess.run(
            ["gh", "api", f"/repos/{REPO}/pulls?state=open&per_page=100&page={page}"],
            text=True,
            capture_output=True,
            timeout=15,
            check=False,
        )
        if p.returncode != 0:
            break
        batch = json.loads(p.stdout)
        items.extend(batch)
        if len(batch) < 100:
            break
    return items


def claimed_batches_and_targets() -> tuple[set[str], set[str]]:
    claimed_batches: set[str] = set()
    claimed_norms: set[str] = set()
    for ref in open_pr_refs():
        _extract_batch_keys_from_ref(ref, claimed_batches)
        mn = re.match(r"^(?:formalize|claude|codex|agent)/([a-z0-9_.-]+)/([a-z0-9_]+)", ref)
        if mn:
            claimed_norms.add(f"{mn.group(1)}/{mn.group(2).split('_')[0]}")
    return claimed_batches, claimed_norms


def list_open_candidates(
    shard: str | None = None,
    law: str | None = None,
    batch_id: str | None = None,
    scope: str = "all",
    state: str | None = None,
    include_remote_branches: bool = True,
) -> list[dict]:
    batches_list = _load_batches_for_scope(scope=scope, state=state)
    staged = staged_pack_paths()
    claimed_b, _ = claimed_batches_and_targets()
    if include_remote_branches:
        claimed_b = claimed_b | remote_batch_refs()

    filtered: list[dict] = []
    for b in batches_list:
        if b.get("status") != "open":
            continue
        pack_path = b["pack_path"]
        if pack_path in staged or (not _is_standard_pack_path(pack_path) and (ROOT / pack_path).exists()):
            continue
        bid = b["batch_id"]
        if bid in claimed_b or f"{b['law_slug']}/{bid}" in claimed_b:
            continue
        if law and b["law_slug"] != law:
            continue
        if batch_id and bid != batch_id:
            continue
        filtered.append(b)

    filtered.sort(key=lambda b: (int(b.get("_layer", 0)), int(b.get("wave", 2)), int(b.get("priority", 999999))))
    if shard:
        filtered = shard_items(filtered, shard)
    return filtered


def cmd_next_batch(
    n: int = 10,
    shard: str | None = None,
    law: str | None = None,
    scope: str = "all",
    state: str | None = None,
    randomize: bool = False,
) -> int:
    try:
        candidates = list_open_candidates(shard=shard, law=law, scope=scope, state=state, include_remote_branches=True)
    except ValueError as exc:
        print(f"NEXT_BATCH_FAIL: {exc}", file=sys.stderr)
        return 2
    if randomize and candidates:
        head = list(candidates[:40])
        random.SystemRandom().shuffle(head)
        candidates = head + candidates[40:]
    shown = 0
    for b in candidates[:n]:
        bid = b["batch_id"]
        wave = int(b.get("wave", 1))
        juris = b.get("state") or "Bund"
        print(f"#{b['priority']:>4}  {b['jurabk']:16s}  batch={bid:22s}  norms={b['norm_count']:>2d}  wave=w{wave}  juris={juris}  lane={b['lane']}")
        print(f"       ./normvm claim --batch {b['law_slug']} {bid}")
        shown += 1
    if not shown:
        print("All matching Lane 2/3 batches in the selected scope are claimed, staged, or done!")
    return 0


def _resolve_claim_base_ref(is_upstream_direct: bool) -> str:
    if is_upstream_direct:
        subprocess.run(
            ["git", "-C", str(ROOT), "fetch", "-q", "origin",
             "+refs/heads/federal-staging:refs/remotes/origin/federal-staging",
             "+refs/heads/main:refs/remotes/origin/main"],
            check=False, capture_output=True, timeout=15,
        )
        candidates = ("origin/federal-staging", "upstream/federal-staging", "origin/main", "HEAD")
    else:
        has_upstream = _git_output(["remote", "get-url", "upstream"], root=ROOT)
        src = "upstream" if has_upstream else UPSTREAM_URL
        subprocess.run(
            ["git", "-C", str(ROOT), "fetch", "-q", src,
             "+refs/heads/federal-staging:refs/remotes/upstream/federal-staging",
             "+refs/heads/main:refs/remotes/upstream/main"],
            check=False, capture_output=True, timeout=15,
        )
        candidates = ("upstream/federal-staging", "origin/federal-staging", "upstream/main", "HEAD")
    clear_queue_cache()
    for ref in candidates:
        if _git_output(["rev-parse", "--verify", "--quiet", ref], root=ROOT):
            return ref
    return "HEAD"


def _cleanup_claim_branch(orig_ref: str, branch: str, pack_rel: str) -> None:
    pack_abs = ROOT / pack_rel
    if pack_abs.exists():
        # Remove only if untracked or wait until checkout cleanly
        st = (_git_output(["status", "--porcelain", "--", pack_rel], root=ROOT) or "").strip()
        if st.startswith("??"):
            pack_abs.unlink(missing_ok=True)
    subprocess.run(["git", "-C", str(ROOT), "checkout", "-q", orig_ref], check=False, capture_output=True)
    subprocess.run(["git", "-C", str(ROOT), "branch", "-D", branch], check=False, capture_output=True)


def cmd_claim(
    shard: str | None = None,
    law: str | None = None,
    batch_id: str | None = None,
    scope: str = "all",
    state: str | None = None,
    random_top: int = 40,
    dry_run: bool = False,
    max_retries: int = 15,
) -> int:
    if shard:
        try:
            parse_shard(shard)
        except ValueError as exc:
            print(f"CLAIM_FAIL: {exc}", file=sys.stderr)
            return 2

    dirty = (_git_output(["status", "--porcelain"], root=ROOT) or "").strip()
    if dirty and not dry_run:
        print("CLAIM_FAIL: working tree is dirty; commit, stash, or revert changes before running ./normvm claim", file=sys.stderr)
        return 1

    is_upstream_direct, fork_owner = detect_origin_mode(ROOT)
    base_ref = _resolve_claim_base_ref(is_upstream_direct)

    try:
        candidates = list_open_candidates(
            shard=shard, law=law, batch_id=batch_id, scope=scope, state=state, include_remote_branches=True,
        )
    except ValueError as exc:
        print(f"CLAIM_FAIL: {exc}", file=sys.stderr)
        return 2

    if not candidates:
        print("CLAIM_FAIL: no unclaimed open batches matched (all matching batches are claimed, staged, or done).", file=sys.stderr)
        return 1

    if not shard and not batch_id:
        top_n = max(random_top, 1)
        head = list(candidates[:top_n])
        random.SystemRandom().shuffle(head)
        candidates = head + candidates[top_n:]

    if dry_run:
        b = candidates[0]
        mode = "direct" if is_upstream_direct else f"fork:{fork_owner or 'unknown'}"
        juris = b.get("state") or "Bund"
        print(
            f"DRY_RUN_CLAIM law={b['law_slug']} batch={b['batch_id']} norms={b['norm_count']} "
            f"wave=w{b.get('wave', 1)} juris={juris} branch=batch/{b['law_slug']}-{b['batch_id']} "
            f"pack={b['pack_path']} mode={mode} base={base_ref} candidates={len(candidates)}"
        )
        return 0

    if not is_upstream_direct and not fork_owner:
        who = subprocess.run(["gh", "api", "user", "--jq", ".login"], text=True, capture_output=True, check=False)
        fork_owner = who.stdout.strip() if who.returncode == 0 else None
        if not fork_owner:
            print("CLAIM_FAIL: could not determine GitHub fork owner from git remote or `gh api user`.", file=sys.stderr)
            return 1

    orig_branch = (_git_output(["symbolic-ref", "--quiet", "--short", "HEAD"], root=ROOT) or "").strip()
    orig_ref = orig_branch or ((_git_output(["rev-parse", "--verify", "HEAD"], root=ROOT) or "").strip() or "main")

    attempts = candidates[:max_retries]
    for b in attempts:
        law_slug = b["law_slug"]
        bid = b["batch_id"]
        branch = f"batch/{law_slug}-{bid}"
        pack_rel = b["pack_path"]
        ncount = b["norm_count"]

        co = subprocess.run(
            ["git", "-C", str(ROOT), "checkout", "-q", "-B", branch, base_ref],
            text=True, capture_output=True, check=False,
        )
        if co.returncode != 0:
            print(f"CLAIM_RETRY: git checkout failed for {branch}: {co.stderr.strip()}", file=sys.stderr)
            _cleanup_claim_branch(orig_ref, branch, pack_rel)
            continue

        rc = cmd_batch(law_slug, bid, batch=b)
        if rc != 0 or not (ROOT / pack_rel).is_file():
            print(f"CLAIM_RETRY: scaffold failed for {law_slug}/{bid}", file=sys.stderr)
            _cleanup_claim_branch(orig_ref, branch, pack_rel)
            continue

        subprocess.run(["git", "-C", str(ROOT), "add", pack_rel], check=True)
        cm = subprocess.run(
            ["git", "-C", str(ROOT), "commit", "-q", "-s", "-m", f"wip({law_slug}): claim {bid}"],
            text=True, capture_output=True, check=False,
        )
        if cm.returncode != 0:
            print(f"CLAIM_RETRY: git commit failed on {branch}: {cm.stderr.strip()}", file=sys.stderr)
            _cleanup_claim_branch(orig_ref, branch, pack_rel)
            continue

        push = subprocess.run(
            ["git", "-C", str(ROOT), "push", "-u", "origin", "HEAD"],
            text=True, capture_output=True, check=False,
        )
        if push.returncode != 0:
            print(f"CLAIM_RETRY: atomic push lost race on {branch}", file=sys.stderr)
            _cleanup_claim_branch(orig_ref, branch, pack_rel)
            continue

        head_spec = branch if is_upstream_direct else f"{fork_owner}:{branch}"
        mode_note = "" if is_upstream_direct else " (fork)"
        pr = subprocess.run(
            [
                "gh", "pr", "create", "--draft",
                "--repo", REPO,
                "--base", "federal-staging",
                "--head", head_spec,
                "--title", f"wip({law_slug}): claim {bid}",
                "--body", f"Claimed via `./normvm claim`{mode_note}. Formalizing now; will pass `./normvm check --lite` and mark ready.",
            ],
            text=True, capture_output=True, check=False,
        )
        combined = f"{pr.stdout}\n{pr.stderr}"
        m_num = re.search(r"/pull/(\d+)", combined)
        if pr.returncode != 0 or not m_num:
            print(f"CLAIM_RETRY: gh pr create failed on {head_spec}: {pr.stderr.strip()}", file=sys.stderr)
            subprocess.run(["git", "-C", str(ROOT), "push", "-q", "origin", "--delete", branch], check=False, capture_output=True)
            _cleanup_claim_branch(orig_ref, branch, pack_rel)
            continue

        my_pr_num = int(m_num.group(1))
        if not is_upstream_direct:
            open_prs = _fetch_open_pr_objects(max_pages=10)
            winner = pick_claim_winner(open_prs, branch)
            if winner is not None and winner < my_pr_num:
                subprocess.run(
                    ["gh", "pr", "close", str(my_pr_num), "-R", REPO,
                     "--comment", f"Auto-closed duplicate claim; PR #{winner} holds earlier lock."],
                    check=False, capture_output=True,
                )
                subprocess.run(["git", "-C", str(ROOT), "push", "-q", "origin", "--delete", branch], check=False, capture_output=True)
                _cleanup_claim_branch(orig_ref, branch, pack_rel)
                print(f"CLAIM_RETRY: lost fork tie-breaker on {branch} (PR #{winner} < #{my_pr_num})", file=sys.stderr)
                continue

        print("\n" + "=" * 72)
        print(f"CLAIMED_OK pr=#{my_pr_num} law={law_slug} batch={bid} branch={branch} pack={pack_rel}")
        print(f"Mission: All federal laws formalized cleanly (Top-200 PageRank first; pack.v2 & v1 both accepted; 0 auto-skips).")
        _print_gate_counters()
        print(f"Finish commands after editing {pack_rel}:")
        print(f"  ./normvm check --lite {pack_rel}")
        print(f"  git add {pack_rel} && git commit --amend -s -m \"feat({law_slug}): formalize {bid} ({ncount} norms)\"")
        print(f"  git push --force-with-lease origin HEAD")
        print(f"  gh pr edit {my_pr_num} --repo {REPO} --title \"feat({law_slug}): formalize {bid} ({ncount} norms)\"")
        print(f"  gh pr ready {my_pr_num} --repo {REPO}")
        print("=" * 72)
        return 0

    print(f"CLAIM_FAIL: exhausted {len(attempts)} candidates without securing a lock.", file=sys.stderr)
    return 1



def compute_batch_skips(_law_doc: dict, _batch: dict) -> list[dict]:
    """Never auto-skip norms outside a batch (zero un-audited interstitial skips)."""
    return []


def _format_gate_counters(doc: dict[str, Any], limit: int = 4) -> list[str]:
    """Format structured gate hit counters without reading any free-form prose fields."""
    gates = doc.get("top_gates")
    if not isinstance(gates, list) or not gates:
        return []
    lines: list[str] = []
    for item in gates[:limit]:
        if not isinstance(item, dict):
            continue
        gate_id = item.get("gate_id")
        error_code = item.get("error_code")
        count = item.get("count")
        if isinstance(gate_id, str) and isinstance(error_code, str) and isinstance(count, int) and not isinstance(count, bool):
            lines.append(f"   - gate_id={gate_id} error_code={error_code} count={count}")
    return lines


def _print_gate_counters(limit: int = 4) -> None:
    telemetry_path = ROOT / "site" / "federal" / "agent_lessons.json"
    if not telemetry_path.is_file():
        return
    try:
        doc = json.loads(telemetry_path.read_text(encoding="utf-8"))
    except Exception:
        return
    if not isinstance(doc, dict):
        return
    lines = _format_gate_counters(doc, limit=limit)
    if not lines:
        return
    print("== Top gate hit counters (site/federal/agent_lessons.json; fix failures via `./normvm check --lite`):")
    for line in lines:
        print(line)


CROSSLAW_SLUG_MAP = {
    "BGB": "bgb",
    "HGB": "hgb",
    "ZPO": "zpo",
    "StGB": "stgb",
    "StPO": "stpo",
    "AO": "ao_1977",
    "EStG": "estg",
    "KStG": "kstg_1977",
    "UStG": "ustg_1980",
    "GmbHG": "gmbhg",
    "AktG": "aktg",
    "InsO": "inso",
    "VwVfG": "vwvfg",
    "VwGO": "vwgo",
    "AGG": "agg",
    "GG": "gg",
    "OWiG": "owig_1968",
    "BetrVG": "betrvg",
    "SGB": "sgb_1",
}
_EXT_LAW_RX = re.compile(
    r"§§?\s*(\d+[a-z]?)(?:\s*Abs\.\s*\d+[a-z]?)?(?:\s*Satz\s*\d+)?\s+(?:des\s+|der\s+)?"
    r"(" + "|".join(sorted(CROSSLAW_SLUG_MAP.keys(), key=len, reverse=True)) + r")\b"
)
_LOCAL_REF_SPAN_RX = re.compile(
    r"(?:§\s*§?|Art\.|Artikel)\s*(\d+[a-z]?(?:\s*(?:,|und|oder|bis|sowie)\s*(?:§\s*)?\d+[a-z]?)*)"
)
_PAREN_DEF_RX = re.compile(
    r"(?:\b(?:ist|sind|gilt\s+als|gelten\s+als|heißt|im\s+Sinne\b|[A-Za-zÄÖÜäöüß\-]{4,35}))\s*\(([A-ZÄÖÜ][A-Za-zÄÖÜäöüß\-]{4,35})\)"
)
_LEAD_DEF_RX = re.compile(
    r"(?:^|\.\s+|\(\d+\)\s+)([A-ZÄÖÜ][A-Za-zÄÖÜäöüß\-]{3,35})(?:\s+im\s+Sinne\s+[^.,;]{3,40})?\s+(?:ist|sind)\s+(?:jede[r]?|wer|eine?\s+(?:natürliche|juristische|Person|Vereinigung|Vertrag)|als\b)"
)
_STOP_DEF_TERMS = frozenset({
    "absatz", "satz", "nummer", "buchstabe", "bundesgesetzblatt", "bgb", "hgb", "zpo", "stgb", "agg",
    "estg", "kstg", "ustg", "gmbhg", "aktg", "inso", "vwvfg", "vwgo", "owig", "betrvg",
    "anlage", "kapitel", "abschnitt", "untertitel", "teil", "ausnahme", "regelung", "sache",
})


def _strip_xml_compact(raw_slice: str) -> str:
    txt = re.sub(r"<fussnoten>.*?</fussnoten>", " ", raw_slice, flags=re.S)
    txt = re.sub(r"<SUP>(\d+[a-z]?)</SUP>", r" ", txt)
    txt = re.sub(r"<[^>]+>", " ", txt)
    return " ".join(txt.split())


def mine_statute_definitions(law_doc: dict[str, Any], raw_xml: bytes) -> dict[str, tuple[str, str]]:
    """Extract statute-scoped Legaldefinitionen from parenthetical definitions and Begriffsbestimmungen."""
    defs: dict[str, tuple[str, str]] = {}
    for n in law_doc.get("norms") or []:
        bs, be = int(n.get("byte_start", 0)), int(n.get("byte_end", 0))
        if not (0 <= bs < be <= len(raw_xml)):
            continue
        plain = _strip_xml_compact(raw_xml[bs:be].decode("utf-8", errors="ignore"))
        cit = f"{law_doc.get('jurabk', '')} {n.get('enbez', '')}".strip()
        for rx in (_PAREN_DEF_RX, _LEAD_DEF_RX):
            for m in rx.finditer(plain):
                term = m.group(1).strip()
                tlow = term.lower()
                if len(tlow) >= 4 and tlow not in _STOP_DEF_TERMS and tlow not in defs:
                    start_i = max(0, m.start() - 100)
                    defs[tlow] = (cit, plain[start_i : min(len(plain), m.end() + 90)].strip()[:220])
        titel = str(n.get("titel", ""))
        if ("Begriffsbestimmung" in titel or "Definition" in titel or "im Sinne dieses Gesetzes" in plain) and plain:
            for nm in re.finditer(r"(?:\d+\.|[a-z]\))\s+([A-ZÄÖÜ][A-Za-zÄÖÜäöüß\-]{3,35})\s+(?:ist|sind|jeder|jede|alle)\b", plain):
                term = nm.group(1).strip()
                tlow = term.lower()
                if len(tlow) >= 4 and tlow not in _STOP_DEF_TERMS and tlow not in defs:
                    defs[tlow] = (cit, plain[nm.start() : min(len(plain), nm.start() + 220)].strip()[:220])
        if len(defs) >= 80:
            break
    return defs


def resolve_norm_crossrefs(
    norm_plain: str,
    norm_id: str,
    law_slug: str,
    law_doc: dict[str, Any],
    raw_xml: bytes,
    *,
    limit_internal: int = 4,
    limit_external: int = 3,
) -> list[dict[str, str]]:
    """Resolve same-law and cross-law § / Art. references to compact pinned excerpts."""
    norms_list = law_doc.get("norms") or []
    by_id = {str(n["norm_id"]): n for n in norms_list}
    by_eb: dict[str, dict[str, Any]] = {}
    for n in norms_list:
        eb = str(n.get("enbez", "")).strip()
        if eb:
            by_eb[eb] = n

    resolved: list[dict[str, str]] = []
    seen_targets: set[tuple[str, str]] = set()

    # 1. Cross-statute references (`§ 181 BGB`, `§ 122 AO`, ...)
    ext_spans: list[tuple[int, int]] = []
    for em in _EXT_LAW_RX.finditer(norm_plain):
        ext_spans.append((em.start(), em.end()))
        num, abbr = em.group(1), em.group(2)
        ext_slug = CROSSLAW_SLUG_MAP.get(abbr)
        if not ext_slug or ext_slug == law_slug:
            continue
        target_nid = f"s{num.lower()}"
        tkey = (ext_slug, target_nid)
        if tkey in seen_targets:
            continue
        ext_file = FED / "laws" / f"{ext_slug}.json"
        if ext_file.is_file():
            try:
                ext_doc = json.loads(ext_file.read_text(encoding="utf-8"))
                en = next((x for x in ext_doc.get("norms") or [] if x.get("norm_id") == target_nid), None)
                if en is not None:
                    seen_targets.add(tkey)
                    resolved.append({
                        "target_law_slug": ext_slug,
                        "target_norm_id": target_nid,
                        "citation": f"{ext_doc.get('jurabk', abbr)} {en.get('enbez', '§ ' + num)}",
                        "titel": str(en.get("titel", "")),
                        "excerpt": f"{en.get('titel', '')} (tier={en.get('tier')}, status={en.get('status')})",
                    })
            except Exception:
                pass
        if sum(1 for r in resolved if r["target_law_slug"] != law_slug) >= limit_external:
            break

    # 2. Same-statute references (`§ 7`, `§§ 281, 282`, `Art. 12`)
    for sm in _LOCAL_REF_SPAN_RX.finditer(norm_plain):
        if any(a <= sm.start() < b for a, b in ext_spans):
            continue
        is_art = sm.group(0).lstrip().startswith("Art")
        for num in re.findall(r"\d+[a-z]?", sm.group(1)):
            cand_id = f"{'art' if is_art else 's'}{num.lower()}"
            eb_key = f"{'Art.' if is_art else '§'} {num}"
            tn = by_id.get(cand_id) or by_eb.get(eb_key)
            if tn is None or tn["norm_id"] == norm_id:
                continue
            tkey = (law_slug, str(tn["norm_id"]))
            if tkey in seen_targets:
                continue
            bs, be = int(tn["byte_start"]), int(tn["byte_end"])
            if not (0 <= bs < be <= len(raw_xml)):
                continue
            seen_targets.add(tkey)
            texcerpt = _strip_xml_compact(raw_xml[bs:be].decode("utf-8", errors="ignore"))[:380]
            resolved.append({
                "target_law_slug": law_slug,
                "target_norm_id": str(tn["norm_id"]),
                "citation": f"{law_doc.get('jurabk', law_slug)} {tn.get('enbez', eb_key)}",
                "titel": str(tn.get("titel", "")),
                "excerpt": texcerpt,
            })
            if sum(1 for r in resolved if r["target_law_slug"] == law_slug) >= limit_internal:
                return resolved
    return resolved


def norm_pitfall_hints(xml_slice: str, plain: str) -> list[str]:
    """Return crisp actionable pack.v2 modeling reminders for a single norm."""
    from audit_tatbestand_semantic import DEFEATER_RX, DT_RX, OPEN_TEXTURE_RX, extract_numeric_signals

    hints: list[str] = []
    sigs = extract_numeric_signals(xml_slice)
    if sigs["money_ranges"]:
        hints.append(f"MONEY_RANGE {sigs['money_ranges'][0][2]}: encode BOTH lower and upper EUR_CENTS bounds in AST.")
    if sigs["per_unit_rates"]:
        hints.append(f"PER_UNIT_RATE {sigs['per_unit_rates'][:2]}: add COUNT/time multiplier element + `mul` expression / remedy.")
    if sigs["fractions"]:
        hints.append(f"FRACTION {sigs['fractions'][:2]}: encode exact COUNT cross-multiplication (`mul`), NEVER rounded BPS.")
    if (sigs["money_pct"] or sigs["durations"] or sigs["counts"]) and not (sigs["money_ranges"] or sigs["per_unit_rates"] or sigs["fractions"]):
        hints.append("NUMERIC_THRESHOLDS present: encode EUR_CENTS/DAYS/MONTHS/YEARS/COUNT with tight bounds or justify non_numeric_reason.")
    if OPEN_TEXTURE_RX.search(plain):
        hints.append("OPEN_TEXTURE detected: set open-textured BOOL elements to `epistemic=\"tier2_penumbra\"`.")
    if DEFEATER_RX.search(plain):
        hints.append("DEFEATER clause present: encode exception with `not`/`any` (or `tier3_structure`) and document `defeater_note`.")
    if DT_RX.search(xml_slice) and re.search(r"\b(?:soweit|oder)\b", plain, re.I):
        hints.append("ENUMERATED_LIST (`<DT>` + soweit/oder): verify disjunctive `any` vs conjunctive `all` and set `soweit_verified`.")
    return hints


def cmd_batch(law: str, batch_id: str | None = None, batch: dict | None = None) -> int:
    from xml_pins import ensure_xml, pinned_commit_for

    law_doc, pin = _load_law_doc(law)
    if law_doc is None:
        print(f"BATCH_FAIL: unknown law '{law}' (see site/federal/index.json and site/laender/index.json)", file=sys.stderr)
        return 1
    by_id = {x["norm_id"]: x for x in law_doc["norms"]}

    if batch is not None:
        b = batch
    else:
        primary_scope = "laender" if ((pin and pin.get("state")) or law_doc.get("state")) else "bund"

        def _find_batch_in_scope(scope_name: str) -> tuple[dict | None, list[dict]]:
            cands = sorted(
                (x for x in _load_batches_for_scope(scope_name) if x["law_slug"] == law),
                key=lambda x: (int(x.get("_layer", 0)), int(x.get("wave", 2)), int(x.get("priority", 999999))),
            )
            if batch_id:
                return next((x for x in cands if x["batch_id"] == batch_id), None), cands
            found = next((x for x in cands if x["status"] == "open" and not (ROOT / x["pack_path"]).exists()), None) or (cands[0] if cands else None)
            return found, cands

        b, candidates = _find_batch_in_scope(primary_scope)
        if b is None:
            b, candidates = _find_batch_in_scope("all")
        if b is None:
            if batch_id:
                print(f"BATCH_FAIL: batch '{batch_id}' not found for '{law}'. Available: {[x['batch_id'] for x in candidates[:12]]}", file=sys.stderr)
            else:
                print(f"BATCH_FAIL: '{law}' has no LLM batches (likely 0-LLM Lane 0/1; pick from ./normvm next-batch)", file=sys.stderr)
            return 1

    bid = b["batch_id"]
    wave = int(b.get("wave", 1))
    sha = law_doc["xml"]["sha256"]
    xml = ensure_xml(law, sha)
    if xml is None:
        print(f"BATCH_FAIL: could not fetch pinned source for {law} from {law_doc['xml']['raw_url']}", file=sys.stderr)
        return 1
    raw = xml.read_bytes()

    skips = compute_batch_skips(law_doc, b)
    statute_defs = mine_statute_definitions(law_doc, raw)

    print(f"== BATCH {law} / {bid} ({law_doc['jurabk']}) — {len(b['norm_ids'])} norms [wave=w{wave}, {b['lane']}]")
    print(f"== target pack: {b['pack_path']}   sha256={sha}")
    print("== Architecture (`normvm.pack.v2`, compatible with `v1`): ZERO auto-skips!")
    if wave in (1, 2):
        print("== Wave 1/2 rule: skip_norms[] MUST remain []. Formalize every norm in this batch; add remedies/norm_refs/tier3_structure when present in statute.")
    else:
        print("== Wave 3/4 completeness batch: formalize EVERY substantive rule (including Tier-2 penumbra & Tier-3 balancing via tier3_structure) into norms[]; skip ONLY genuinely non-rule meta/repealed/delegation/definition norms with >=20-char note.")
    _print_gate_counters()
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
        plain_s = _re.sub(r"<[^>]+>", " ", body)
        plain_s = _re.sub(r"[\u00b9\u00b2\u00b3\u2070\u2074-\u2079]+", " ", plain_s)
        plain_s = _re.sub(r"\\([.\-()*#\[\]])", r"\1", plain_s)
        plain = " ".join(plain_s.split())
        def_cues = list(dict.fromkeys(m.group(0) for m in _defeater_rx.finditer(plain)))[:6]
        bar_cues = list(dict.fromkeys(m.group(0) for m in _bar_rx.finditer(plain)))[:4]
        polarity_hint = "LEGAL_BAR (negated/barred consequence)" if bar_cues else "POSITIVE_HOLDS (condition->holds)"
        absaetze = n.get("absaetze") or []
        nums = n.get("xml_numbers") or []
        unit_slug = n["target_dir"].split("/")[-1]
        print(f"\n--- {law_doc['jurabk']} {n['enbez']} ({n['titel']})  [norm_id={nid}  unit={unit_slug}  bytes={s}..{e}]")
        print(f"    tier={n.get('tier')}  class={n.get('norm_class')}  abs={absaetze}  nums={nums}  defeater={n.get('has_defeater')}")
        print(f"    hints: absaetze={absaetze}  xml_numbers={nums}  defeaters={def_cues}  likely_polarity={polarity_hint}" + (f"  bar_cues={bar_cues}" if bar_cues else ""))
        xrefs = resolve_norm_crossrefs(plain, nid, law, law_doc, raw)
        plain_low = plain.lower()
        matched_defs = [
            (t, statute_defs[t])
            for t in sorted(statute_defs, key=len, reverse=True)
            if t in plain_low
        ][:3]
        pitfalls = norm_pitfall_hints(body, plain)
        if xrefs or matched_defs or pitfalls:
            print("    === RESOLVED CONTEXT ===")
            for xr in xrefs:
                print(f"      - xref {xr['citation']} [{xr['target_law_slug']}/{xr['target_norm_id']}]: {xr['excerpt']}")
            for term, (dcit, dexc) in matched_defs:
                print(f"      - def '{term}' ({dcit}): {dexc}")
            for pf in pitfalls:
                print(f"      - pitfall: {pf}")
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
    pinned_commit = pinned_commit_for(law)
    pack_doc = {
        "schema_version": "2.0.0",
        "protocol": "normvm.pack.v2",
        "law_slug": law,
        "jurabk": law_doc["jurabk"],
        "batch_id": bid,
        "wave": wave,
        "domain_id": "state_laender" if (pin and pin.get("state")) or law_doc.get("state") else DOMAIN_DEFAULT_BY_LAW.get(law, "civil_commercial"),
        "xml_sha256": sha,
        "pinned_commit": pinned_commit,
        "contributor_handle": "@TODO",
        "agent_badge": "NormVM Batch Agent",
        "norms": pack_norms,
    }
    if wave in (3, 4):
        pack_doc["skip_norms"] = skips
    pack_path.parent.mkdir(parents=True, exist_ok=True)
    pack_path.write_text(json.dumps(pack_doc, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"\nScaffolded {b['pack_path']} ({len(pack_norms)} norms, 0 auto-skips).")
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
    from xml_pins import ensure_xml, jurisdiction_for, pinned_commit_for

    doc, pin = _load_law_doc(law)
    if doc is None:
        print(f"TASK_FAIL: unknown law '{law}' (see site/federal/index.json and site/laender/index.json)", file=sys.stderr)
        return 1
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
        "statutory_citation": f"{doc['jurabk']} {norm['enbez']}", "jurisdiction": jurisdiction_for(law),
        "domain_id": "state_laender" if (pin and pin.get("state")) or doc.get("state") else DOMAIN_DEFAULT_BY_LAW.get(law, "civil_commercial"),
        "xml_sha256": sha, "pinned_commit": pinned_commit_for(law),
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


def _load_repair_doc(root: pathlib.Path = ROOT) -> dict:
    rel = "site/federal/repair_queue.json"
    local_path = root / rel
    best_ref = _resolve_latest_queue_ref(root=root)
    if best_ref and best_ref != "HEAD":
        dirty = (_git_output(["status", "--porcelain", "--", rel], root=root) or "").strip()
        if not dirty:
            blob = _git_output(["show", f"{best_ref}:{rel}"], root=root)
            if blob:
                try:
                    parsed = json.loads(blob)
                    if isinstance(parsed, dict) and "repairs" in parsed:
                        return parsed
                except Exception:
                    pass
    if local_path.is_file():
        return json.loads(local_path.read_text(encoding="utf-8"))
    return {}


def cmd_repair(
    count: int = 10,
    *,
    pr_number: int | None = None,
    top200_only: bool = False,
    law: str | None = None,
    root: pathlib.Path = ROOT,
) -> int:
    doc = _load_repair_doc(root=root)
    items = list(doc.get("repairs") or [])
    if not items:
        print("REPAIR_QUEUE_EMPTY: no open batch PRs currently queued in site/federal/repair_queue.json")
        return 0
    if pr_number is not None:
        hit = next((x for x in items if int(x.get("pr_number", -1)) == int(pr_number)), None)
        if hit is None:
            print(f"REPAIR_FAIL: PR #{pr_number} not found in repair_queue.json", file=sys.stderr)
            return 1
        shown = [hit]
    else:
        filt = items
        if top200_only:
            filt = [x for x in filt if x.get("top200")]
        if law:
            filt = [x for x in filt if x.get("law_slug") == law]
        shown = filt[: max(1, count)]
    print(f"== NORMVM SURGICAL REPAIR QUEUE ({len(shown)} shown / {len(items)} queued) ==")
    for r in shown:
        t200 = "TOP-200" if r.get("top200") else "tail"
        print(
            f"\nPR #{r['pr_number']} [{r.get('bucket')}] {r.get('law_slug')}/{r.get('batch_id')} "
            f"({t200}, wave={r.get('wave')}, issues={r.get('issue_count')})"
        )
        print(f"  branch={r.get('head_ref')} -> base={r.get('base_ref')}  pack={r.get('pack_path')}")
        for cf in (r.get("codex_findings") or [])[:5]:
            loc = f"{cf.get('path')}:{cf.get('line')}" if cf.get("line") else str(cf.get("path") or "")
            print(f"  codex [{loc}]: {cf.get('excerpt')}")
        for ge in (r.get("gate_errors") or [])[:5]:
            print(f"  gate: {ge}")
        if r.get("pack_path"):
            print(f"  fix: gh pr checkout {r['pr_number']} && ./normvm check {r['pack_path']}")
    return 0


def _self_test() -> int:
    # 1. Shard parsing and disjoint 4-way partition coverage
    assert parse_shard("2/8") == (2, 8)
    for bad in ("0/4", "5/4", "1/0", "abc", "1"):
        try:
            parse_shard(bad)
            raise AssertionError(f"Expected ValueError for shard={bad!r}")
        except ValueError:
            pass

    sample = [{"batch_id": f"b{i}"} for i in range(25)]
    parts = [shard_items(sample, f"{k}/4") for k in range(1, 5)]
    seen = [x["batch_id"] for p in parts for x in p]
    assert len(seen) == len(sample) and len(set(seen)) == len(sample), "shard overlap or gap"

    # 2. Upstream direct vs external fork origin detection
    assert detect_origin_mode(origin_url="https://github.com/KhalilouKarl/normvm.git") == (True, None)
    assert detect_origin_mode(origin_url="git@github.com:KhalilouKarl/normvm.git") == (True, None)
    assert detect_origin_mode(origin_url="https://x-access-token@github.com/KhalilouKarl/normvm") == (True, None)
    assert detect_origin_mode(origin_url="https://github.com/external-user/normvm.git") == (False, "external-user")
    assert detect_origin_mode(origin_url="git@github.com:codex-bot/normvm-fork.git") == (False, "codex-bot")

    # 3. Fork PR duplicate tie-breaker (lowest PR number wins)
    prs = [
        {"number": 910, "head": {"ref": "batch/gmbhg-gmbhg_w1_p01"}},
        {"number": 902, "head": {"ref": "batch/gmbhg-gmbhg_w1_p01"}},
        {"number": 899, "head": {"ref": "batch/other-other_w1"}},
    ]
    assert pick_claim_winner(prs, "batch/gmbhg-gmbhg_w1_p01") == 902
    assert pick_claim_winner(prs, "batch/none") is None

    # 4. Unified Bund + Landesgesetze scope filtering and state law doc resolution
    bund_b = _load_batches_for_scope("bund")
    lnd_b = _load_batches_for_scope("laender")
    all_b = _load_batches_for_scope("all")
    by_b = _load_batches_for_scope("all", state="BY")
    assert bund_b and all(b["_layer"] == 0 and b.get("jurisdiction") == "Bund" for b in bund_b)
    assert lnd_b and all(b["_layer"] == 1 and b.get("jurisdiction") == "Land" for b in lnd_b)
    assert len(all_b) == len(bund_b) + len(lnd_b)
    assert all_b[0]["_layer"] == 0 and all_b[-1]["_layer"] == 1
    assert by_b and all(b["_layer"] == 1 and b.get("state") == "BY" for b in by_b)
    for bad_kw in ({"scope": "invalid_scope"}, {"state": "BAY"}):
        try:
            _load_batches_for_scope(**bad_kw)
            raise AssertionError(f"Expected ValueError for {bad_kw}")
        except ValueError:
            pass
    by_doc, by_pin = _load_law_doc(by_b[0]["law_slug"])
    assert by_doc and by_doc.get("norms") and by_pin and by_pin.get("state") == "BY"

    # 5. Zero interstitial auto-skips invariant
    assert compute_batch_skips({"norms": [{"norm_id": "s1"}, {"norm_id": "s2"}, {"norm_id": "s3"}]}, {"wave": 1, "norm_ids": ["s1", "s3"]}) == []

    # 6. Track A Cross-Reference, Definition Mining & Pitfall Hint tests (pure offline deterministic)
    syn_s7 = "<norm><P>(1) Beschaeftigte duerfen nicht wegen eines Merkmals benachteiligt werden.</P></norm>".encode("utf-8")
    syn_s15 = "<norm><P>(1) Bei Verstoessen gegen das Benachteiligungsverbot (§ 7) gilt diese Vorschrift. Ist ein Unternehmer ein Kaufleutenetz (Plattformbetreiber) im Sinne dieser Norm, haftet er auf 41 bis 67 Euro je Stunde, ausser es greift eine Ausnahme, es sei denn ein wichtiger Grund liegt vor.</P></norm>".encode("utf-8")
    syn_raw = syn_s7 + syn_s15
    syn_doc = {
        "jurabk": "SYN",
        "norms": [
            {"norm_id": "s7", "enbez": "§ 7", "titel": "Begriffsbestimmungen Benachteiligung", "byte_start": 0, "byte_end": len(syn_s7)},
            {"norm_id": "s15", "enbez": "§ 15", "titel": "Entschaedigung", "byte_start": len(syn_s7), "byte_end": len(syn_raw)},
        ],
    }
    syn_plain = _strip_xml_compact(syn_s15.decode("utf-8"))
    xrefs = resolve_norm_crossrefs(syn_plain, "s15", "syn", syn_doc, syn_raw)
    assert any(x["target_norm_id"] == "s7" for x in xrefs), xrefs
    sdefs = mine_statute_definitions(syn_doc, syn_raw)
    assert "plattformbetreiber" in sdefs, sdefs
    pf_hints = norm_pitfall_hints(syn_s15.decode("utf-8"), syn_plain)
    pf_blob = " ".join(pf_hints)
    assert "MONEY_RANGE" in pf_blob and "PER_UNIT_RATE" in pf_blob and "OPEN_TEXTURE" in pf_blob and "DEFEATER" in pf_blob, pf_hints

    # 7. Queue cache reuse, single-invocation ref resolution, dirty-worktree precedence
    import contextlib
    import io
    import tempfile
    import xml_pins

    clear_queue_cache()
    orig_git_output = _git_output
    git_calls: list[list[str]] = []
    try:
        def _counting_git_output(args: list[str], root: pathlib.Path = ROOT, timeout: int = 10) -> str | None:
            git_calls.append(list(args))
            return orig_git_output(args, root=root, timeout=timeout)

        globals()["_git_output"] = _counting_git_output
        d1 = _read_latest_queue("site/federal/batches.json")
        d2 = _read_latest_queue("site/federal/batches.json")
        assert d1 is d2, "expected _read_latest_queue cache reuse"
        log_calls = [c for c in git_calls if c and c[0] == "log"]
        assert len(log_calls) == 1, f"expected 1 git log call across cached reads, got {len(log_calls)}"
        b1 = _load_batches_for_scope("bund")
        b2 = _load_batches_for_scope("bund")
        assert b1[0] is b2[0], "expected _load_batches_for_scope to avoid copying batch dicts"
        clear_queue_cache()
        assert not _LATEST_QUEUE_REF_CACHE and not _QUEUE_DOC_CACHE and not _QUEUE_BATCHES_CACHE
    finally:
        globals()["_git_output"] = orig_git_output
        clear_queue_cache()

    with tempfile.TemporaryDirectory() as tmpdir:
        tmp_root = pathlib.Path(tmpdir)
        (tmp_root / "site" / "federal").mkdir(parents=True)
        local_q = tmp_root / "site" / "federal" / "batches.json"
        local_q.write_text(json.dumps({"batches": [{"batch_id": "local_dirty"}]}), encoding="utf-8")
        try:
            def _dirty_git_output(args: list[str], root: pathlib.Path = ROOT, timeout: int = 10) -> str | None:
                if args and args[0] == "log":
                    return "HEAD\t100\norigin/main\t200\n"
                if args and args[0] == "status":
                    return " M site/federal/batches.json\n"
                if args and args[0] == "show":
                    return json.dumps({"batches": [{"batch_id": "remote_newer"}]})
                return None

            globals()["_git_output"] = _dirty_git_output
            clear_queue_cache()
            dirty_doc = _read_latest_queue("site/federal/batches.json", root=tmp_root)
            assert dirty_doc["batches"][0]["batch_id"] == "local_dirty", dirty_doc
        finally:
            globals()["_git_output"] = orig_git_output
            clear_queue_cache()

    # 8. Non-standard pack_path fallback handling in list_open_candidates
    assert _is_standard_pack_path("packs/bgb/bgb_w1_p01.pack.json")
    assert not _is_standard_pack_path("custom/bgb_w1_p01.pack.json")
    assert not _is_standard_pack_path("packs/bgb/sub/bgb_w1_p01.pack.json")
    assert not _is_standard_pack_path("packs/../bgb_w1_p01.pack.json")

    with tempfile.TemporaryDirectory() as tmpdir:
        tmp_root = pathlib.Path(tmpdir)
        non_std_rel = "custom_packs/ext_w1.pack.json"
        non_std_abs = tmp_root / non_std_rel
        non_std_abs.parent.mkdir(parents=True)
        non_std_abs.write_text("{}", encoding="utf-8")

        orig_root = ROOT
        orig_load_scope = _load_batches_for_scope
        orig_staged = staged_pack_paths
        orig_claimed = claimed_batches_and_targets
        try:
            globals()["ROOT"] = tmp_root
            globals()["_load_batches_for_scope"] = lambda scope="all", state=None, root=tmp_root: [
                {"status": "open", "batch_id": "std_open", "law_slug": "bgb", "pack_path": "packs/bgb/std_open.pack.json", "_layer": 0, "wave": 1, "priority": 1},
                {"status": "open", "batch_id": "std_staged", "law_slug": "bgb", "pack_path": "packs/bgb/std_staged.pack.json", "_layer": 0, "wave": 1, "priority": 2},
                {"status": "open", "batch_id": "nonstd_exists", "law_slug": "bgb", "pack_path": non_std_rel, "_layer": 0, "wave": 1, "priority": 3},
                {"status": "open", "batch_id": "nonstd_missing", "law_slug": "bgb", "pack_path": "custom_packs/missing.pack.json", "_layer": 0, "wave": 1, "priority": 4},
            ]
            globals()["staged_pack_paths"] = lambda root=tmp_root: {"packs/bgb/std_staged.pack.json"}
            globals()["claimed_batches_and_targets"] = lambda: (set(), set())
            cands = list_open_candidates(include_remote_branches=False)
            cand_ids = [c["batch_id"] for c in cands]
            assert cand_ids == ["std_open", "nonstd_missing"], cand_ids
        finally:
            globals()["ROOT"] = orig_root
            globals()["_load_batches_for_scope"] = orig_load_scope
            globals()["staged_pack_paths"] = orig_staged
            globals()["claimed_batches_and_targets"] = orig_claimed

    # 9. Pre-loaded batch handoff and narrowed standalone scope in cmd_batch
    orig_load_scope = _load_batches_for_scope
    orig_load_law = _load_law_doc
    orig_ensure_xml = xml_pins.ensure_xml
    scope_calls: list[str] = []
    try:
        def _tracking_load_scope(scope: str = "all", state: str | None = None, root: pathlib.Path = ROOT) -> list[dict]:
            scope_calls.append(scope)
            return orig_load_scope(scope=scope, state=state, root=root)

        globals()["_load_batches_for_scope"] = _tracking_load_scope
        xml_pins.ensure_xml = lambda law, sha: None

        preloaded = bund_b[0]
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            rc_pre = cmd_batch(preloaded["law_slug"], preloaded["batch_id"], batch=preloaded)
        assert rc_pre == 1 and scope_calls == [], f"expected 0 scope loads with batch=b, got {scope_calls}"

        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            rc_bund = cmd_batch(preloaded["law_slug"], preloaded["batch_id"])
        assert rc_bund == 1 and scope_calls == ["bund"], f"expected ['bund'] for federal law, got {scope_calls}"

        scope_calls.clear()
        state_sample = by_b[0]
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            rc_lnd = cmd_batch(state_sample["law_slug"], state_sample["batch_id"])
        assert rc_lnd == 1 and scope_calls == ["laender"], f"expected ['laender'] for state law, got {scope_calls}"
    finally:
        globals()["_load_batches_for_scope"] = orig_load_scope
        globals()["_load_law_doc"] = orig_load_law
        xml_pins.ensure_xml = orig_ensure_xml
    # 10. Structured gate telemetry formatting (never emits prose fix_tip/summary)
    gc_lines = _format_gate_counters({
        "top_gates": [{"gate_id": "Gate 13", "error_code": "GATE_13_WAVE_SKIP", "count": 19, "fix_tip": "NO_PROSE"}],
        "top_lessons": [{"gate": "Gate 3", "count": 7, "summary": "NO_PROSE"}],
    })
    assert gc_lines == ["   - gate_id=Gate 13 error_code=GATE_13_WAVE_SKIP count=19"], gc_lines
    assert "NO_PROSE" not in "\n".join(gc_lines)

    # 11. Surgical PR repair command (cmd_repair)
    with tempfile.TemporaryDirectory() as tmpdir:
        tmp_r = pathlib.Path(tmpdir)
        (tmp_r / "site" / "federal").mkdir(parents=True)
        rq_p = tmp_r / "site" / "federal" / "repair_queue.json"
        rq_p.write_text(json.dumps({
            "schema_version": "1.0.0",
            "repairs": [
                {"pr_number": 501, "law_slug": "bgb", "batch_id": "bgb_w1_p01", "wave": 1, "top200": True, "bucket": "BLOCKED_CODEX_P1", "issue_count": 1, "head_ref": "batch/bgb-bgb_w1_p01", "base_ref": "federal-staging", "pack_path": "packs/bgb/bgb_w1_p01.pack.json", "codex_findings": [{"path": "packs/bgb/bgb_w1_p01.pack.json", "line": 42, "excerpt": "missing exception"}], "gate_errors": []},
                {"pr_number": 502, "law_slug": "btmg", "batch_id": "btmg_w2_p01", "wave": 2, "top200": False, "bucket": "BLOCKED_GATE_FAIL", "issue_count": 2, "head_ref": "batch/btmg-btmg_w2_p01", "base_ref": "main", "pack_path": "packs/btmg/btmg_w2_p01.pack.json", "codex_findings": [], "gate_errors": ["Gate 8"]},
            ],
        }), encoding="utf-8")
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            assert cmd_repair(top200_only=True, root=tmp_r) == 0
        txt_r = buf.getvalue()
        assert "PR #501" in txt_r and "PR #502" not in txt_r, txt_r
        with contextlib.redirect_stdout(io.StringIO()):
            assert cmd_repair(pr_number=502, root=tmp_r) == 0
        with contextlib.redirect_stderr(io.StringIO()):
            assert cmd_repair(pr_number=999999, root=tmp_r) == 1

    print(json.dumps({"status": "NORMVM_TASK_SELFTEST_PASS", "shards_checked": 4, "sample_items": len(sample),
                      "bund_batches": len(bund_b), "laender_batches": len(lnd_b), "by_batches": len(by_b),
                      "track_a_xrefs": len(xrefs), "track_a_defs": len(sdefs), "track_a_hints": len(pf_hints)}))
    return 0


def _parse_batch_spec(batch_args: list[str] | None, law_opt: str | None) -> tuple[str | None, str | None]:
    if not batch_args:
        return law_opt, None
    if len(batch_args) == 1:
        return law_opt, batch_args[0]
    if len(batch_args) == 2:
        return law_opt or batch_args[0], batch_args[1]
    raise ValueError("--batch accepts `<batch_id>` or `<law> <batch_id>`")


def main(argv: list[str]) -> int:
    if not argv or argv[0] in ("-h", "--help"):
        print(__doc__)
        return 0
    if "--self-test" in argv:
        return _self_test()

    cmd, rest = argv[0], argv[1:]
    if cmd == "next-batch":
        ap = argparse.ArgumentParser(prog="normvm next-batch")
        ap.add_argument("count", nargs="?", type=int, default=10)
        ap.add_argument("--shard", default=None)
        ap.add_argument("--law", default=None)
        ap.add_argument("--scope", choices=("all", "bund", "laender"), default="all")
        ap.add_argument("--state", default=None)
        ap.add_argument("--random", action="store_true")
        ns = ap.parse_args(rest)
        return cmd_next_batch(
            ns.count, shard=ns.shard, law=ns.law, scope=ns.scope, state=ns.state, randomize=ns.random,
        )
    if cmd == "claim":
        ap = argparse.ArgumentParser(prog="normvm claim")
        ap.add_argument("pos_law", nargs="?", default=None)
        ap.add_argument("pos_batch", nargs="?", default=None)
        ap.add_argument("--shard", default=None)
        ap.add_argument("--law", default=None)
        ap.add_argument("--batch", nargs="+", default=None)
        ap.add_argument("--scope", choices=("all", "bund", "laender"), default="all")
        ap.add_argument("--state", default=None)
        ap.add_argument("--random-top", type=int, default=40)
        ap.add_argument("--dry-run", action="store_true")
        ns = ap.parse_args(rest)
        try:
            b_law, b_id = _parse_batch_spec(ns.batch, ns.law or ns.pos_law)
        except ValueError as exc:
            print(f"CLAIM_FAIL: {exc}", file=sys.stderr)
            return 2
        if ns.pos_batch and not b_id:
            b_id = ns.pos_batch
        return cmd_claim(
            shard=ns.shard,
            law=b_law,
            batch_id=b_id,
            scope=ns.scope,
            state=ns.state,
            random_top=ns.random_top,
            dry_run=ns.dry_run,
        )
    if cmd == "batch" and len(rest) in (1, 2):
        return cmd_batch(rest[0], rest[1] if len(rest) == 2 else None)
    if cmd == "repair":
        ap = argparse.ArgumentParser(prog="normvm repair")
        ap.add_argument("count", nargs="?", type=int, default=10)
        ap.add_argument("--pr", type=int, default=None)
        ap.add_argument("--top200-only", action="store_true")
        ap.add_argument("--law", default=None)
        ns = ap.parse_args(rest)
        return cmd_repair(ns.count, pr_number=ns.pr, top200_only=ns.top200_only, law=ns.law)
    if cmd == "next":
        return cmd_next(int(rest[0]) if rest else 10)
    if cmd == "task" and len(rest) == 2:
        return cmd_task(rest[0], rest[1])
    print(__doc__, file=sys.stderr)
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
