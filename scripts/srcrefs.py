#!/usr/bin/env python3
"""Byte-exact verifier for @ref(law, norm, start, end, sha256) XML slices."""
import hashlib, os, pathlib, re, sys

RX = re.compile(
    r"<!--\s*@ref\(\s*([^,]+?)\s*,\s*([^,]+?)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*([0-9a-f]{64})\s*\)\s*-->"
    r"\s*\n```(?:xml-slice|quote)\n(.*?)\n```",
    re.DOTALL,
)
ROOT = pathlib.Path(os.environ.get("NORMVM_XML_ROOT", "data/statutes_full/items"))

def check_file(md_path: pathlib.Path) -> int:
    text = md_path.read_text(encoding="utf-8")
    matches = list(RX.finditer(text))
    if not matches:
        raise ValueError(f"{md_path}: zero @ref blocks found")
    for m in matches:
        law, norm, s, e, sha, body = m.group(1), m.group(2), int(m.group(3)), int(m.group(4)), m.group(5), m.group(6)
        xmls = sorted((ROOT / law).glob("*.xml"))
        if len(xmls) != 1:
            raise FileNotFoundError(f"{md_path}: expected 1 XML under {ROOT/law}, got {len(xmls)}")
        raw = xmls[0].read_bytes()
        actual_sha = hashlib.sha256(raw).hexdigest()
        if actual_sha != sha:
            raise ValueError(f"{md_path} ({law} {norm}): sha256 mismatch {actual_sha} != {sha}")
        expected = raw[s:e].decode("utf-8")
        if body != expected:
            raise ValueError(f"{md_path} ({law} {norm} {s}..{e}): byte-slice mismatch")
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
