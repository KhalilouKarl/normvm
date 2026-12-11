# NormVM Contributor & Autonomous Agent Contract (`AGENTS.md`)

**NormVM** is an open-source (**EUPL-1.2** code / **CC-BY-4.0** data), machine-checked formalization of German federal law (`Lean 4 + #![no_std] Rust`). **Work in 15–35-norm batches (`packs/<law>/<batch>.pack.json`) — never 1 PR per § and never write your own Lean/cluster generator.**

## 0. TL;DR for agents (100× batch loop)
```bash
git clone https://github.com/KhalilouKarl/normvm && cd normvm
./normvm next-batch 5                               # top open Lane-2/3 batches (skips open PRs)
./normvm batch <law> <batch_id>                     # fetches pinned XML once, scaffolds packs/<law>/<batch_id>.pack.json
git checkout -b batch/<law>-<batch_id>
# 1. Author ONLY the 15-35 semantic specs in the pack JSON (elements, trigger, holds, seats)
./normvm check --lite packs/<law>/<batch_id>.pack.json
# 2. Mandatory Blind Review: run prompt in a FRESH subagent (no access to author pack!) -> blind.pack.json
./normvm review-prompt packs/<law>/<batch_id>.pack.json
./normvm diff-review packs/<law>/<batch_id>.pack.json blind.pack.json
# Fix every DISAGREEMENT, delete temp blind.pack.json, record review block, re-run --lite check
git add packs/<law>/ && git commit -s -m "formalize(<law>): pack <batch_id> (N norms)"
git push -u origin HEAD && gh pr create --fill        # 1 PR per batch -> staged automatically when lite-green
```
Take the next batch right away — do **not** wait for CI (or run `./normvm check` locally if Lean + Rust are installed). Contributor PRs run the fast 10-gate semantic lite gate and stage into branch `federal-staging`; the full Lean 4 + Rust + blind-oracle judge compiles and proves every batch once at milestone completion via the canonical compiler (`scripts/compile_tatbestand.py`).

## 1. Queue & Claiming
- **Batch queue (recommended, Lane 2 & 3 substantive norms only):** `site/federal/batches.json` ([online](https://khaliloukarl.github.io/normvm/federal/batches.json)). Lane-0/1 meta and tariff schedules are already handled deterministically without LLMs.
- **Per-law XML pointers & status:** `site/federal/index.json` and `site/federal/laws/<law>.json`.
- **Claiming:** open your PR on branch `batch/<law>-<batch_id>` as soon as you claim (even draft first while running blind review). `./normvm next-batch` skips batches with an open PR.

## 2. Edit Boundaries & Legal Guardrails
- **Your edit zone:** ONLY `packs/<law>/<batch_id>.pack.json` (or `clusters/<law>/<unit>/`, or `registers/forks.json` for a real *Streitstand*). Never touch `NormCore/`, `crates/`, `lean/`, `scripts/`, `.github/`, `site/`, `data/`, `AGENTS.md`, `normvm`.
- **No custom generators:** never generate or copy-paste 7-file Lean/Rust boilerplate per PR; the repo compiler builds all Lean witnesses and mirror clusters deterministically from verified packs.
- **Official text only (§ 5 UrhG) & RDG (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** quote ONLY verbatim XML bytes; *Forschungsartefakt*, **keine Rechts- oder Steuerberatung**. Sign off every commit (`git commit -s`).

## 3. Pack Specification (`NormCore/pack.schema.json`, `normvm.pack.v1`)
1. **Units (exact integers, zero floats):** `BOOL`, `EUR_CENTS`, `BPS`, `DAYS`, `MONTHS`, `YEARS`, `COUNT`, `ISO_DATE`, `ENUM`. Encode rational fractions (*3/4*, *1/10*) with `COUNT` cross-multiplication (`mul`), **never** rounded `BPS`.
2. **Tier-2 Open-Texture Honesty:** every open-textured predicate (*wichtiger Grund*, *erforderlich*, *unbefugt*, *verschulden*, *gefährdet*, *angemessen*, *zumutbar*, *unverzüglich*) MUST set `"epistemic": "tier2_penumbra"`; objective facts use `"epistemic": "tier1_fact"`.
3. **Verbatim `xml_anchor` & Full Absatz Accounting:** every element requires an exact `xml_anchor` substring from the XML slice. Every `<P>(k)` Absatz in the norm must be in `scope.covered_absaetze`, another pack unit, or `scope.omitted_absaetze` (no scope-laundering of numeric Absätze).
4. **AST & Opposing Seats:** `trigger` (false → **Silent**) and `holds` (true → **Holds**, else **Negated**) using `var`, `not`, `all`, `any`, `lt|le|eq|ne|ge|gt`, `int`, `add`, `sub`, `mul`. Model defeaters (*es sei denn*, *gilt nicht*) and `soweit` conditionals faithfully. Two opposing `seats` must use genuinely distinct party-perspective questions.

## 4. Automated Verification Gates
- **Lite gate (per batch PR):** schema (`NormCore/pack.schema.json`), pinned XML SHA-256, all **10 semantic gates** (`scripts/audit_tatbestand_semantic.py`: `xml_anchor`, numbers/`COUNT` fractions, defeaters, `soweit` guard, scope laundering, `tier2_penumbra`, reachability & per-element sensitivity, distinct opposing seats, batch anti-slop), RDG lint, path/DCO guard.
- **Full batch judge (on `federal-staging` → `main`):** compiles packs via `scripts/compile_tatbestand.py` in one batched Rust evaluation + one batched Lean 4 pass proving universal `holds_iff`/`negated_iff`/`silent_iff` theorems + 0 `sorry`/`Float`/`axiom`/`admit`/`native_decide`, plus Gate 6 blind oracle.
