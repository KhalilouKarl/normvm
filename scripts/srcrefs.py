#!/usr/bin/env python3
"""Byte-exact verifier for @ref(law, norm, start, end, sha256) XML slices."""
import hashlib, json, os, pathlib, re, sys

RX = re.compile(
    r"<!--\s*@ref\(\s*([^,]+?)\s*,\s*([^,]+?)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*([0-9a-f]{64})\s*\)\s*-->"
    r"\s*\n```(?:xml-slice|quote)\n(.*?)\n```",
    re.DOTALL,
)
LAW_SLUG_RX = re.compile(r"\A[A-Za-z0-9_-]+\Z")
ROOT = pathlib.Path(os.environ.get("NORMVM_XML_ROOT", "data/statutes_full/items"))
REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
_BOUNTY_PACKS_CACHE: list[dict] | None = None


def _resolve_bounty_packs_path() -> pathlib.Path:
    env_path = os.environ.get("NORMVM_BOUNTY_PACKS")
    if env_path:
        return pathlib.Path(env_path)
    cwd_path = pathlib.Path("bounties/BOUNTY_PACKS.json")
    if cwd_path.exists():
        return cwd_path
    return REPO_ROOT / "bounties" / "BOUNTY_PACKS.json"


def _load_bounty_packs() -> list[dict]:
    global _BOUNTY_PACKS_CACHE
    if _BOUNTY_PACKS_CACHE is not None:
        return _BOUNTY_PACKS_CACHE
    packs_path = _resolve_bounty_packs_path()
    if not packs_path.exists():
        _BOUNTY_PACKS_CACHE = []
        return _BOUNTY_PACKS_CACHE
    data = json.loads(packs_path.read_text(encoding="utf-8"))
    bounties = data.get("bounties", []) if isinstance(data, dict) else data
    _BOUNTY_PACKS_CACHE = bounties if isinstance(bounties, list) else []
    return _BOUNTY_PACKS_CACHE


def _check_bounty_pack_fallback(
    md_path: pathlib.Path, law: str, norm: str, s: int, e: int, sha: str, body: str
) -> None:
    bounties = _load_bounty_packs()
    law_matches = [
        entry
        for entry in bounties
        if entry.get("law_slug") == law
        or pathlib.Path(str(entry.get("xml_rel_path", ""))).parent.name == law
    ]
    if not law_matches:
        raise FileNotFoundError(
            f"{md_path}: expected 1 XML under {ROOT/law}, got 0 (and no matching fallback in BOUNTY_PACKS.json)"
        )
    range_matches = [
        entry
        for entry in law_matches
        if int(entry.get("byte_start", -1)) == s and int(entry.get("byte_end", -1)) == e
    ]
    if not range_matches:
        raise ValueError(
            f"{md_path} ({law} {norm} {s}..{e}): no pinned BOUNTY_PACKS.json slice for byte range {s}..{e}"
        )
    sha_matches = [entry for entry in range_matches if entry.get("xml_sha256") == sha]
    if not sha_matches:
        expected_shas = sorted({str(entry.get("xml_sha256", "")) for entry in range_matches})
        raise ValueError(
            f"{md_path} ({law} {norm}): sha256 mismatch {sha} not in {expected_shas}"
        )
    for entry in sha_matches:
        expected = str(entry.get("verbatim_xml_slice", ""))
        expected_bytes = expected.encode("utf-8")
        if len(expected_bytes) != e - s:
            raise ValueError(
                f"{md_path} ({law} {norm} {s}..{e}): BOUNTY_PACKS.json slice byte length {len(expected_bytes)} != {e - s}"
            )
        if body == expected:
            return
    raise ValueError(
        f"{md_path} ({law} {norm} {s}..{e}): byte-slice mismatch against BOUNTY_PACKS.json"
    )


def _resolve_confined_law_dir(
    md_path: pathlib.Path, law: str, root_resolved: pathlib.Path
) -> pathlib.Path:
    if not LAW_SLUG_RX.fullmatch(law):
        raise ValueError(f"{md_path}: invalid law slug {law!r}")
    law_dir = (ROOT / law).resolve()
    if not law_dir.is_relative_to(root_resolved) or law_dir == root_resolved:
        raise ValueError(f"{md_path} ({law}): law directory escapes XML root")
    return law_dir


def check_file(md_path: pathlib.Path) -> int:
    text = md_path.read_text(encoding="utf-8")
    matches = list(RX.finditer(text))
    if not matches:
        raise ValueError(f"{md_path}: zero @ref blocks found")
    root_resolved = ROOT.resolve()
    for m in matches:
        law, norm, s, e, sha, body = m.group(1), m.group(2), int(m.group(3)), int(m.group(4)), m.group(5), m.group(6)
        law_dir = _resolve_confined_law_dir(md_path, law, root_resolved)
        xmls = sorted(law_dir.glob("*.xml"))
        if not xmls:
            # Fetch the byte-exact official XML from the pinned public mirror (data/federal_corpus_pins.json).
            try:
                sys.path.insert(0, str(REPO_ROOT / "scripts"))
                from xml_pins import ensure_xml

                fetched = ensure_xml(law, sha, xml_root=ROOT, quiet=True)
                if fetched is not None:
                    xmls = [fetched]
            except Exception as exc:  # fall through to BOUNTY_PACKS.json evidence
                print(f"SRCREFS_WARN: pinned XML fetch unavailable for {law}: {exc}", file=sys.stderr)
        if len(xmls) == 1:
            xml_path = xmls[0].resolve()
            if not xml_path.is_relative_to(root_resolved) or xml_path == root_resolved:
                raise ValueError(f"{md_path} ({law} {norm}): XML path escapes XML root")
            raw = xml_path.read_bytes()
            actual_sha = hashlib.sha256(raw).hexdigest()
            if actual_sha != sha:
                raise ValueError(f"{md_path} ({law} {norm}): sha256 mismatch {actual_sha} != {sha}")
            expected = raw[s:e].decode("utf-8")
            if body != expected:
                raise ValueError(f"{md_path} ({law} {norm} {s}..{e}): byte-slice mismatch")
        elif len(xmls) == 0:
            _check_bounty_pack_fallback(md_path, law, norm, s, e, sha, body)
        else:
            raise FileNotFoundError(f"{md_path}: expected 1 XML under {ROOT/law}, got {len(xmls)}")
    return len(matches)

def main(argv: list[str]) -> int:
    targets = [pathlib.Path(a) for a in argv] if argv else sorted(
        list(pathlib.Path("clusters").rglob("*.norm.md")) + list(pathlib.Path("literate").rglob("*.norm.md"))
    )
    if not targets:
        print("SRCREFS_FAIL: no .norm.md files found", file=sys.stderr)
        return 1
    total = 0
    for p in targets:
        total += check_file(p)
    print(f"SRCREFS_PASS files={len(targets)} refs={total}")
    return 0

if __name__ == "__main__":
    try:
        raise SystemExit(main(sys.argv[1:]))
    except Exception as exc:
        print(f"SRCREFS_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
