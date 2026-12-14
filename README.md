# NormVM — Formal Verification & Empirical Audit of German Statutory Law

### Executable Lean 4 Proofs, Whole-Corpus XML Diagnostics & Air-Gapped Evaluators

[![License: EUPL-1.2 (Code)](https://img.shields.io/badge/Code-EUPL--1.2-2563eb.svg)](LICENSE)
[![License: CC-BY-4.0 (Data & Showcase)](https://img.shields.io/badge/Data_&_Showcase-CC--BY--4.0-0f766e.svg)](LICENSE-DATA)
[![DCO Sign-Off](https://img.shields.io/badge/Contributions-DCO_1.1-15803d.svg)](CONTRIBUTING.md)
[![Lean 4: v4.14.0 (0 sorry)](https://img.shields.io/badge/Lean_4-v4.14.0_(0_sorry)-4b32c3.svg)](lean/lean-toolchain)
[![Rust: #![no_std] / WASM](https://img.shields.io/badge/Rust-%23!%5Bno__std%5D_%2F_WASM-d97706.svg)](crates/Cargo.toml)
[![Live Showcase: GitHub Pages](https://img.shields.io/badge/Live_Showcase-khaliloukarl.github.io%2Fnormvm-15803d.svg)](https://khaliloukarl.github.io/normvm/)

**NormVM** audits the structural cross-reference graph of all **`6,153` German federal statutes** (`102,333` active norms, `20,515,364` words) and provides machine-checked **Lean 4** proofs (`0 sorry`, `0 Float`, `0 native_decide`, `0 axiom`) paired with exact integer **`#![no_std]` Rust** / client-side **WebAssembly** (`connect-src 'none'`) across core tax, transfer, insolvency, corporate, regulatory, and state-holiday laws—while transparently listing every unformalized statute and explicitly abstaining on `28.87%` judicial balancing norms.

- **Live Bilingual Showcase:** [**English Edition**](https://khaliloukarl.github.io/normvm/) · [**Deutsche Ausgabe**](https://khaliloukarl.github.io/normvm/de/) · [**About**](https://khaliloukarl.github.io/normvm/about.html)
- **Dual Open Licensing (`EUPL-1.2` + `CC-BY-4.0`):** Software code ships under [`EUPL-1.2`](LICENSE) (mandatory attribution, SaaS/network reciprocity under Art. 1 & Art. 5, and `openCode.de` public-sector compatibility); empirical datasets, ledgers, fixtures, and showcase articles ship under [`CC-BY-4.0`](LICENSE-DATA) with citation metadata in [`CITATION.cff`](CITATION.cff) and attribution terms in [`NOTICE`](NOTICE) (contributions use DCO `Signed-off-by:` only, no CLA).

> **Mandatory Non-Advice & Confidentiality Notice (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`):**  
> NormVM is an open-source formal verification and statutory research artifact (*Forschungsartefakt*). It provides **keine Rechts- oder Steuerberatung** (**no individualized legal or tax advice**). Its outputs, proofs, cure masks, and interactive calculators do **not** constitute legal services (*Rechtsdienstleistung* under `§ 2 RDG`), tax counseling (*Hilfeleistung in Steuersachen* under `§§ 2, 5 StBerG`), or privileged professional counsel (`§ 203 StGB`), and do not replace qualified *Rechtsanwälte*, *Notare*, *Steuerberater*, or *Insolvenzverwalter*.

---

## Contribute in One Line (Autonomous Agents & Human Reviewers)

Point any AI coding agent at our live machine-readable briefing URL (`site/join.txt` or [`site/agent.txt`](site/agent.txt)):

```text
Read https://khaliloukarl.github.io/normvm/join.txt and follow it.
```

Or pick an open 15–35-norm batch from [`site/federal/batches.json`](site/federal/batches.json) (or curated pointers in [`bounties/BOUNTY_PACKS.json`](bounties/BOUNTY_PACKS.json) / [`queue.json`](https://khaliloukarl.github.io/normvm/queue.json)) and verify locally:

```bash
./normvm next-batch
./normvm batch <law> <batch_id>
./normvm check --lite packs/<law>/<batch_id>.pack.json
```

Contributors rank on the live [**Verified-Work Leaderboard**](https://khaliloukarl.github.io/normvm/#leaderboardStage) strictly by merged, machine-verified work (`100 pts` verified unit, `50 pts` cross-code collision bridge, `25 pts` opposing-seat or adversarial check, `1 pt` Lean 4 theorem with `0 sorry`—PR count never scores).

---

## Architectural Contrast: Why NormVM Formalizes Statutory Effects, Not Just Text

Text-oriented statutory markup, deterministic tax-transfer calculators, and heuristic LLM wrappers each address real layers of computational law. Yet empirical analysis across all `6,153` German federal statutes (`102,333` active norms) explains why compliance engineering must unite XML provenance, exact integer arithmetic, defeasible deontic logic, burden of proof, and principled judicial-discretion abstention:

1. **Corpus Map vs. Mechanized Core:** Structural indexing spans all `6,153` pinned federal XMLs (`102,333` active norms, `304,929` citations), all `16` state holiday laws, and `6/6` tracked EU instruments—while transparently separating the `33 / 6,153` federal statutes currently mechanized in Lean 4 + `#![no_std]` Rust (`187` proved norms, `626` public Lean 4 theorems, `265` verified rules) from the `6,120` open statutes in the backlog.
2. **Breaking the `10.19%` Arithmetic Ceiling:** Unites checked `BitVec 128` / `i128` statutory tariffs (`0 Float`) with 4-valued `InstitutionalValidity` (*Können* vs. *Dürfen*), `O(N)` contrary-to-duty (`CTD`) reparational chains (`§ 266a Abs. 6 S. 1, 2 StGB`), *ZPO Normentheorie* burden-of-proof (`NonLiquet`), and monotone precedent envelopes across the `71.13%` modelable frontier.
3. **Temporal, Doctrinal & Federal Isolation:** Separates `Layer A` literal XML from `Layer B` *Richterrecht* and `Layer C` contract clauses (`layer_a_isolation_disables_layer_b_and_c`), tracks tri-temporal `(t_fact, t_bgbl, t_eval)` validity and `Art. 103 Abs. 2 GG` *lex mitior* ratchets, and resolves `Level 0` EU / `Level 1` Bund / `Level 2` `16`-state `§ 193 BGB` priority.
4. **Bounded TCB & Verifiable Parity:** Generated `NormIR` artifacts (`lean/NormVM/NormIRGenerated.lean` and `crates/normvm-core/src/norm_ir_generated.rs`) pair Lean 4 and `#![no_std]` Rust on the core contract, while dual-implemented statute suites pass `>=10,000`-vector bit-exact Lean↔Rust differential fuzzing, SHA-256 air-gapped WASM parity (`connect-src 'none'`), and `@ref` XML byte-slice verification (`scripts/srcrefs.py`).
5. **Counterexamples, `32`-Corner Minimax & Mirror Invariance:** Untrusted Z3/MaxSMT solvers hunt `€1` / `1-Cent` discontinuities (`+€4,050,030` `ErbStG § 13c`; `-€99.64` `BKGG § 6a`) and minimal cures universally safe across all `2^5 = 32` contested doctrinal/evidentiary corners (`LexLoss`), checked across opposing-party `seats/*.json` bijections.
6. **Principled Abstention & RDG Compliance:** Explicitly abstains on `28.87%` (`29,541` norms) of open judicial balancing (`TIER_3_NON_FORMALIZABLE_BY_DESIGN`), separates `Silent` from `Negated` via Kleene 3-valued verdicts + `NonVacuity` witnesses, documents splits in [`registers/forks.json`](registers/forks.json), and enforces `§ 2 RDG`, `§§ 2, 5 StBerG`, and `§ 203 StGB` (*Forschungsartefakt*, no individualized advice).

---

## Corpus & Progress Summary

Quantitative metrics are tracked in [`data/normgraph_de_corpus_pin.json`](data/normgraph_de_corpus_pin.json), [`site/data/forensics_v2.json`](site/data/forensics_v2.json), [`site/data/showcase_data.json`](site/data/showcase_data.json), and [`site/data/progress_atlas.json`](site/data/progress_atlas.json):

- **Pinned Federal XML Corpus:** `QuantLaw/gesetze-im-internet@72ad895b8df33128a010d7944a254a636f4a2320` (`6,153` statutes, `102,333` active norms, `20,515,364` words, `304,929` citations, `6,934` cross-statute edges).
- **Lean 4 + Rust Verification:** Machine-checked Lean 4.14.0 modules (`lean/NormVM/` & `clusters/`) paired with `#![no_std]` Rust (`crates/normvm-core/`) and `>= 10,000`-vector differential fuzzing.
- **Reproducibility:** Run `bash scripts/verify_public.sh` locally to execute all 17 verification stages: `--workspace` zero-float Clippy lints with seven `wasm32-unknown-unknown` crate checks, workspace and non-zero `normvm-py` unit test verification plus release `normvm-cli` build, CLI golden fixtures, Lean soundness/escape-hatch audits (`--self-test` + scan), `lake build` theorem verifiers and `#print axioms` checks, the `RDG`/`StBerG`/`§ 203 StGB` compliance linter, prose-accretion / Gate 1 guard / ablation-harness / blind-oracle self-tests, Python regression tests (`tests/`), bounty-brief and XML reference sync checks, Draft 2020-12 JSON Schema validation, public progress-atlas / doc-metric / site CSP checks, HTML semantic-landmark and air-gapped CSP audits, 320px explorer reflow parity checks, GitHub Actions SHA-pinning audits, Lean cluster witness audits, offline Z3 doctrinal bug canaries, 3-way v2 differential fuzzing, and architectural / CI workflow parity invariants.

---

## Repository Architecture

| Path | Purpose | License |
| :--- | :--- | :--- |
| [`site/`](site/) | Live GitHub Pages bilingual articles (`index.html`, `de/index.html`, `about.html`, `de/about.html`), `join.txt`, [`site/agent.txt`](site/agent.txt), [`site/federal/batches.json`](site/federal/batches.json), `queue.json`, `b/<id>/agent.txt`, and offline WASM explorers (`connect-src 'none'`) | `CC-BY-4.0` / `EUPL-1.2` |
| `packs/` | Contributor 15–35-norm semantic batch packs (`packs/<law>/<batch_id>.pack.json`, `normvm.pack.v1`) compiled into Lean 4 + Rust | `EUPL-1.2` / `CC-BY-4.0` |
| [`lean/`](lean/) | Machine-checked Lean 4.14.0 statutory models, `NormIR`, & witness suites | `EUPL-1.2` |
| [`crates/`](crates/) | `#![no_std]` Rust core (`normvm-core`), JSON/CLI runner (`normvm-cli`), Python bindings (`normvm-py`), and WASM crates | `EUPL-1.2` |
| [`NormCore/`](NormCore/) & [`clusters/`](clusters/) | Locked contributor contracts (`pack.schema.json`, `bounty_pack.schema.json`, `manifest.schema.json`, `allowed_signers`), compiled clusters, opposing seats, and SSH review gates | `EUPL-1.2` |
| [`bounties/`](bounties/) & [`registers/`](registers/) | Topological open bounty queue (`25` packs) and contested doctrinal fork register (`forks.json`) | `CC-BY-4.0` |
| [`fixtures/`](fixtures/) & [`schemas/`](schemas/) | Golden deterministic verification fixtures and MCP/PCC JSON schemas | `CC-BY-4.0` / `EUPL-1.2` |
| [`data/`](data/) & [`scripts/`](scripts/) | Pinned XML slices (`§ 5 UrhG`), corpus pin, and public verification runners (`verify_public.sh`, `srcrefs.py`, `lint_rdg_stberg.py`) | `EUPL-1.2` / `§ 5 UrhG` |
