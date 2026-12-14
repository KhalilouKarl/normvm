#!/usr/bin/env python3
"""NormVM Tatbestand Protocol v1 — Lean 4 <-> Rust equivalence judge for contributor clusters.

A cluster opts in by adding `manifest.json -> tatbestand`:

    "tatbestand": {
      "protocol": "normvm.tatbestand.v1",
      "lean_verdict_fn": "NormVM.Clusters.VwvfgS35.Export.evalVerdict",
      "lean_file": "export.lean",
      "elements": [ {"id": "sovereign_measure", "kind": "BOOL", "label_de": "...", "label_en": "..."}, ... ],
      "trigger": {"var": "sovereign_measure"},
      "holds":   {"all": [{"var": "sovereign_measure"}, {"var": "by_authority"}, ...]}
    }

`lean_verdict_fn` takes one positional argument per element, in `elements` order
(BOOL -> `Bool`, every integer kind -> `Int`), and returns `NormVM.DeonticCore.StatutoryVerdict`.

This judge:
  1. evaluates the spec with the trusted Rust kernel (`normvm-cli` tool `eval_tatbestand_v1`)
     on an exhaustive Boolean sweep (+ integer boundary values c-1, c, c+1 of every literal),
  2. machine-checks in Lean 4 that `lean_verdict_fn` returns the SAME verdict on every vector
     (`example : f ... = .v := by decide`, compiled with `lake env lean`),
  3. checks every `tests/mirror_cases.json` case's `expected_verdict` against the kernel,
  4. checks ui_calculator inputs and both seats cover exactly the declared elements.

Usage:
    python3 scripts/verify_tatbestand.py                      # all protocol clusters
    python3 scripts/verify_tatbestand.py clusters/vwvfg/s35_verwaltungsakt
    python3 scripts/verify_tatbestand.py --no-lean ...        # skip step 2 (no Lean toolchain)
    python3 scripts/verify_tatbestand.py --self-test
"""
from __future__ import annotations

import argparse
import datetime
import itertools
import json
import pathlib
import random
import subprocess
import sys
import tempfile
from typing import Any

ROOT = pathlib.Path(__file__).resolve().parent.parent
PROTOCOL = "normvm.tatbestand.v1"
TOOL = "eval_tatbestand_v1"
INT_KINDS = {"EUR_CENTS", "BPS", "DAYS", "MONTHS", "YEARS", "COUNT", "ISO_DATE", "ENUM"}
MAX_VECTORS = 1024
VERDICT_LEAN = {"Holds": "holds", "Negated": "negated", "Silent": "silent"}


def is_protocol(manifest: dict[str, Any]) -> bool:
    tb = manifest.get("tatbestand")
    return isinstance(tb, dict) and tb.get("protocol") == PROTOCOL


def _int_literals(expr: Any, out: set[int]) -> None:
    if isinstance(expr, dict):
        for k, v in expr.items():
            if k == "int" and isinstance(v, int) and not isinstance(v, bool):
                out.add(v)
            else:
                _int_literals(v, out)
    elif isinstance(expr, list):
        for x in expr:
            _int_literals(x, out)


def _parse_iso_date_val(v: int) -> datetime.date | None:
    y, m, d = v // 10000, (v // 100) % 100, v % 100
    if not (1800 <= y <= 2999):
        return None
    try:
        return datetime.date(y, m, d)
    except ValueError:
        return None


def _step_iso_date(v: int, delta: int) -> int | None:
    dt_v = _parse_iso_date_val(v)
    if dt_v is None:
        return None
    nxt = dt_v + datetime.timedelta(days=delta)
    return nxt.year * 10000 + nxt.month * 100 + nxt.day


def require_int_bounds(el: dict[str, Any]) -> tuple[int, int]:
    """Validate and return integer (min, max) bounds for a non-BOOL element."""
    eid = el.get("id", "?")
    kind = el.get("kind", "?")
    lo_raw = el.get("min")
    hi_raw = el.get("max")
    if isinstance(lo_raw, bool) or not isinstance(lo_raw, int) or isinstance(hi_raw, bool) or not isinstance(hi_raw, int):
        raise ValueError(
            f"non-BOOL element '{eid}' (kind={kind}) requires integer 'min' and 'max' bounds "
            f"(got min={lo_raw!r}, max={hi_raw!r})"
        )
    lo, hi = int(lo_raw), int(hi_raw)
    if lo > hi:
        raise ValueError(f"non-BOOL element '{eid}' (kind={kind}) has min={lo} > max={hi}")
    return lo, hi


