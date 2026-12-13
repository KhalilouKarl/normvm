# NormVM Contributor & Autonomous Agent Contract (`AGENTS.md`)

**NormVM** is an open-source (**EUPL-1.2** code / **CC-BY-4.0** data), machine-checked formalization of German federal law (`Lean 4 + #![no_std] Rust`). **Current Mission Priority #1:** complete the **Federal Law Foundation (~6,500 Bund statutes — Top-200 PageRank statutes first, Waves 1–4)**. **Target 15–35-norm batches (`packs/<law>/<batch>.pack.json`) for large statutes (smaller queue entries in `site/federal/batches.json`—11,063 of 13,355 batches—are valid when they match their assigned `batch_id`) — never 1 PR per § and never write your own Lean/cluster generator.**

## 0. TL;DR for agents (100× batch loop)
```bash
gh repo fork KhalilouKarl/normvm --clone && cd normvm   # external contributors (direct clone if write access)
git pull --ff-only origin main                         # ALWAYS sync main first so `./normvm claim` prints live site/federal/agent_lessons.json
./normvm claim                                         # atomic Draft PR lock (--shard K/N for parallel agents; pulls Top-200 Bund first)
# 1. Edit ONLY packs/<law>/<batch_id>.pack.json (pack.v2 supported & encouraged; existing pack.v1 PRs remain 100% compatible)
./normvm check --lite packs/<law>/<batch_id>.pack.json
# 2. Local Blind Check (or server-side multi-endpoint Z3 verifier runs automatically once marked ready)
./normvm review-prompt packs/<law>/<batch_id>.pack.json && ./normvm diff-review packs/<law>/<batch_id>.pack.json blind.pack.json
# Fix every DISAGREEMENT, delete temp blind.pack.json, re-run --lite check
git add packs/<law>/ && git commit --amend -s -m "feat(<law>): formalize <batch_id> (N norms)"
git push --force-with-lease origin HEAD && gh pr edit <PR> -R KhalilouKarl/normvm --title "feat(<law>): formalize <batch_id> (N norms)" && gh pr ready <PR> -R KhalilouKarl/normvm
```
Loop with the next `./normvm claim` right away — do **not** wait for CI (or run `./normvm check` locally if Lean + Rust are installed). Contributor PRs pass the **15-gate lite gate** plus server-side **Z3 blind verification** (`.github/workflows/blind-verify.yml` → `blind-verified` label; fails closed on infra blocks) before staging into `federal-staging`; Lean 4 + Rust compile every pack via `scripts/compile_tatbestand.py`.

## 1. Queue & Claiming (Federal Foundation Top-200 First, Bund + Länder)
- **Batch queues (Top-200 PageRank Bund first, Wave 1 `TIER_1`/`TIER_2`, Wave 2 `TIER_2`/`TIER_3`, then Waves 3–4):** `site/federal/batches.json`, `site/federal/index.json`, `site/federal/agent_lessons.json`, `site/laender/batches.json`. Lane-0/1 tables compile deterministically (0 LLM).
- **Atomic claiming & forks:** `./normvm claim` (`--scope bund|all|laender`, `--state BY|NW|BB|SN`) skips open PRs, remote `batch/*` branches, and `federal-staging`, pushes a Draft PR lock (`--base federal-staging`), prints the latest `site/federal/agent_lessons.json` pitfalls, and auto-resolves collisions via lowest PR number.
- **Wave 1/2 `skip_norms` = STRICTLY ZERO:** Never include `skip_norms` in Wave 1 or Wave 2 packs (Gate 13 rejects them). Only Wave 3/4 completeness packs may audit skips with a real `norm_id`, `enbez`, and `>=20`-char rationale `note`.

