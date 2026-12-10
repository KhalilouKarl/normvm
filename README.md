# NormVM — Formal Verification & Structural Audit of German Federal Law

### Machine-Checked Lean 4 Proofs, Whole-Corpus XML Diagnostics & Air-Gapped Evaluators

[![License: AGPL-3.0 + Commercial](https://img.shields.io/badge/License-AGPL--3.0_%2B_Commercial-b91c1c.svg)](LICENSE)
[![PCC Spec: Apache-2.0](https://img.shields.io/badge/PCC_Spec-Apache--2.0-2563eb.svg)](LICENSE-APACHE-PCC)
[![Lean 4: v4.14.0 (0 sorry)](https://img.shields.io/badge/Lean_4-v4.14.0_(0_sorry)-4b32c3.svg)](lean/lean-toolchain)
[![Rust: #![no_std] / WASM](https://img.shields.io/badge/Rust-%23!%5Bno__std%5D_%2F_WASM-d97706.svg)](crates/Cargo.toml)
[![Live Showcase: GitHub Pages](https://img.shields.io/badge/Live_Showcase-khaliloukarl.github.io%2Fnormvm-15803d.svg)](https://khaliloukarl.github.io/normvm/)

**NormVM** audits the structural graph of all **`6,153` German federal statutes** (`102,333` active norms, `20,515,364` words) and provides machine-checked **Lean 4** proofs (`0 sorry`, `0 Float`, `0 native_decide`) paired with **`#![no_std]` Rust** / client-side **WebAssembly** (`connect-src 'none'`) across **`21` verified core federal statutes** (`104` specific high-stakes provisions, `438` public theorems), **`5 / 6` tracked EU regulations**, and all `16` state holiday acts—while transparently tracking all **`6,132` open federal statutes**, cataloging all **`990` empirical findings**, and deliberately abstaining on `28.87%` judicial discretion.

- **Live Articles (Bilingual):** [**English Edition**](https://khaliloukarl.github.io/normvm/) · [**Deutsche Ausgabe**](https://khaliloukarl.github.io/normvm/de/)
- **Author & Maintainer:** **Khalil Ounzarni** (Frankfurt am Main) — [LinkedIn](https://www.linkedin.com/in/khalil-ounzarni/) · [About (`EN`)](site/about.html) · [Über (`DE`)](site/de/about.html)
- **Open-Core & Commercial Licensing:** [`LICENSE`](LICENSE) (`AGPL-3.0-or-later`) · [`LICENSE-APACHE-PCC`](LICENSE-APACHE-PCC) (`Apache-2.0` for `schemas/` & PCC verification) · [`COMMERCIAL_LICENSE.md`](COMMERCIAL_LICENSE.md)

> **Mandatory Non-Advice & Confidentiality Notice (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`):**  
> NormVM is an open-source formal verification and statutory research artifact (*Forschungsartefakt*). It provides **keine Rechts- oder Steuerberatung** (**no individualized legal or tax advice**). Its outputs, proofs, cure masks, and interactive explorers do **not** constitute legal services (*Rechtsdienstleistung* under `§ 2 RDG`), tax counseling (*Hilfeleistung in Steuersachen* under `§§ 2, 5 StBerG`), or privileged professional counseling (`§ 203 StGB`), and do not replace licensed *Rechtsanwälte*, *Notare*, *Steuerberater*, or *Insolvenzverwalter*.

---

## Whole-Corpus & Verification Metrics at a Glance

Every quantitative claim in this repository is grounded in the pinned XML snapshot [`data/normgraph_de_corpus_pin.json`](data/normgraph_de_corpus_pin.json), machine-checked Lean 4 modules in [`lean/NormVM/`](lean/NormVM/) and [`clusters/`](clusters/), and the static telemetry in [`site/data/forensics_v2.json`](site/data/forensics_v2.json), [`site/data/showcase_data.json`](site/data/showcase_data.json), and [`site/data/progress_atlas.json`](site/data/progress_atlas.json).

| Dimension | Verified Measurement | Primary Source |
| :--- | :--- | :--- |
| **Pinned Federal Corpus** | `QuantLaw/gesetze-im-internet@72ad895b8df33128a010d7944a254a636f4a2320` (`292,646,834` bytes XML) | [`data/normgraph_de_corpus_pin.json`](data/normgraph_de_corpus_pin.json) |
| **Corpus Scale & Graph** | `6,153` federal statutes, `102,333` active norms (`130,448` `<norm>` nodes, `20,515,364` words), `304,929` citations, `6,934` inter-statute dependencies (`36,867` weighted links), `148`-statute strongly connected component (`SCC`) | [`forensics_v2.json`](site/data/forensics_v2.json) · [`showcase_data.json`](site/data/showcase_data.json) |
| **3-Level Progress View** | **`21 / 6,153` Bund statutes** verified across **`104` clauses** (`6,132` open); **`5 / 6` EU instruments** verified (`GDPR`, `AI Act`, `DORA`, `EuGH`, directives overlay; `CRR III` open); **`16 / 16` state holiday acts** (`48` state codes open) | [`progress_atlas.json`](site/data/progress_atlas.json) |
| **Complete Defect Ledger** | **`990` cataloged findings:** `8` proved collisions/cliffs, `519` dangling internal links, `365` active D-Mark clauses, `57` expired sunsets, `40` ghost laws, `1` definitional loop | [`forensics_v2.json`](site/data/forensics_v2.json) |
| **Formalizability Frontier** | `10.19%` arithmetic/calendar ceiling (`10,428` norms) → **`71.13%` (`72,792` norms)** structurally formalizable frontier across 9 legal domains, with explicit **`28.87%` (`29,541` norms)** judicial-discretion abstention | [`showcase_data.json`](site/data/showcase_data.json) |
| **Lean 4 Kernel Proof Suite** | **`21`** core `.lean` modules + **`3`** seeded clusters (**`25,412` LOC**), **`438`** public theorems/lemmas, **`0 sorry`**, **`0 Float`**, **`0 native_decide`**, `0 axiom`, `0 admit` | [`lean/NormVM/`](lean/NormVM/) · [`clusters/`](clusters/) |

---

## Expanding the Formalizability Frontier: `10.19%` → `71.13%`

Purely numerical formalization covers only a narrow slice of statutory law:

- **Arithmetic & Calendar Ceiling (`10.19%`):** Only `10,428` active norms (`10.19%`; `+ 1.79%` penumbral = `11.98%`, leaving `88.02%` unformalized) reduce cleanly to pure tax/benefit arithmetic or date math.
- **Unified Deontic-Precedent Frontier (`71.13%` / `72,792` active norms):** Combining typed Hohfeldian obligations/powers/immunities, stratified priority layers (`Layer A` federal statutes > `Layer B` judicial precedent > `Layer C` private charter), bitemporal legislative epochs, civil burden-of-proof rules (`NonLiquetZPO`), and Horty *a fortiori* precedent compilation expands structural formalizability to:
  - **`10.19%`** (`10,428` norms) — Arithmetic & calendar rules
  - **`58.54%`** (`59,907` norms) — Structured deontic & procedural norms
  - **`2.40%`** (`2,457` norms) — Precedent-bounded penumbra
- **Principled Judicial-Discretion Abstention (`28.87%` / `29,541` norms):** NormVM deliberately abstains on open-textured general clauses (`BGB §§ 138, 242`), sentencing discretion (`StGB § 46`), and commercial going-concern merits (`InsO § 19(2)` *Fortführungsprognose*) rather than fabricating false symbolic precision.

---

## Headline Empirical & Formal Discoveries

All discoveries below are directly verifiable from [`site/data/forensics_v2.json`](site/data/forensics_v2.json), [`site/data/showcase_data.json`](site/data/showcase_data.json), and [`lean/NormVM/`](lean/NormVM/):

### Whole-Corpus XML Forensics (`6,153` Federal Statutes)
1. **Language & Legacy Archaeology:** **`49`** active statutes match exact `\bTelefax\b`, **`152`** require `Schriftform`, and **`13`** retain `Telegramm`—compared to only **`12`** mentioning `Künstliche Intelligenz`—while **`32`** active statutes still contain `Reichsmark` (`1` contains `Fräulein`, `283` reference `Deutsche Mark`, `62` mention `Digitalisierung`, and `189` mention `Klimaschutz`).
2. **Active Deutsche Mark Residues (`365` non-historical occurrences):** `165` post-2001 and `200` unamended pre-euro DM thresholds remain in force across federal XMLs, including `SachenR-DV § 12` valuing `1 US-Dollar = 1.70 Deutsche Mark` (`€0.87` nominal / `€1.57` CPI-adjusted 2026) and `BMinG § 11` setting ministerial expense allowances at `24,000 DM` (`7,200 DM` for federal ministers), alongside `ÜZV § 2` (`5.11 EUR` = `10 DM`).
3. **Broken Internal Citations (`519` audited defects) & Noise Pruning (`-15.10 pp` FP cut):** Raw-XML structural validation prunes spurious regex hits (`-15.10 pp` false-positive cut, lifting precision from `48/97` to `62/96`) while proving verbatim statutory bugs (`348` missing target norms + `171` citations to explicitly repealed norms), including `GwG § 55 Abs. 3b → § 50c` (non-existent target), `BörsG § 50 Abs. 2 Nr. 22 → § 26e` (repealed target), and the sole corpus-wide definitional cycle `InvZulG 1991 § 3 ↔ § 5(2), § 5(3)`.
4. **Expired Sunset Clauses (`57` provisions) & Ghost Code (`40` statutes):** `57` statutes retain unrepealed provisions past explicit sunset dates (e.g., `InVorG § 27` expired `1998-12-31`; `SchuldRAnpG §§ 23, 38, 49, 52` expired `1999–2000`). Separately, **`40` verified pure Ghost Code statutes** totaling **`778,767` words** sit completely isolated with zero incoming or outgoing citations (led by `StrlSchV 2018` at `71,128` words).
5. **Constitutional Stability & Readability:** Across `201` *Grundgesetz* constitutional ring entries, **`136` articles remain untouched since 1949** (`65` amended), with `Art. 1` and `Art. 20` sealed under the `Art. 79 Abs. 3` Eternity Clause (*Ewigkeitsklausel*). *Wiener Sachtextformel* readability across `191` notable statutes spans `4.00` (`PfändfreiGrBek 2024`) to `15.38` (`MedienKfmAusbV`), with `EStG` scoring `13.02` and harboring a **`370`-word single sentence** in `EStG § 39b`.

### Proved Cross-Code Traps, Cliffs & Paradoxes (Lean 4 ↔ `#![no_std]` Rust/WASM)
6. **Day-22 Corporate Insolvency Catch-22 (`InsO § 15b × StGB § 266a × AO § 69`):** Under the 2021 *SanInsFoG* reform, `InsO § 15b Abs. 8` shields timely tax payments (`AO § 69`) while omitting criminal employee social-security withholding (`StGB § 266a`). From Day 22 onward, paying triggers personal mass-reimbursement liability while withholding risks up to 5 years imprisonment (`32/32` contested doctrinal corners in double bind). Exact minimal-cost cure across all `32/32` corners: `€6,000` heuristic weight at Day 10 (`§ 15a` filing + `§ 266a(6)` disclosure) and `€8,000` at Day 22 (adding provisional-administrator consent under `§ 15b Abs. 2 S. 3`).
7. **`+1 Cent` Illiquidity Cliff (`InsO § 17 Abs. 2`):** Against `€100,000.00` in due liabilities, holding `€90,000.01` yields a `9.9999%` liquidity gap (`32/32` corners safe). Removing **`1 Cent`** (`€90,000.00` = `10.0000%`) crosses the statutory threshold (`>21` days) and flips immediately into `24/32` double-bind corners.
8. **Federalism Regional Divergence (`BGB § 193` across `16` States):** A `21`-day insolvency window or `1`-month `UmwG § 14` challenge deadline landing on *Fronleichnam* (`2026-06-04`) shifts `+1` day to `2026-06-05` in Bavaria (`BayFTG`) and `5` other observing states while expiring unshifted in Berlin (`DE-BE`); *Buß- und Bettag* (`2026-11-18`) shifts exclusively in Saxony (`DE-SN`).
9. **Valid-Yet-Forbidden M&A Trap (`GmbHG § 37`) & Dual *Stimmverbot* (`GmbHG § 47(4)`):** Under `GmbHG § 37(2)` vs. `§§ 37(1), 43(2)`, unauthorized managing-director M&A sign-offs bind the GmbH externally (`32/32`) while triggering internal damages liability—contrasting with `HGB § 49(2)` real-estate *Prokura*, which is externally void (`UNSAT`). Under `GmbHG § 47(4)`, conflicted shares subtract from **both** numerator and denominator around the `7,500 bps` (`75.00%` `UmwG § 50`) supermajority cliff (`(8500 - 4000) * 10000 / (10000 - 4000) = 7,500 bps`).
10. **`+€4,050,030` Inheritance Tax Cliff (`ErbStG § 13c`):** Crossing `€89,999,999 → €90,000,000` (`+€1`) in eligible business assets collapses *Optionsverschonung* relief from `15%` to `0%`, jumping inheritance tax from `€22,829,970` to `€26,880,000` (**`+€4,050,030`**), modeled alongside `4` post-`BVerfG 1 BvR 804/22` reform scenarios.
11. **`-€99.64` Tax-Transfer Cliff (`BKGG § 6a`):** For a couple with 1 child, increasing gross monthly earnings from `€2,007` to `€2,008` cuts net disposable household income by **`-€99.64`** (`€2,750.00 → €2,650.36`, `10,064%` effective marginal rate across `EStG`/`SolzG`/`SGB II`/`WoGG`/`BKGG`).
12. **`-€2.20M` Startup VC Waterfall Paradox:** Discrete `2.0x` VSOP hurdle mechanics cause founder/common proceeds to **drop by `-€2,200,000`** (`€32.80M → €30.60M`) when exit valuation rises from `€41M` to `€45M`, solved in `< 25 µs` in `#![no_std]` Rust/WASM (`GESSI` continuous strike restores `€35.87M`).

---

## Reproducibility Quickstart

### Prerequisites
- **Rust:** Stable toolchain (`cargo` / `rustc`, edition 2021)
- **Lean 4:** `leanprover/lean4:v4.14.0` (via `elan` / `lake`)
- **Python:** Python `3.12+` (standard library only for verification & compliance linting)

### One-Command Public Verification

```bash
bash scripts/verify_public.sh
./normvm sync-progress
```

`verify_public.sh` executes the complete self-contained verification pipeline:
1. `cargo test --workspace --manifest-path crates/Cargo.toml`
2. Deterministic golden fixture suites via `normvm-cli` (`week_01.json`, `cluster_1.json`, `cluster_2.json`)
3. Lean 4 kernel integrity scan confirming **`0 sorry`**, **`0 Float`**, **`0 native_decide`**, `0 axiom`, and `0 admit` across all `21` files in `lean/NormVM/`
4. `(cd lean && lake build)` and executable kernel checks (`normvm-lean-cli --verify-core-v2`, `--verify-c1`, `--verify-c2`)
5. `python3 scripts/lint_rdg_stberg.py` (`--self-test` and audit of documentation and EN/DE showcase HTML)

### Agent Contribution Engine (`AGENTS.md`, `./normvm check`, `bounties/`)

Each open statutory target (`1 Sinneinheit = 1 isolated directory` under `clusters/<law>/<sinneinheit>/`) includes a pre-sliced XML specification in [`bounties/`](bounties/), locked integer-only schemas in [`NormCore/`](NormCore/), and a one-command verifier:
1. Inspect [`AGENTS.md`](AGENTS.md) and claim a pack from [`bounties/BOUNTY_PACKS.json`](bounties/BOUNTY_PACKS.json) (or `/claim` on an open issue).
2. Formalize the provision in Lean 4 + `#![no_std]` Rust using three-valued `StatutoryVerdict` (`Holds | Negated | Silent`), opposing party [`seats/`](clusters/), verbatim `@ref(...)` XML slices (`§ 5 UrhG`), and registered doctrinal forks in [`registers/forks.json`](registers/forks.json).
3. Run `./normvm check clusters/<law>/<sinneinheit>` locally (checks `lint_rdg_stberg.py`, `srcrefs.py`, Lean witnesses, Rust mirror invariance, and optional Ed25519 `HG1` SSH gate) before opening a DCO-signed PR judged by [`.github/workflows/ci-judge.yml`](.github/workflows/ci-judge.yml).

---

## Repository Architecture

| Path | Purpose | License |
| :--- | :--- | :--- |
| [`site/`](site/) | Live GitHub Pages bilingual articles (`index.html`, `de/index.html`, `about.html`, `de/about.html`), zero-egress WASM explorers (`explorers/`), and telemetry (`data/`) | `AGPL-3.0-or-later` / Commercial |
| [`lean/`](lean/) | Machine-checked Lean 4.14.0 statutory models & proofs (`21` modules under `lean/NormVM/`, `Main.lean`, `NormVM.lean`) | `AGPL-3.0-or-later` / Commercial |
| [`crates/`](crates/) | `#![no_std]` Rust core (`normvm-core`), JSON/CLI runner (`normvm-cli`), Python bindings (`normvm-py`), and WASM crates | `AGPL-3.0-or-later` / Commercial |
| [`NormCore/`](NormCore/) & [`clusters/`](clusters/) | Locked contributor contracts, manifest schemas, seeded clusters (`BKGG § 6a`, `ErbStG § 13c`, `InsO § 15b × StGB § 266a`), opposing seats, and SSH review gates | `AGPL-3.0-or-later` / Commercial |
| [`bounties/`](bounties/) & [`registers/`](registers/) | Topological open bounty queue (`25` packs, `10` starter tasks) and contested doctrinal fork register (`forks.json`) | `AGPL-3.0-or-later` / Commercial |
| [`fixtures/`](fixtures/) | Golden deterministic verification test suites checked by both Lean 4 and Rust | `AGPL-3.0-or-later` / Commercial |
| [`schemas/`](schemas/) | Public JSON/MCP tool envelopes & Proof-Carrying Certificate (`PCC`) specifications (`mcp_tools.json`) | **`Apache-2.0`** ([`LICENSE-APACHE-PCC`](LICENSE-APACHE-PCC)) |
| [`data/`](data/) | Corpus pin (`normgraph_de_corpus_pin.json`) and pinned statutory XML slices backing [`clusters/`](clusters/) `@ref` verification | `AGPL-3.0-or-later` / § 5 UrhG |
| [`scripts/`](scripts/) & [`normvm`](normvm) | Public verification runners (`verify_public.sh`, `srcrefs.py`, `verify_mirror_seats.py`, `verify_progress_atlas_public.py`, `lint_rdg_stberg.py`) | `AGPL-3.0-or-later` / Commercial |

---

## Dual Licensing & Commercial Inquiries

NormVM follows a **Smart Open-Core** dual-licensing model:

1. **Track 1 — Open Source ([`LICENSE`](LICENSE), `AGPL-3.0-or-later`):** Free for academic researchers, journalists, Bundestag/ministry analysts, nonprofits, and AGPL-compatible open-source software (with full network-source disclosure under Section 13).
2. **Track 2 — PCC Verification Spec ([`LICENSE-APACHE-PCC`](LICENSE-APACHE-PCC), `Apache-2.0`):** Scoped exclusively to `schemas/` and independent third-party Proof-Carrying Certificate (`PCC`) format validators so courts, regulators, banks, and counterparties can verify certificates without viral copyleft.
3. **Track 3 — Commercial / Enterprise License ([`COMMERCIAL_LICENSE.md`](COMMERCIAL_LICENSE.md)):** Required for closed-source LegalTech, TaxTech, ERP/Treasury hooks, commercial SaaS APIs, D&O/insurance underwriting, law firm & Big-4 advisory deployments, SLA/certified builds, and custom statutory modules.

**Direct Licensing & Enterprise Inquiries:**  
**Khalil Ounzarni** — [LinkedIn](https://www.linkedin.com/in/khalil-ounzarni/) · [GitHub](https://github.com/KhalilouKarl/normvm)

---

## Scope, Provenance & Legal Compliance (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`)

1. **No Legal or Tax Advice (*keine Rechts- oder Steuerberatung*):** NormVM is a formal verification and statutory research artifact (*Forschungsartefakt*). Outputs do **not** constitute legal advice (*Rechtsdienstleistung*, `§ 2 RDG`), tax counseling (*Hilfeleistung in Steuersachen*, `§§ 2, 5 StBerG`), or privileged professional counsel (`§ 203 StGB`), and never replace licensed *Rechtsanwälte*, *Notare*, *Steuerberater*, or *Insolvenzverwalter*.
2. **Explicit Tier-3 Abstention:** Open-textured equity, proportionality, and factual evidentiary determinations (`BGB §§ 138, 242`, `InsO § 19(2)` *Fortführungsprognose*, `StGB § 46`) are intentionally tagged as `Tier 3` abstention and must be supplied explicitly by callers rather than inferred by the kernel.
3. **Zero-Telemetry Execution:** All browser explorers in `site/` execute 100% client-side in WebAssembly with `Content-Security-Policy: connect-src 'none'` (`0` outbound network calls).
