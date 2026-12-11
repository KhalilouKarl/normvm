# NormVM Contributor & Autonomous Agent Contract (`AGENTS.md`)

**NormVM** is an open-source (**EUPL-1.2** code / **CC-BY-4.0** data), machine-checked formalization of German federal law (`Lean 4 + #![no_std] Rust`). **Work in 15–35-norm batches (`packs/<law>/<batch>.pack.json`) — never 1 PR per § and never write your own Lean/cluster generator.**

## 0. TL;DR for agents (100× batch loop)
```bash
git clone https://github.com/KhalilouKarl/normvm && cd normvm
./normvm next-batch 5                               # top open Wave-1 batches (TIER_1/2 numeric & penumbra first)
./normvm batch <law> <batch_id>                     # fetches pinned XML once, scaffolds packs/<law>/<batch_id>.pack.json
git checkout -b batch/<law>-<batch_id>
# 1. Author semantic specs in pack JSON (elements, COUNT/MONTHS/YEARS, tier2_penumbra, verdict_polarity, trigger, holds, seats)
./normvm check --lite packs/<law>/<batch_id>.pack.json
# 2. Local Blind Check (or server-side $0 GitHub Actions Z3 verifier runs automatically on open PRs)
./normvm review-prompt packs/<law>/<batch_id>.pack.json
./normvm diff-review packs/<law>/<batch_id>.pack.json blind.pack.json
# Fix every DISAGREEMENT, delete temp blind.pack.json, re-run --lite check
git add packs/<law>/ && git commit -s -m "formalize(<law>): pack <batch_id> (N norms)"
git push -u origin HEAD && gh pr create --fill        # 1 pack PR per batch -> staged when lite-green & blind-verified
```
Take the next batch right away — do **not** wait for CI (or run `./normvm check` locally if Lean + Rust are installed). Contributor pack PRs pass the **12-gate semantic lite gate** plus server-side **$0 GitHub Actions Z3 blind verification** (`.github/workflows/blind-verify.yml` → `blind-verified` label) before staging into `federal-staging`; Lean 4 + Rust compile every pack at completion via `scripts/compile_tatbestand.py`.

## 1. Queue & Claiming
- **Batch queue (Wave 1 `TIER_1`/`TIER_2` first, Wave 2 conditional rules next):** `site/federal/batches.json` ([online](https://khaliloukarl.github.io/normvm/federal/batches.json)). Lane-0/1 meta & tariff schedules compile deterministically (0 LLM).
- **Per-law XML pointers & status:** `site/federal/index.json` and `site/federal/laws/<law>.json`.
- **Claiming:** open your PR on branch `batch/<law>-<batch_id>` as soon as you claim (draft while polishing). `./normvm next-batch` skips open PRs.

## 2. Edit Boundaries & Legal Guardrails
- **Your edit zone:** ONLY `packs/<law>/<batch_id>.pack.json` (plus `registers/forks.json` for a real *Streitstand*). Never touch `NormCore/`, `crates/`, `lean/`, `scripts/`, `.github/`, `site/`, `data/`, `AGENTS.md`, `normvm`.
- **No custom generators:** never generate or copy-paste 7-file Lean/Rust boilerplate per PR; the repo compiler builds all Lean witnesses and mirror clusters deterministically from verified packs.
- **Official text only (§ 5 UrhG) & RDG (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** quote ONLY verbatim XML bytes; *Forschungsartefakt*, **keine Rechts- oder Steuerberatung**. Sign off every commit (`git commit -s`).

## 3. Pack Specification (`NormCore/pack.schema.json`, `normvm.pack.v1`)
1. **Units (exact integers, zero floats):** `BOOL`, `EUR_CENTS`, `BPS`, `DAYS`, `MONTHS`, `YEARS`, `COUNT`, `ISO_DATE`, `ENUM`. Encode person/member **counts** (*mehr als 20 Personen*) and rational fractions (*3/4*, *1/10*) with `COUNT` (`mul`), **never** rounded `BPS` or `BOOL`.
2. **Tier-2 Open-Texture Honesty:** every open-textured predicate (*wichtiger Grund*, *erforderlich*, *unbefugt*, *verschulden*, *gefährdet*, *angemessen*, *zumutbar*, *unverzüglich*, *sachdienlich*, *beeinträchtigt*) MUST set `"epistemic": "tier2_penumbra"`; objective facts use `"epistemic": "tier1_fact"`.
3. **Verbatim `xml_anchor`, Full Absatz Accounting & `verdict_polarity`:** quote exact XML substrings; account for every `<P>(k)` Absatz in `covered_absaetze`, another pack unit, or `omitted_absaetze`; set `scope.verdict_polarity` to `"positive_consequence"` or `"bar_or_exclusion"`.
4. **AST & Opposing Seats:** `trigger` (false → **Silent**) and `holds` (true → **Holds**, else **Negated**) using `var`, `not`, `all`, `any`, `lt|le|eq|ne|ge|gt`, `int`, `add`, `sub`, `mul` (no trivial ≤2-BOOL wrappers). Model defeaters & `soweit` conditionals; write genuinely distinct opposing `seats`.

## 4. Automated Verification Gates
- **Lite + Blind Z3 gates (per pack PR):** schema (`NormCore/pack.schema.json`), pinned XML SHA-256, all **12 semantic gates** (`scripts/audit_tatbestand_semantic.py`: `xml_anchor`, numbers/`COUNT`, defeaters, `soweit`, scope laundering, `tier2_penumbra`, sensitivity, opposing seats, anti-slop, `verdict_polarity`, anti-triviality) + zero-cost Z3 equivalence (`scripts/blind_verify_pack.py` → `blind-verified` label), RDG lint, path/DCO guard.
- **Full batch judge (`federal-staging` → `main`):** compiles verified packs via `scripts/compile_tatbestand.py` in batched Rust + Lean 4 (`holds_iff`/`negated_iff`/`silent_iff`, 0 `sorry`/`Float`/`axiom`/`admit`/`native_decide`), plus Gate 6 blind oracle.
