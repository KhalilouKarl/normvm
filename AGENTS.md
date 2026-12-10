# NormVM Contributor & Autonomous Agent Contract (`AGENTS.md`)

**NormVM** is an open-source (**EUPL-1.2** code / **CC-BY-4.0** data & showcase), machine-checked formal verification and statutory audit project for German federal, state, and EU law (`Lean 4 + #![no_std] Rust + WebAssembly`).

## 1. Pick Up Work in 60 Seconds
- **Automated Agents:** Read [`join.txt`](https://khaliloukarl.github.io/normvm/join.txt) (`DE`: [`de/join.txt`](https://khaliloukarl.github.io/normvm/de/join.txt)) and the machine-readable priority queue [`queue.json`](https://khaliloukarl.github.io/normvm/queue.json), or pick any pack in [`bounties/BOUNTY_PACKS.json`](bounties/BOUNTY_PACKS.json) and follow its dedicated `/b/<id>/agent.txt` brief.
- **Human Contributors & Jurists:** Pick a block from `bounties/`, optionally post `/claim` on the corresponding GitHub issue for a 24-hour soft lock, implement inside `clusters/<law>/<sinneinheit>/`, and run one local check command before opening a PR.

## 2. Edit Boundaries & Legal Guardrails
- **Your Edit Zone:** Edit ONLY your claimed unit folder `clusters/<law>/<sinneinheit>/` (or `clusters/bridges/<a_x_b>/`) and, when documenting a genuine appellate/doctrinal split (*Streitstand*), `registers/forks.json`.
- **Locked Kernel & CI Files:** Do NOT modify `NormCore/`, `lean/NormVM/`, `crates/normvm-core/`, `scripts/`, `.github/`, `AGENTS.md`, `CLAUDE.md`, `normvm`, or `data/verified_statutes_registry.json`.
- **Official Statutory Text Only (`§ 5 UrhG`):** Quote ONLY verbatim official text from pinned XML (`data/statutes_full/items/` or `BOUNTY_PACK.json`). Never paste third-party commentary.
- **No Legal or Tax Advice (`§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB`):** NormVM is a formal scientific research artifact (*Forschungsartefakt*). UI labels and seat descriptions provide **no individualized legal or tax advice** (**keine Rechts- oder Steuerberatung**) and establish no confidentiality duty under `§ 203 StGB`.
- **Open-Source Licensing (`EUPL-1.2` + `CC-BY-4.0` + DCO):** Code contributions are submitted under `EUPL-1.2` (`LICENSE`) and data/documentation contributions under `CC-BY-4.0` (`LICENSE-DATA`) with a standard commit sign-off (`git commit -s` -> `Signed-off-by: Name <email>`). No CLA is required.

## 3. Required Deliverables Inside `clusters/<law>/<sinneinheit>/`
1. `manifest.json` — valid against `NormCore/manifest.schema.json` (`EUR_CENTS_AND_ISO8601_ONLY`, 3-valued `StatutoryVerdict`, `rdg_banner_required: true`, `>= 2` opposing party seats, `"status": "verified-auto"`).
2. `literate.norm.md` — side-by-side statutory specification ending with the mandatory `§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB` disclosure and verbatim XML byte slices:
   ```markdown
   <!-- @ref(law_slug, § X Abs. Y, 123, 456, <64-hex-sha256>) -->
   ```xml-slice
   <exact UTF-8 bytes from pinned XML>
   ```
   ```
3. `core.lean` & `export.lean` — Lean 4 proof importing `NormVM.DeonticCore` (`0 sorry`, `0 Float`, `0 axiom`, `0 admit`, `0 native_decide`). Must prove non-empty witness theorems for:
   - `StatutoryVerdict.holds` (`Holds`),
   - `StatutoryVerdict.negated` (`Negated`),
   - exact numeric/calendar boundary transition (`boundary_witness` at threshold `x` vs `x + 1`).
4. `seats/<party_a>.json` & `seats/<party_b>.json` — opposing-party question mappings projecting identically onto the neutral kernel.
5. `tests/mirror_cases.json` — deterministic boundary & seat-equivalence test fixtures (`>= 6` cases).
6. **Contested Doctrine (*Streitstand*):** Record recognized appellate/doctrinal splits in `registers/forks.json` rather than silently hardcoding one interpretation.

## 4. Single Local Check Command
```bash
./normvm check clusters/<law>/<sinneinheit>
```
Exits `0` after checking edit scope, `§ 5 UrhG` XML byte-slice hashes (`srcrefs.py`), Lean 4 witnesses, Rust↔Lean 3-state differential & seat-mirror parity, schema conformance, and `connect-src 'none'` safety.