def generate_vectors(spec: dict[str, Any], extra: list[dict[str, Any]] | None = None,
                     cap: int = MAX_VECTORS, seed: int = 20261211) -> list[dict[str, Any]]:
    """Exhaustive Boolean x integer-boundary sweep (deterministic sample above `cap`)."""
    lits: set[int] = set()
    _int_literals(spec.get("trigger"), lits)
    _int_literals(spec.get("holds"), lits)
    domains: list[list[Any]] = []
    for el in spec["elements"]:
        if el["kind"] == "BOOL":
            domains.append([False, True])
        elif el["kind"] == "ISO_DATE":
            lo, hi = require_int_bounds(el)
            cand: set[int] = set()
            for b in (lo, hi):
                if _parse_iso_date_val(b) is not None:
                    cand.add(b)
            for c in lits:
                for delta in (-1, 0, 1):
                    d = _step_iso_date(c, delta)
                    if d is not None and lo <= d <= hi:
                        cand.add(d)
            if not cand:
                cand.add(lo)
            domains.append(sorted(cand))
        else:
            lo, hi = require_int_bounds(el)
            cand = {lo, hi}
            for c in lits:
                for d in (c - 1, c, c + 1):
                    if lo <= d <= hi:
                        cand.add(d)
            domains.append(sorted(cand))
    ids = [el["id"] for el in spec["elements"]]
    total = 1
    for d in domains:
        total *= len(d)
    if total <= cap:
        combos = list(itertools.product(*domains))
    else:
        rng = random.Random(seed)
        seen: set[tuple] = set()
        combos = [tuple(d[0] for d in domains), tuple(d[-1] for d in domains)]
        seen.update(combos)
        while len(combos) < cap:
            c = tuple(rng.choice(d) for d in domains)
            if c not in seen:
                seen.add(c)
                combos.append(c)
    vectors = [dict(zip(ids, c)) for c in combos]
    for x in extra or []:
        if x not in vectors:
            vectors.append(dict(x))
    return vectors


def run_kernel(cli_bin: pathlib.Path, spec: dict[str, Any], inputs: list[dict[str, Any]]) -> list[dict[str, Any]]:
    payload = "\n".join(json.dumps({"tool": TOOL, "arguments": {"spec": spec, "input": x}}) for x in inputs) + "\n"
    proc = subprocess.run([str(cli_bin), "--json"], input=payload, text=True, capture_output=True, check=True)
    out = []
    for line in proc.stdout.strip().splitlines():
        if not line.strip():
            continue
        parsed = json.loads(line)
        if not parsed.get("ok"):
            raise RuntimeError(f"kernel rejected spec/input: {parsed.get('error', parsed)}")
        out.append(parsed["result"])
    if len(out) != len(inputs):
        raise RuntimeError(f"expected {len(inputs)} kernel results, got {len(out)}")
    return out


def _lean_arg(el: dict[str, Any], v: Any) -> str:
    if el["kind"] == "BOOL":
        return "true" if v else "false"
    iv = int(v)
    return f"({iv} : Int)" if iv >= 0 else f"(({iv}) : Int)"