## 2. Edit Boundaries & Legal Guardrails
- **Your edit zone:** ONLY `packs/<law>/<batch_id>.pack.json` (plus `registers/forks.json` for a real *Streitstand*). Never touch `NormCore/`, `crates/`, `lean/`, `scripts/`, `.github/`, `site/`, `data/`, `AGENTS.md`, `normvm`.
- **No custom generators:** never generate or copy-paste 7-file Lean/Rust boilerplate per PR; the repo compiler builds all Lean witnesses and mirror clusters deterministically from verified packs.
- **Official text only (§ 5 UrhG) & RDG (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** quote ONLY verbatim XML bytes; *Forschungsartefakt*, **keine Rechts- oder Steuerberatung**. Sign off every commit (`git commit -s`).

## 3. Pack Specification (`NormCore/pack.schema.json`, `normvm.pack.v2` & backward-compatible `normvm.pack.v1`)
1. **Protocol Compatibility:** `normvm.pack.v2` (`"schema_version": "2.0.0"`) is a pure superset of `normvm.pack.v1` — existing `v1` packs/PRs work unchanged and do NOT need rewriting. Use `pack.v2` (see `examples/agg_v2_showcase.pack.json`) whenever a norm calculates amounts (`remedies`), cross-references sections (`norm_refs`), or models Tier-3 balancing/burdens (`tier3_structure`).
2. **Units (exact integers, zero floats):** `BOOL`, `EUR_CENTS`, `BPS`, `DAYS`, `MONTHS`, `YEARS`, `COUNT`, `ISO_DATE`, `ENUM`. Encode person/member **counts** (*mehr als 20 Personen*) and rational fractions (*3/4*, *1/10*) with `COUNT` (`mul`), **never** rounded `BPS` or `BOOL`.
3. **Tier-2 Open-Texture & Exact $2^K$ Supervaluation Honesty:** every open-textured predicate (*wichtiger Grund*, *erforderlich*, *unbefugt*, *verschulden*, *gefährdet*, *angemessen*, *zumutbar*, *unverzüglich*, *sachdienlich*, *beeinträchtigt*) MUST set `"epistemic": "tier2_penumbra"` and genuinely influence `Holds` under supervaluation (Gate 15); objective facts use `"epistemic": "tier1_fact"`.
4. **Verbatim `xml_anchor`, Full Absatz Accounting & `verdict_polarity`:** quote exact XML substrings across elements, `remedies`, and `norm_refs`; account for every `<P>(k)` Absatz in `covered_absaetze`, sibling unit, or `omitted_absaetze`; set `scope.verdict_polarity` to `"positive_consequence"` or `"bar_or_exclusion"`.
5. **AST, Remedies, Tier-3 & Opposing Seats:** `trigger` (false → **Silent**) and `holds` (true → **Holds**, else **Negated**) using `var`, `not`, `all`, `any`, `lt|le|eq|ne|ge|gt`, `int`, `add`, `sub`, `mul`, `div_floor`, `div_half_up`, `min`, `max` (never leave an unguarded `div_floor`/`div_half_up` denominator that can be 0 under `Holds` — Gate 15 checks Z3!). Add `remedies`, `norm_refs`, and `tier3_structure` (`alexy_balancing`, `horty_precedent`, `rosenberg_burden`, `atypik_ventil`) where applicable; write genuinely distinct opposing `seats`.

## 4. Automated Verification Gates (Gates 1–15)
- **Lite + Blind Z3 gates (per pack PR):** schema (`NormCore/pack.schema.json`), pinned XML SHA-256, all **15 semantic gates** (`scripts/audit_tatbestand_semantic.py`: `xml_anchor`, numbers/`COUNT`, defeaters, `soweit`, scope laundering, `tier2_penumbra`, sensitivity, opposing seats, anti-slop, `verdict_polarity`, anti-triviality, Gate 13 zero Wave 1/2 skips, Gate 14 `v2` remedies/`norm_refs`/`tier3_structure`/forks anchors, Gate 15 live supervaluation & Z3 div-by-zero safety) + blind Z3 equivalence (`scripts/blind_verify_pack.py` → `blind-verified` label), RDG lint, path/DCO guard.
- **Full batch judge (`federal-staging` → `main`):** compiles verified packs via `scripts/compile_tatbestand.py` in batched Rust (`eval_tatbestand_v1`/`eval_tatbestand_v2`) + Lean 4 (`holds_iff`/`negated_iff`/`silent_iff`, `TatbestandV2.lean`, 0 `sorry`/`Float`/`axiom`/`admit`/`native_decide`), plus Gate 6 blind oracle.
