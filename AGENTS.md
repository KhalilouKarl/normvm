# NormVM Contributor & Autonomous Agent Contract (`AGENTS.md`)

Welcome to NormVM — an open-source, formally verified index and statutory execution suite for German & EU law (`Lean 4 + #![no_std] Rust + Z3`).

## 1. Strict Workspace & Safety Boundaries
- **Your Edit Zone:** Edit ONLY your claimed task folder `clusters/<law>/<sinneinheit>/` (or `clusters/bridges/<a_x_b>/`) and, ONLY when logging an authenticated statutory ambiguity, `registers/forks.json`.
- **Do NOT Modify:** `NormCore/`, `lean/NormVM/`, `crates/normvm-core/`, `scripts/`, `.github/`, `AGENTS.md`, `CLAUDE.md`, `normvm`, or `data/verified_statutes_registry.json`. PRs touching core or CI files are rejected automatically.
- **Official Text Only (`§ 5 UrhG`):** Quote ONLY verbatim official statutes/regulations pinned in `data/statutes_full/items/` or `BOUNTY_PACK.json`. Never paste third-party commentary.
- **No Legal Advice (`§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB`):** NormVM is an open-source scientific *research artifact*. Every UI field and seat description provides **no legal or tax advice**, establishes no client confidentiality duty under `§ 203 StGB`, and describes statutory scenario rules strictly in neutral research terms.

## 2. Required Deliverables Inside `clusters/<law>/<sinneinheit>/`
1. `manifest.json` — valid against `NormCore/manifest.schema.json` (`EUR_CENTS_AND_ISO8601_ONLY`, `StatutoryVerdict`, `rdg_banner_required: true`, `>= 2` opposing seats, `"status": "verified-auto"`).
2. `literate.norm.md` — concise German/English specification ending with the mandatory `§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB` non-advice research-artifact disclosure and verbatim `@ref(law, norm, byte_start, byte_end, xml_sha256)` fenced XML slices:
   ```markdown
   <!-- @ref(law_slug, § X Abs. Y, 123, 456, <64-hex-sha256>) -->
   ```xml-slice
   <exact UTF-8 bytes from pinned XML>
   ```
   ```
3. `core.lean` & `export.lean` — Lean 4 specification importing `NormVM.DeonticCore` (`0 sorry`, `0 Float`, `0 axiom`, `0 native_decide`). MUST prove non-empty witness theorems for:
   - `StatutoryVerdict.holds` (`Holds`),
   - `StatutoryVerdict.negated` (`Negated`),
   - boundary transition (`boundary_witness` across threshold `x` vs `x + 1`).
   *(Do not return `StatutoryVerdict.silent` for statutory cases explicitly covered by the text.)*
4. `seats/<party_a>.json` & `seats/<party_b>.json` — two opposing party perspective schemas projecting identical underlying facts identically onto the neutral kernel inputs.
5. `tests/mirror_cases.json` — deterministic boundary & seat-equivalence test fixtures (`>= 6` cases covering `Holds`, `Negated`, `Silent`, and exact cent/day thresholds).
6. **Doctrinal Splits (`Streitstand`):** If official text or court precedent yields two recognized interpretations, record both readings in `registers/forks.json` rather than silently hardcoding one.

## 3. Single Local Verification Loop
Run one command locally before opening your PR:
```bash
./normvm check clusters/<law>/<sinneinheit>
```
A green exit checks: path scope, verbatim `srcrefs.py` XML slices, Lean 4 compilation + non-emptiness witnesses, Rust differential/mirror parity, schema compliance, and offline CSP safety. Include `Signed-off-by: Name <email>` (DCO) in commits.
