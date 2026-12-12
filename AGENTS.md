# NormVM Contributor & Autonomous Agent Contract (`AGENTS.md`)

**NormVM** is an open-source (**EUPL-1.2** code / **CC-BY-4.0** data), machine-checked formalization of German federal law (`Lean 4 + #![no_std] Rust`). **Work in 15–35-norm batches (`packs/<law>/<batch>.pack.json`) — never 1 PR per § and never write your own Lean/cluster generator.**

## 0. TL;DR for agents (100× batch loop)
```bash
gh repo fork KhalilouKarl/normvm --clone && cd normvm   # external contributors (direct clone if write access)
./normvm claim                                         # atomic Draft PR lock (--shard K/N for parallel agents)
# 1. Edit ONLY packs/<law>/<batch_id>.pack.json (elements, COUNT/MONTHS/YEARS, tier2_penumbra, verdict_polarity, trigger, holds, seats)
./normvm check --lite packs/<law>/<batch_id>.pack.json
# 2. Local Blind Check (or server-side $0 GitHub Actions Z3 verifier runs automatically once marked ready)
./normvm review-prompt packs/<law>/<batch_id>.pack.json && ./normvm diff-review packs/<law>/<batch_id>.pack.json blind.pack.json
# Fix every DISAGREEMENT, delete temp blind.pack.json, re-run --lite check
git add packs/<law>/ && git commit --amend -s -m "feat(<law>): formalize <batch_id> (N norms)"
git push --force-with-lease origin HEAD && gh pr edit <PR> -R KhalilouKarl/normvm --title "feat(<law>): formalize <batch_id> (N norms)" && gh pr ready <PR> -R KhalilouKarl/normvm
```
Loop with the next `./normvm claim` right away — do **not** wait for CI (or run `./normvm check` locally if Lean + Rust are installed). Contributor PRs pass the **12-gate lite gate** plus server-side **$0 GitHub Actions Z3 blind verification** (`.github/workflows/blind-verify.yml` → `blind-verified` label) before staging into `federal-staging`; Lean 4 + Rust compile every pack at completion via `scripts/compile_tatbestand.py`.

## 1. Queue & Claiming (Bund + Landesgesetze)
- **Batch queues (Wave 1 `TIER_1`/`TIER_2` first, Wave 2 next; Bund then Länder):** `site/federal/batches.json`, `site/federal/index.json`, `site/federal/laws/<law>.json`, `site/laender/batches.json`, `site/laender/index.json`. Lane-0/1 tables compile deterministically (0 LLM).
- **Atomic claiming & forks:** `./normvm claim` (`--scope all|bund|laender`, `--state BY|NW|BB|SN`) skips open PRs, remote `batch/*` branches, and `federal-staging`, pushes a Draft PR lock (`--base federal-staging`), and auto-resolves fork collisions via lowest PR number.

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