def lean_equivalence(cdir: pathlib.Path, spec: dict[str, Any], vectors: list[dict[str, Any]],
                     verdicts: list[str], lean_dir: pathlib.Path) -> None:
    fn = spec["lean_verdict_fn"]
    src = (cdir / spec.get("lean_file", "export.lean")).read_text(encoding="utf-8")
    lines = [src, "", "-- AUTO-GENERATED by scripts/verify_tatbestand.py: Lean <-> Rust kernel equivalence"]
    for vec, verdict in zip(vectors, verdicts):
        args = " ".join(_lean_arg(el, vec[el["id"]]) for el in spec["elements"])
        lines.append(f"example : {fn} {args} = NormVM.DeonticCore.StatutoryVerdict.{VERDICT_LEAN[verdict]} := by decide")
    with tempfile.NamedTemporaryFile("w", suffix=".lean", dir=lean_dir, delete=False, encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")
        tmp = pathlib.Path(fh.name)
    try:
        proc = subprocess.run(["lake", "env", "lean", tmp.name], cwd=lean_dir, capture_output=True, text=True)
        if proc.returncode != 0:
            msg = (proc.stdout + proc.stderr).strip().splitlines()
            raise AssertionError(
                f"{cdir}: Lean `{fn}` disagrees with the Rust kernel (or fails to compile):\n  "
                + "\n  ".join(msg[:25])
            )
    finally:
        tmp.unlink(missing_ok=True)


def verify_cluster(cdir: pathlib.Path, cli_bin: pathlib.Path, use_lean: bool, lean_dir: pathlib.Path) -> str:
    manifest = json.loads((cdir / "manifest.json").read_text(encoding="utf-8"))
    if not is_protocol(manifest):
        return ""
    spec = manifest["tatbestand"]
    for key in ("lean_verdict_fn", "elements", "holds"):
        assert key in spec, f"{cdir}: tatbestand.{key} is required"
    ids = [el["id"] for el in spec["elements"]]
    for el in spec["elements"]:
        assert el.get("kind") == "BOOL" or el.get("kind") in INT_KINDS, f"{cdir}: element {el.get('id')}: bad kind"
        assert el.get("label_de") and el.get("label_en"), f"{cdir}: element {el['id']} needs label_de and label_en"

    calc = manifest["ui_calculator"]
    assert calc["cli_tool"] == TOOL, f"{cdir}: protocol clusters must set ui_calculator.cli_tool = '{TOOL}'"
    assert [i["name"] for i in calc["inputs"]] == ids, (
        f"{cdir}: ui_calculator.inputs names must equal tatbestand element ids in order: {ids}"
    )
    for seat_meta in manifest["seats"]:
        seat = json.loads((cdir / seat_meta["path"]).read_text(encoding="utf-8"))
        assert seat["cli_tool"] == TOOL, f"{cdir}: seat {seat['party_id']} cli_tool must be '{TOOL}'"
        assert sorted(r["core_field"] for r in seat["field_mappings"]) == sorted(ids), (
            f"{cdir}: seat {seat['party_id']} core_fields must be exactly the tatbestand element ids"
        )

    mc = json.loads((cdir / "tests" / "mirror_cases.json").read_text(encoding="utf-8"))
    cases = mc["cases"]
    assert cases, f"{cdir}: tests/mirror_cases.json has no cases"
    case_inputs = [c["input"] for c in cases]
    case_results = run_kernel(cli_bin, spec, case_inputs)
    seen = set()
    for c, r in zip(cases, case_results):
        exp = c.get("expected_verdict")
        assert exp in VERDICT_LEAN, f"{cdir}: case {c.get('id')} needs expected_verdict Holds|Negated|Silent"
        got = r["statutory_verdict"]
        assert got == exp, f"{cdir}: case {c.get('id')}: kernel verdict {got} != expected_verdict {exp}"
        seen.add(got)
    assert seen == set(VERDICT_LEAN), (
        f"{cdir}: mirror_cases must contain at least one Holds, one Negated and one Silent case (got {sorted(seen)})"
    )

    vectors = generate_vectors(spec, extra=case_inputs)
    verdicts = [r["statutory_verdict"] for r in run_kernel(cli_bin, spec, vectors)]
    if use_lean:
        lean_equivalence(cdir, spec, vectors, verdicts, lean_dir)
    dist = {v: verdicts.count(v) for v in VERDICT_LEAN}
    return (f"{manifest['cluster_id']}:vectors={len(vectors)}:cases={len(cases)}:"
            f"H{dist['Holds']}/N{dist['Negated']}/S{dist['Silent']}:lean={'ok' if use_lean else 'skipped'}")


def self_test() -> int:
    spec = {
        "protocol": PROTOCOL,
        "elements": [
            {"id": "a", "kind": "BOOL"},
            {"id": "amount_cents", "kind": "EUR_CENTS", "min": 0, "max": 1_000_000},
        ],
        "trigger": {"var": "a"},
        "holds": {"ge": [{"var": "amount_cents"}, {"int": 50_000}]},
    }
    vecs = generate_vectors(spec)
    amounts = sorted({v["amount_cents"] for v in vecs})
    assert amounts == [0, 49_999, 50_000, 50_001, 1_000_000], amounts
    assert len(vecs) == 10
    big = {"protocol": PROTOCOL, "elements": [{"id": f"e{i}", "kind": "BOOL"} for i in range(14)],
           "holds": {"var": "e0"}}
    assert len(generate_vectors(big)) == MAX_VECTORS
    assert _lean_arg({"kind": "DAYS"}, -3) == "((-3) : Int)"
    for bad_kind in ("EUR_CENTS", "ISO_DATE"):
        try:
            generate_vectors({
                "protocol": PROTOCOL,
                "elements": [{"id": "x", "kind": bad_kind}],
                "holds": {"ge": [{"var": "x"}, {"int": 1}]},
            })
            raise AssertionError(f"expected ValueError for missing min/max on {bad_kind}")
        except ValueError:
            pass
    print(json.dumps({"status": "TATBESTAND_SELFTEST_PASS", "boundary_vectors": len(vecs)}))
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("clusters", nargs="*", type=pathlib.Path)
    ap.add_argument("--cli-bin", type=pathlib.Path, default=ROOT / "crates" / "target" / "release" / "normvm-cli")
    ap.add_argument("--lean-dir", type=pathlib.Path, default=ROOT / "lean")
    ap.add_argument("--no-lean", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    if not args.cli_bin.is_file():
        print(f"TATBESTAND_FAIL: build the kernel first: cargo build --release --manifest-path crates/Cargo.toml -p normvm-cli",
              file=sys.stderr)
        return 1
    dirs = [d.resolve() for d in args.clusters] or sorted(p.parent for p in (ROOT / "clusters").rglob("manifest.json"))
    reports = [r for r in (verify_cluster(d, args.cli_bin, not args.no_lean, args.lean_dir.resolve()) for d in dirs) if r]
    print("TATBESTAND_PASS " + (" ".join(reports) if reports else "(no protocol clusters)"))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"TATBESTAND_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
