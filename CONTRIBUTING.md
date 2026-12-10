# Contributing to NormVM

NormVM code is licensed under the **European Union Public Licence v. 1.2 (`EUPL-1.2`)** ([`LICENSE`](LICENSE), [`NOTICE`](NOTICE)), and its datasets, defect ledgers, and showcase articles are licensed under **`CC-BY-4.0`** ([`LICENSE-DATA`](LICENSE-DATA), [`CITATION.cff`](CITATION.cff))—the EU/German public-sector standard (`openCode.de` / BMI) that preserves mandatory attribution and SaaS reciprocity without requiring a Contributor License Agreement (CLA).

> **Mandatory Scope & Compliance Notice (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`):**  
> NormVM is an open-source formal verification and statutory research artifact (*Forschungsartefakt*). Contributions provide **keine Rechts- oder Steuerberatung** (**no individualized legal or tax advice** under `§ 2 RDG` or `§§ 2, 5 StBerG`) and establish no professional confidentiality relationship under `§ 203 StGB`. Quote ONLY official statutory texts under `§ 5 UrhG`.

---

## 1. Fastest Way to Help (Human or AI Agent)

### Automated Agent Workflow (1 Line)
Point any coding agent at our live machine-readable onboarding file:

```text
Read https://khaliloukarl.github.io/normvm/join.txt and follow it.
```

The agent reads the live priority queue (`queue.json`), picks or claims an open statutory pack (`/b/<id>/agent.txt`), writes the Lean 4 + Rust specification inside `clusters/<law>/<sinneinheit>/`, and verifies locally with a single command before opening a PR.

### Human & Jurist Workflow (3 Steps)
1. **Pick a block** from [`bounties/BOUNTY_PACKS.json`](bounties/BOUNTY_PACKS.json) or open a GitHub issue comment `/claim` to hold a 24-hour soft lease.
2. **Author inside `clusters/<law>/<sinneinheit>/`** (1 statutory unit = 1 directory, `manifest.json` + verbatim XML quotes in `literate.norm.md` + Lean 4 rules/witnesses in `core.lean` + opposing party perspective forms in `seats/`).
3. **Run one verification command locally** (or `bash scripts/verify_public.sh` for core changes) and open a pull request with a DCO `Signed-off-by:` commit trailer:

```bash
./normvm check clusters/<law>/<sinneinheit>
```

---

## 2. Hard Engineering Invariants

1. **Zero Floating-Point Arithmetic:** Monetary, basis-point, and calendar calculations in `lean/NormVM/*.lean`, `clusters/`, and `crates/normvm-core/src/` MUST use exact integer types (`Int`/`Nat`/`BitVec 128` in Lean 4; `i64`/`i128` in `#![no_std]` Rust). `Float`, `f32`, and `f64` are strictly rejected.
2. **Zero Proof Shortcuts:** Every Lean 4 theorem and witness must verify cleanly with `0 sorry`, `0 admit`, `0 axiom`, and `0 native_decide`.
3. **Three-Valued & Non-Vacuous Verification:** Statutory verdicts distinguish `Holds | Negated | Silent` (`StatutoryVerdict`) and require non-empty boundary/premise-flipping witnesses (`NonVacuity`) so no rule vacuously succeeds.
4. **Verbatim `§ 5 UrhG` Grounding:** All statutory citations must match the pinned XML byte-for-byte via `scripts/srcrefs.py`; never copy third-party commentary. Contested court/doctrinal splits belong in `registers/forks.json`.
5. **Opposing-Seat Mirror Invariance:** Party-specific forms in `seats/*.json` must project identical underlying facts identically onto the neutral kernel (`cargo test ... --test mirror_tests`).
6. **Zero Telemetry (`connect-src 'none'`):** All HTML/WASM tools under `site/` run offline with zero outbound network connections and pass `scripts/lint_rdg_stberg.py`.

---

## 3. Licensing & Developer Certificate of Origin (DCO)

- All software source code in this repository is licensed under **`EUPL-1.2`** ([`LICENSE`](LICENSE), [`NOTICE`](NOTICE)); datasets, defect ledgers, fixtures, and showcase articles are licensed under **`CC-BY-4.0`** ([`LICENSE-DATA`](LICENSE-DATA), [`CITATION.cff`](CITATION.cff)); verbatim statutory XML excerpts are public domain under `§ 5 Abs. 1 UrhG`.
- **No CLA required:** Every contributor signs off commits under the standard Linux Foundation **Developer Certificate of Origin (DCO 1.1)** via `git commit -s` (`Signed-off-by: Name <email>`), affirming that you have the right to submit code under `EUPL-1.2` and data/docs under `CC-BY-4.0`.
