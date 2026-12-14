#!/usr/bin/env python3
"""Audit GitHub Actions workflow files for full 40-char commit SHA pinning.

Pure Python 3.12 standard library verifier shared between scripts/verify_public.sh
and .github/workflows/ci.yml.

Usage:
  python3 scripts/audit_actions_sha_pinning.py
  python3 scripts/audit_actions_sha_pinning.py --workflows-dir .github/workflows
  python3 scripts/audit_actions_sha_pinning.py --self-test
"""
from __future__ import annotations

import argparse
import pathlib
import re
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent

SHA_RE = re.compile(r"@[0-9a-f]{40}(\s|$|#)")
USES_RE = re.compile(r"^\s*-?\s*uses:\s*(\S+)")


def find_unpinned_actions(workflows_dir: pathlib.Path) -> list[str]:
    """Return list of unpinned `uses:` entries across all *.yml files in workflows_dir."""
    if not workflows_dir.is_dir():
        return [f"missing workflows directory: {workflows_dir}"]
    unpinned: list[str] = []
    for path in sorted(workflows_dir.glob("*.yml")):
        for line_no, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            m = USES_RE.match(line)
            if m and not SHA_RE.search(m.group(1)):
                unpinned.append(f"{path.name}:{line_no}: {m.group(1)}")
    return unpinned


def run_self_test() -> int:
    with tempfile.TemporaryDirectory() as tmp:
        wf_dir = pathlib.Path(tmp)
        (wf_dir / "good.yml").write_text(
            "jobs:\n  build:\n    steps:\n"
            "      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1\n"
            "      - name: Setup\n"
            "        uses: actions/setup-python@6d4fd22b20465ccc0f7354476588e8df7c9ca0e0\n",
            encoding="utf-8",
        )
        assert find_unpinned_actions(wf_dir) == []

        (wf_dir / "bad.yml").write_text(
            "jobs:\n  build:\n    steps:\n"
            "      - uses: actions/checkout@v4\n"
            "      - uses: dtolnay/rust-toolchain@d915a31d3cb6\n",
            encoding="utf-8",
        )
        unpinned = find_unpinned_actions(wf_dir)
        assert len(unpinned) == 2, f"Expected 2 unpinned actions, got {unpinned}"
        assert any("actions/checkout@v4" in item for item in unpinned)
        assert any("dtolnay/rust-toolchain@d915a31d3cb6" in item for item in unpinned)

    print("ACTIONS_SHA_PIN_AUDIT_SELFTEST_PASS")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Audit GitHub Actions SHA pinning across workflow files.")
    parser.add_argument(
        "--workflows-dir",
        type=pathlib.Path,
        default=ROOT / ".github" / "workflows",
        help="Path to .github/workflows directory",
    )
    parser.add_argument("--self-test", action="store_true", help="Run isolated self-tests")
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    unpinned = find_unpinned_actions(args.workflows_dir.resolve())
    if unpinned:
        print(f"ERROR: Unpinned actions: {unpinned}", file=sys.stderr)
        return 1

    print("ACTIONS_SHA_PIN_AUDIT_PASS")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
