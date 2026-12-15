#!/usr/bin/env python3
"""Regression tests for path confinement and law slug validation in scripts/srcrefs.py."""

import hashlib
import json
import os
import pathlib
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
SCRIPTS_DIR = REPO_ROOT / "scripts"
if str(SCRIPTS_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPTS_DIR))

import srcrefs  # noqa: E402


def _make_norm_md(law: str, norm: str, xml_text: str) -> str:
    raw = xml_text.encode("utf-8")
    sha = hashlib.sha256(raw).hexdigest()
    return (
        f"<!-- @ref({law}, {norm}, 0, {len(raw)}, {sha}) -->\n"
        f"```xml-slice\n{xml_text}\n```\n"
    )


class TestSrcrefsPathConfinement(unittest.TestCase):
    def setUp(self) -> None:
        self._orig_root = srcrefs.ROOT
        self._orig_cache = srcrefs._BOUNTY_PACKS_CACHE

    def tearDown(self) -> None:
        srcrefs.ROOT = self._orig_root
        srcrefs._BOUNTY_PACKS_CACHE = self._orig_cache

    def test_rejects_relative_path_traversal(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = pathlib.Path(tmp)
            xml_root = tmp_path / "data" / "statutes_full" / "items"
            xml_root.mkdir(parents=True)
            outside_dir = tmp_path / "clusters" / "fake_law" / "s1"
            outside_dir.mkdir(parents=True)
            canary_text = "<P>inert-marker</P>"
            (outside_dir / "canary.xml").write_text(canary_text, encoding="utf-8")

            md_path = outside_dir / "literate.norm.md"
            md_path.write_text(
                _make_norm_md("../../../clusters/fake_law/s1", "§1", canary_text),
                encoding="utf-8",
            )

            srcrefs.ROOT = xml_root
            with self.assertRaises(ValueError):
                srcrefs.check_file(md_path)

    def test_cli_rejects_canary_relative_traversal_with_srcrefs_fail(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            canary_dir = pathlib.Path(tmp)
            canary_text = "<P>inert-marker</P>"
            (canary_dir / "canary.xml").write_text(canary_text, encoding="utf-8")

            xml_root = (REPO_ROOT / "data" / "statutes_full" / "items").resolve()
            rel_traversal = os.path.relpath(canary_dir, xml_root)
            self.assertTrue(rel_traversal.startswith(".."))

            md_path = canary_dir / "literate.norm.md"
            md_path.write_text(
                _make_norm_md(rel_traversal, "§1", canary_text),
                encoding="utf-8",
            )

            proc = subprocess.run(
                [sys.executable, str(SCRIPTS_DIR / "srcrefs.py"), str(md_path)],
                cwd=str(REPO_ROOT),
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("SRCREFS_FAIL:", proc.stderr)

    def test_rejects_absolute_paths(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = pathlib.Path(tmp)
            xml_root = tmp_path / "xml_root"
            xml_root.mkdir()
            outside_dir = tmp_path / "outside"
            outside_dir.mkdir()
            canary_text = "<P>abs-escape</P>"
            (outside_dir / "canary.xml").write_text(canary_text, encoding="utf-8")

            srcrefs.ROOT = xml_root
            for bad_law in ("/etc", str(outside_dir)):
                md_path = tmp_path / "test.norm.md"
                md_path.write_text(
                    _make_norm_md(bad_law, "§1", canary_text),
                    encoding="utf-8",
                )
                with self.assertRaises(ValueError, msg=f"Should reject {bad_law!r}"):
                    srcrefs.check_file(md_path)

    def test_rejects_invalid_slug_characters(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = pathlib.Path(tmp)
            srcrefs.ROOT = tmp_path / "xml_root"
            srcrefs.ROOT.mkdir()
            canary_text = "<P>bad-slug</P>"

            invalid_laws = [
                "..",
                ".",
                ".hidden",
                "..hidden",
                "a/b",
                r"a\b",
                r"..\outside",
                "law name",
                "law.xml",
            ]
            for bad_law in invalid_laws:
                md_path = tmp_path / "bad.norm.md"
                md_path.write_text(
                    _make_norm_md(bad_law, "§1", canary_text),
                    encoding="utf-8",
                )
                with self.assertRaises(ValueError, msg=f"Should reject {bad_law!r}"):
                    srcrefs.check_file(md_path)

    def test_rejects_law_dir_symlink_escaping_root(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = pathlib.Path(tmp)
            xml_root = tmp_path / "xml_root"
            xml_root.mkdir()
            outside_dir = tmp_path / "outside"
            outside_dir.mkdir()
            canary_text = "<P>dir-symlink-escape</P>"
            (outside_dir / "canary.xml").write_text(canary_text, encoding="utf-8")

            (xml_root / "escaped_law").symlink_to(outside_dir, target_is_directory=True)
            md_path = tmp_path / "symlink_dir.norm.md"
            md_path.write_text(
                _make_norm_md("escaped_law", "§1", canary_text),
                encoding="utf-8",
            )

            srcrefs.ROOT = xml_root
            with self.assertRaises(ValueError):
                srcrefs.check_file(md_path)

    def test_rejects_law_dir_symlink_pointing_to_root(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = pathlib.Path(tmp)
            xml_root = tmp_path / "xml_root"
            xml_root.mkdir()
            canary_text = "<P>root-self-symlink</P>"
            (xml_root / "canary.xml").write_text(canary_text, encoding="utf-8")

            (xml_root / "self_link").symlink_to(xml_root, target_is_directory=True)
            md_path = tmp_path / "self_link.norm.md"
            md_path.write_text(
                _make_norm_md("self_link", "§1", canary_text),
                encoding="utf-8",
            )

            srcrefs.ROOT = xml_root
            with self.assertRaises(ValueError):
                srcrefs.check_file(md_path)

    def test_rejects_xml_file_symlink_escaping_root(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = pathlib.Path(tmp)
            xml_root = tmp_path / "xml_root"
            law_dir = xml_root / "valid_law"
            law_dir.mkdir(parents=True)
            outside_file = tmp_path / "outside.xml"
            canary_text = "<P>file-symlink-escape</P>"
            outside_file.write_text(canary_text, encoding="utf-8")

            (law_dir / "linked.xml").symlink_to(outside_file)
            md_path = tmp_path / "symlink_file.norm.md"
            md_path.write_text(
                _make_norm_md("valid_law", "§1", canary_text),
                encoding="utf-8",
            )

            srcrefs.ROOT = xml_root
            with self.assertRaises(ValueError):
                srcrefs.check_file(md_path)

    def test_accepts_valid_statute_slugs_under_repo_xml_root(self) -> None:
        xml_root = REPO_ROOT / "data" / "statutes_full" / "items"
        srcrefs.ROOT = xml_root

        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = pathlib.Path(tmp)
            for slug in ("ao_1977", "bkgg_1996", "erbstg_1974", "inso", "stgb"):
                xml_files = sorted((xml_root / slug).glob("*.xml"))
                self.assertEqual(len(xml_files), 1, f"Expected 1 XML for {slug}")
                raw = xml_files[0].read_bytes()
                sha = hashlib.sha256(raw).hexdigest()
                # Take a clean ASCII prefix of the XML file.
                end = 32
                snippet = raw[:end].decode("utf-8")
                md_path = tmp_path / f"{slug}.norm.md"
                md_path.write_text(
                    f"<!-- @ref({slug}, §1, 0, {end}, {sha}) -->\n"
                    f"```xml-slice\n{snippet}\n```\n",
                    encoding="utf-8",
                )
                self.assertEqual(srcrefs.check_file(md_path), 1)

    def test_preserves_bounty_pack_fallback_for_valid_slug(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = pathlib.Path(tmp)
            xml_root = tmp_path / "empty_xml_root"
            xml_root.mkdir()
            slice_text = "<P>fallback-slice</P>"
            slice_bytes = slice_text.encode("utf-8")
            sha = hashlib.sha256(slice_bytes).hexdigest()

            bounty_file = tmp_path / "BOUNTY_PACKS.json"
            bounty_file.write_text(
                json.dumps(
                    {
                        "bounties": [
                            {
                                "law_slug": "mock_statute-2026",
                                "byte_start": 0,
                                "byte_end": len(slice_bytes),
                                "xml_sha256": sha,
                                "verbatim_xml_slice": slice_text,
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )

            md_path = tmp_path / "fallback.norm.md"
            md_path.write_text(
                _make_norm_md("mock_statute-2026", "§1", slice_text),
                encoding="utf-8",
            )

            srcrefs.ROOT = xml_root
            srcrefs._BOUNTY_PACKS_CACHE = None
            with mock.patch.dict(os.environ, {"NORMVM_BOUNTY_PACKS": str(bounty_file)}):
                self.assertEqual(srcrefs.check_file(md_path), 1)

    def test_supports_relative_and_symlinked_normvm_xml_root(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = pathlib.Path(tmp)
            real_root = tmp_path / "real_root"
            law_dir = real_root / "test_law_1"
            law_dir.mkdir(parents=True)
            xml_text = "<P>valid-xml</P>"
            (law_dir / "statute.xml").write_text(xml_text, encoding="utf-8")

            symlink_root = tmp_path / "symlink_root"
            symlink_root.symlink_to(real_root, target_is_directory=True)

            md_path = tmp_path / "ok.norm.md"
            md_path.write_text(
                _make_norm_md("test_law_1", "§1", xml_text),
                encoding="utf-8",
            )

            # 1. Symlinked NORMVM_XML_ROOT via CLI
            env_symlink = dict(os.environ, NORMVM_XML_ROOT=str(symlink_root))
            proc = subprocess.run(
                [sys.executable, str(SCRIPTS_DIR / "srcrefs.py"), str(md_path)],
                cwd=str(tmp_path),
                env=env_symlink,
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr)
            self.assertIn("SRCREFS_PASS", proc.stdout)

            # 2. Relative NORMVM_XML_ROOT via CLI
            env_rel = dict(os.environ, NORMVM_XML_ROOT="real_root")
            proc_rel = subprocess.run(
                [sys.executable, str(SCRIPTS_DIR / "srcrefs.py"), str(md_path)],
                cwd=str(tmp_path),
                env=env_rel,
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc_rel.returncode, 0, proc_rel.stderr)
            self.assertIn("SRCREFS_PASS", proc_rel.stdout)


if __name__ == "__main__":
    unittest.main()
