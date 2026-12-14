#!/usr/bin/env python3
"""Unit tests for hardened NormCore/pack.schema.json, defensive bounds checks, and gate-count drift guard."""
from __future__ import annotations

import copy
import json
import pathlib
import sys
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from audit_tatbestand_semantic import (  # noqa: E402
    SEMANTIC_GATE_COUNT,
    _check_expr_div_zero_z3,
    _check_penumbra_ambiguity_z3,
    _check_remedy_div_zero_z3,
    _make_self_test_pack,
)
from diff_review_pack import _build_z3_ctx  # noqa: E402
from validate_schemas import load_validator  # noqa: E402
from verify_architectural_invariants import (  # noqa: E402
    SEMANTIC_GATE_COUNT_FILES,
    check_semantic_gate_count_drift,
)
from verify_tatbestand import generate_vectors  # noqa: E402


class PackSchemaHardeningTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.validator = load_validator(ROOT / "NormCore" / "pack.schema.json")
        cls.base_pack, _ = _make_self_test_pack()
        cls.showcase_pack = json.loads(
            (ROOT / "examples" / "agg_v2_showcase.pack.json").read_text(encoding="utf-8")
        )

    def _errors(self, doc: dict) -> list[str]:
        return [e.message for e in self.validator.iter_errors(doc)]

    def test_valid_v1_and_v2_packs_pass(self) -> None:
        self.assertEqual(self._errors(self.base_pack), [])
        self.assertEqual(self._errors(self.showcase_pack), [])

    def test_invalid_ast_operators_rejected(self) -> None:
        p1 = copy.deepcopy(self.showcase_pack)
        p1["norms"][0]["trigger"] = {"xor": [{"var": "benachteiligungsverbot_verstoss"}]}
        self.assertTrue(self._errors(p1))

        p2 = copy.deepcopy(self.showcase_pack)
        p2["norms"][0]["holds"] = {"implies": [{"var": "benachteiligungsverbot_verstoss"}, True]}
        self.assertTrue(self._errors(p2))

        p3 = copy.deepcopy(self.showcase_pack)
        p3["norms"][0]["remedies"][0]["when_holds"] = {"pow": [{"int": 2}, {"int": 3}]}
        self.assertTrue(self._errors(p3))

        p4 = copy.deepcopy(self.showcase_pack)
        p4["norms"][0]["remedies"][0]["when_negated"] = {"div": [{"int": 10}, {"int": 2}]}
        self.assertTrue(self._errors(p4))

    def test_non_bool_missing_min_max_rejected(self) -> None:
        p_min = copy.deepcopy(self.base_pack)
        el = next(e for e in p_min["norms"][0]["elements"] if e["kind"] != "BOOL")
        del el["min"]
        self.assertTrue(self._errors(p_min))

        p_max = copy.deepcopy(self.base_pack)
        el2 = next(e for e in p_max["norms"][0]["elements"] if e["kind"] != "BOOL")
        del el2["max"]
        self.assertTrue(self._errors(p_max))

    def test_mirror_cases_input_rejects_float_and_nested_objects(self) -> None:
        p_float = copy.deepcopy(self.base_pack)
        p_float["norms"][0]["mirror_cases"] = [
            {"id": "mc_float", "expected_verdict": "Holds", "input": {"mitglieder_gesamt": 3.14}}
        ]
        self.assertTrue(self._errors(p_float))

        p_nested = copy.deepcopy(self.base_pack)
        p_nested["norms"][0]["mirror_cases"] = [
            {"id": "mc_nested", "expected_verdict": "Holds", "input": {"mitglieder_gesamt": {"val": 3}}}
        ]
        self.assertTrue(self._errors(p_nested))

    def test_wave_aware_norms_cardinality(self) -> None:
        for w in (1, 2):
            p = copy.deepcopy(self.base_pack)
            p["wave"] = w
            p["norms"] = []
            p["skip_norms"] = [
                {
                    "norm_id": "s1",
                    "enbez": "§ 1",
                    "reason": "meta_entry_force",
                    "note": "Inkrafttreten provision with no substantive rule.",
                }
            ]
            self.assertTrue(self._errors(p), f"Wave {w} empty pack must fail")

        p3_empty = copy.deepcopy(self.base_pack)
        p3_empty["wave"] = 3
        p3_empty["norms"] = []
        p3_empty.pop("skip_norms", None)
        self.assertTrue(self._errors(p3_empty))

        p3_ok = copy.deepcopy(p3_empty)
        p3_ok["skip_norms"] = [
            {
                "norm_id": "s1",
                "enbez": "§ 1",
                "reason": "meta_entry_force",
                "note": "Inkrafttreten provision with no substantive rule.",
            }
        ]
        self.assertEqual(self._errors(p3_ok), [])


class DefensiveBoundsTests(unittest.TestCase):
    def test_missing_min_max_raises_value_error_not_key_error(self) -> None:
        spec = {
            "elements": [
                {"id": "x", "kind": "COUNT"},
                {"id": "p", "kind": "BOOL", "epistemic": "tier2_penumbra"},
            ],
            "trigger": None,
            "holds": {"all": [{"var": "p"}, {"gt": [{"div_floor": [{"int": 10}, {"var": "x"}]}, {"int": 1}]}]},
        }
        with self.assertRaises(ValueError):
            generate_vectors(spec)
        with self.assertRaises(ValueError):
            _build_z3_ctx(spec["elements"])
        with self.assertRaises(ValueError):
            _check_penumbra_ambiguity_z3(spec, ["p"])
        with self.assertRaises(ValueError):
            _check_remedy_div_zero_z3(spec, {"div_floor": [{"int": 10}, {"var": "x"}]}, True)
        with self.assertRaises(ValueError):
            _check_expr_div_zero_z3(spec, spec["holds"])


class GateCountDriftTests(unittest.TestCase):
    def test_repo_has_zero_gate_count_drift(self) -> None:
        self.assertEqual(SEMANTIC_GATE_COUNT, 15)
        self.assertEqual(check_semantic_gate_count_drift(ROOT, SEMANTIC_GATE_COUNT), [])

    def test_drift_check_detects_stale_gate_count(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            tmp_root = pathlib.Path(td)
            for rel in SEMANTIC_GATE_COUNT_FILES:
                src = ROOT / rel
                dst = tmp_root / rel
                dst.parent.mkdir(parents=True, exist_ok=True)
                dst.write_text(src.read_text(encoding="utf-8"), encoding="utf-8")

            # Introduce stale gate count in one file
            vp = tmp_root / "scripts" / "verify_pack.py"
            vp.write_text(
                vp.read_text(encoding="utf-8").replace("15 semantic gates", "12 semantic gates", 1),
                encoding="utf-8",
            )
            errs = check_semantic_gate_count_drift(tmp_root, SEMANTIC_GATE_COUNT)
            self.assertTrue(any("scripts/verify_pack.py" in e and "12" in e for e in errs), errs)


if __name__ == "__main__":
    unittest.main()
