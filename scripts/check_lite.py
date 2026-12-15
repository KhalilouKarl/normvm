#!/usr/bin/env python3
"""Toolchain-free structural gate for one cluster (used by `./normvm check --lite <dir>`)."""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
from audit_lean import audit_directory  # noqa: E402
from verify_mirror_seats import load_manifest_validator, validate_manifest  # noqa: E402


CMP = {"lt": lambda a, b: a < b, "le": lambda a, b: a <= b, "eq": lambda a, b: a == b,
       "ne": lambda a, b: a != b, "ge": lambda a, b: a >= b, "gt": lambda a, b: a > b}
I64 = (-(2**63), 2**63 - 1)


def _one(e: dict):
    assert isinstance(e, dict) and len(e) == 1, f"expression must have exactly one key: {e!r}"
    return next(iter(e.items()))


def ev_int(e, env: dict, kinds: dict) -> int:
    k, a = _one(e)
    if k == "var":
        assert kinds.get(a) not in (None, "BOOL"), f"'{a}' is not an integer element"
        v = env[a]
    elif k == "int":
        assert isinstance(a, int) and not isinstance(a, bool), "'int' expects an integer literal"
        v = a
    elif k in ("add", "sub", "mul"):
        assert isinstance(a, list) and len(a) == 2, f"'{k}' expects 2 operands"
        x, y = ev_int(a[0], env, kinds), ev_int(a[1], env, kinds)
        v = x + y if k == "add" else x - y if k == "sub" else x * y
    else:
        raise AssertionError(f"unknown integer operator '{k}'")
    assert I64[0] <= v <= I64[1], "integer overflow (checked i64 in kernel)"
    return v


def ev_bool(e, env: dict, kinds: dict) -> bool:
    """Python mirror of crates/normvm-core/src/tatbestand.rs (fast pre-check; Rust + Lean stay authoritative)."""
    if isinstance(e, bool):
        return e
    k, a = _one(e)
    if k == "var":
        assert kinds.get(a) == "BOOL", f"'{a}' is not a BOOL element"
        return bool(env[a])
    if k == "not":
        return not ev_bool(a, env, kinds)
    if k in ("all", "any"):
        vals = [ev_bool(x, env, kinds) for x in a]
        return all(vals) if k == "all" else any(vals)
    if k in CMP:
        assert isinstance(a, list) and len(a) == 2, f"'{k}' expects 2 operands"
        return CMP[k](ev_int(a[0], env, kinds), ev_int(a[1], env, kinds))
    raise AssertionError(f"unknown boolean operator '{k}'")


def verdict(tb: dict, env: dict) -> str:
    kinds = {e["id"]: e["kind"] for e in tb["elements"]}
    if "trigger" in tb and tb["trigger"] is not None and not ev_bool(tb["trigger"], env, kinds):
        return "Silent"
    return "Holds" if ev_bool(tb["holds"], env, kinds) else "Negated"


def main(cdir: pathlib.Path, strict_semantic: bool = False) -> int:
    rdg = json.loads((ROOT / "NormCore/rdg_banner.json").read_text(encoding="utf-8"))
    m = validate_manifest(cdir, list(rdg.get("forbidden_advice_terms", [])), load_manifest_validator())
    tb = m.get("tatbestand")
    if tb:
        ids = [e["id"] for e in tb["elements"]]
        kinds = [e["kind"] for e in tb["elements"]]
        assert [i["name"] for i in m["ui_calculator"]["inputs"]] == ids, \
            "ui_calculator.inputs names must equal tatbestand element ids (same order)"
        assert [i["unit_kind"] for i in m["ui_calculator"]["inputs"]] == kinds, \
            "ui_calculator.inputs unit_kinds must equal tatbestand element kinds (same order)"
        for s in m["seats"]:
            seat = json.loads((cdir / s["path"]).read_text(encoding="utf-8"))
            assert seat["cli_tool"] == "eval_tatbestand_v1", f"seat {s['party_id']}: cli_tool must be eval_tatbestand_v1"
            assert sorted(r["core_field"] for r in seat["field_mappings"]) == sorted(ids), \
                f"seat {s['party_id']}: core_fields must equal element ids"
        cases = json.loads((cdir / "tests/mirror_cases.json").read_text(encoding="utf-8"))["cases"]
        assert {c.get("expected_verdict") for c in cases} >= {"Holds", "Negated", "Silent"}, \
            "mirror_cases needs at least one Holds, one Negated and one Silent case"
        for c in cases:
            assert sorted(c["input"]) == sorted(ids), f"case {c.get('id')}: input keys must equal element ids"
            got = verdict(tb, c["input"])
            assert got == c["expected_verdict"], f"case {c.get('id')}: expected_verdict {c['expected_verdict']} but spec gives {got}"
        exp = cdir / tb.get("lean_file", "export.lean")
        assert exp.is_file(), f"missing {exp.name}"
        assert tb["lean_verdict_fn"].rsplit(".", 1)[-1] in exp.read_text(encoding="utf-8"), \
            f"{exp.name} does not define {tb['lean_verdict_fn']}"
    _, _, lean_violations = audit_directory(cdir)
    if lean_violations:
        first = lean_violations[0]
        raise AssertionError(
            f"forbidden token '{first['token']}' in {first['file']}:{first['line']}:{first['column']}"
        )
    if strict_semantic and tb:
        from audit_tatbestand_semantic import audit_cluster_dir

        sem = audit_cluster_dir(cdir, strict=True)
        assert sem["ok"], "; ".join(sem["errors"])
    print(f"LITE_STRUCTURE_PASS {m['cluster_id']} protocol={'tatbestand.v1' if tb else 'legacy'}")
    return 0


if __name__ == "__main__":
    import argparse

    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("cluster_dir", type=pathlib.Path)
    ap.add_argument("--strict-semantic", action="store_true")
    a = ap.parse_args()
    try:
        raise SystemExit(main(a.cluster_dir.resolve(), strict_semantic=a.strict_semantic))
    except Exception as exc:
        print(f"LITE_STRUCTURE_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
