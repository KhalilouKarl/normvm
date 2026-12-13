#!/usr/bin/env python3
"""Pinned official-XML resolver for all 6,153 federal statutes (zero repo bloat).

The public repo ships only `data/federal_corpus_pins.json` (slug -> rel_path + SHA-256), pinned
to one immutable commit of the public mirror `QuantLaw/gesetze-im-internet`. Any agent or CI
job can fetch the byte-exact XML on demand and verify it against the pin:

    python3 scripts/xml_pins.py fetch vwvfg          # -> data/statutes_full/items/vwvfg/<file>.xml
    python3 scripts/xml_pins.py info vwvfg           # pin, URL, size
    python3 scripts/xml_pins.py --self-test

Downloaded XML lives under the git-ignored `data/statutes_full/items/` tree.
"""
from __future__ import annotations

import hashlib
import json
import os
import pathlib
import sys
import time
import urllib.request

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
PINS_PATH = REPO_ROOT / "data" / "federal_corpus_pins.json"
LAENDER_PINS_PATH = REPO_ROOT / "data" / "laender_corpus_pins.json"
EU_PINS_PATH = REPO_ROOT / "data" / "eu_corpus_pins.json"
DEFAULT_XML_ROOT = REPO_ROOT / "data" / "statutes_full" / "items"
_PINS: dict | None = None
_EXTRA_PINS: list[dict] | None = None


def load_pins() -> dict:
    global _PINS
    if _PINS is None:
        _PINS = json.loads(PINS_PATH.read_text(encoding="utf-8"))
    return _PINS


def _load_extra_pins() -> list[dict]:
    global _EXTRA_PINS
    if _EXTRA_PINS is None:
        docs: list[dict] = []
        for path in (LAENDER_PINS_PATH, EU_PINS_PATH):
            if path.is_file():
                docs.append(json.loads(path.read_text(encoding="utf-8")))
        _EXTRA_PINS = docs
    return _EXTRA_PINS


def pin_for(law_slug: str) -> dict | None:
    pins = load_pins()
    fed = pins["statutes"].get(law_slug)
    if fed is not None:
        return fed
    for doc in _load_extra_pins():
        entry = (doc.get("statutes") or {}).get(law_slug)
        if entry is not None:
            p = dict(entry)
            sources = doc.get("sources") or {}
            src = sources.get(p.get("state") or p.get("source") or "", {})
            if "_raw_base_url" not in p:
                p["_raw_base_url"] = p.get("raw_base_url") or src.get("raw_base_url") or doc.get("raw_base_url", "")
            if "_pinned_commit" not in p:
                p["_pinned_commit"] = p.get("pinned_commit") or src.get("pinned_commit") or doc.get("pinned_commit", "")
            return p
    return None


def raw_url(law_slug: str) -> str:
    pins = load_pins()
    if law_slug in pins["statutes"]:
        p = pins["statutes"][law_slug]
        return f"{pins['raw_base_url']}/{p['rel_path']}"
    p = pin_for(law_slug)
    if p is None:
        raise KeyError(f"Unknown law_slug '{law_slug}'")
    if p.get("raw_url"):
        return str(p["raw_url"])
    base = str(p.get("_raw_base_url") or pins["raw_base_url"]).rstrip("/")
    return f"{base}/{p['rel_path'].lstrip('/')}"


def pinned_commit_for(law_slug: str) -> str:
    pins = load_pins()
    if law_slug in pins["statutes"]:
        return str(pins["pinned_commit"])
    p = pin_for(law_slug)
    if p and p.get("_pinned_commit"):
        return str(p["_pinned_commit"])
    return str(pins["pinned_commit"])


def jurisdiction_for(law_slug: str) -> str:
    p = pin_for(law_slug)
    if (p and p.get("state")) or law_slug.startswith("de_"):
        return "Land"
    if (p and p.get("eu_act")) or law_slug.startswith("eu_"):
        return "EU"
    return "Bund"


_ENSURE_XML_CACHE: dict[tuple[str, str], tuple[int, int]] = {}


def ensure_xml(law_slug: str, expected_sha256: str | None = None, xml_root: pathlib.Path | None = None,
               quiet: bool = False) -> pathlib.Path | None:
    """Return a local, SHA-verified official statute path for `law_slug`, downloading it if needed.

    Supports both pinned federal XMLs and pinned state/EU statute files.
    Returns None (never raises) when the law is unpinned, the expected SHA differs from the pin,
    or the download fails — callers then fall back to other evidence (e.g. BOUNTY_PACKS.json).
    """
    xml_root = pathlib.Path(xml_root or os.environ.get("NORMVM_XML_ROOT") or DEFAULT_XML_ROOT)
    try:
        p = pin_for(law_slug)
    except FileNotFoundError:
        return None
    if not p:
        return None
    if expected_sha256 and expected_sha256 != p["sha256"]:
        if not quiet:
            print(f"XML_PIN_WARN: {law_slug}: requested sha {expected_sha256[:12]} != pinned {p['sha256'][:12]}",
                  file=sys.stderr)
        return None
    dest = xml_root / law_slug / pathlib.Path(p["rel_path"]).name
    if dest.is_file():
        st = dest.stat()
        ckey = (str(dest), p["sha256"])
        if _ENSURE_XML_CACHE.get(ckey) == (st.st_mtime_ns, st.st_size):
            return dest
        if hashlib.sha256(dest.read_bytes()).hexdigest() == p["sha256"]:
            _ENSURE_XML_CACHE[ckey] = (st.st_mtime_ns, st.st_size)
            return dest
    url = raw_url(law_slug)
    for attempt in range(3):
        try:
            with urllib.request.urlopen(url, timeout=60) as resp:
                data = resp.read()
            if hashlib.sha256(data).hexdigest() != p["sha256"]:
                print(f"XML_PIN_FAIL: {law_slug}: downloaded bytes do not match pinned sha256", file=sys.stderr)
                return None
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(data)
            return dest
        except Exception as exc:  # network errors: retry, then give up gracefully
            if not quiet:
                print(f"XML_PIN_WARN: {law_slug}: fetch attempt {attempt + 1} failed: {exc}", file=sys.stderr)
            time.sleep(2 * (attempt + 1))
    return None


def _self_test() -> int:
    pins = load_pins()
    assert pins["statute_count"] == len(pins["statutes"]) == 6153, "expected 6153 pinned statutes"
    for slug, p in list(pins["statutes"].items())[:50]:
        assert len(p["sha256"]) == 64 and p["rel_path"].startswith(slug + "/"), slug
    assert ensure_xml("vwvfg", "0" * 64, quiet=True) is None, "sha mismatch must be rejected"
    assert jurisdiction_for("vwvfg") == "Bund"

    laender_count = 0
    if LAENDER_PINS_PATH.is_file():
        lp = json.loads(LAENDER_PINS_PATH.read_text(encoding="utf-8"))
        for st_code, src in (lp.get("sources") or {}).items():
            csha = src.get("pinned_commit", "")
            assert len(csha) == 40 and all(c in "0123456789abcdef" for c in csha), f"bad commit for {st_code}: {csha}"
        lstats = lp.get("statutes") or {}
        laender_count = len(lstats)
        assert laender_count > 0, "laender_corpus_pins.json has 0 statutes"
        for slug, p in list(lstats.items())[:50]:
            assert len(p["sha256"]) == 64, slug
            u = raw_url(slug)
            assert u.startswith("https://"), u
            pc = pinned_commit_for(slug)
            assert len(pc) == 40, slug
            assert jurisdiction_for(slug) == "Land", slug

    print(json.dumps({"status": "XML_PINS_SELFTEST_PASS", "statutes": len(pins["statutes"]),
                      "laender_statutes": laender_count,
                      "pinned_commit": pins["pinned_commit"]}))
    return 0


def main(argv: list[str]) -> int:
    if not argv or argv[0] in ("-h", "--help"):
        print(__doc__)
        return 0
    if argv[0] == "--self-test":
        return _self_test()
    cmd, slugs = argv[0], argv[1:]
    rc = 0
    for slug in slugs:
        p = pin_for(slug)
        if not p:
            print(f"XML_PIN_FAIL: unknown law slug '{slug}'", file=sys.stderr)
            rc = 1
            continue
        if cmd == "info":
            print(json.dumps({"slug": slug, **p, "jurisdiction": jurisdiction_for(slug), "url": raw_url(slug)}, ensure_ascii=False))
        elif cmd == "fetch":
            path = ensure_xml(slug)
            if path is None:
                rc = 1
            else:
                print(f"XML_PIN_OK {slug} {path.relative_to(REPO_ROOT) if path.is_relative_to(REPO_ROOT) else path}")
        else:
            print(f"unknown command '{cmd}' (use fetch|info)", file=sys.stderr)
            return 2
    return rc


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
