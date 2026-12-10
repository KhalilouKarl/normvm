# Contributing to NormVM

Thank you for your interest in contributing to **NormVM**! Every contribution helps strengthen open, machine-checked formal verification of German statutory law.

> **Mandatory Scope & Compliance Reminder (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`):**  
> NormVM is a formal verification and statutory research artifact (*Forschungsartefakt*). Contributions must never frame software outputs as individualized legal advice (*Rechtsdienstleistung*, `§ 2 RDG`), tax advice (`§§ 2, 5 StBerG`), or privileged client counsel (`§ 203 StGB`), i.e., **keine Rechts- oder Steuerberatung**.

---

## 1. Local Verification Workflow

Before opening a pull request, run the self-contained verification suite from the repository root:

```bash
bash scripts/verify_public.sh
```

This checks:
1. **Rust Workspace (`crates/`):** Runs `cargo test --workspace --manifest-path crates/Cargo.toml` and verifies deterministic golden fixtures via `normvm-cli`.
2. **Lean 4 Kernel (`lean/`):** Audits all modules in `lean/NormVM/*.lean` for **`0 sorry`**, **`0 Float`**, **`0 native_decide`**, **`0 axiom`**, and **`0 admit`**, builds the Lean 4 project (`lake build`), and executes `normvm-lean-cli --verify-core-v2`, `--verify-c1`, and `--verify-c2`.
3. **Compliance Linter (`scripts/lint_rdg_stberg.py`):** Runs built-in self-tests (`--self-test`) and audits markdown and HTML pages (`README.md`, `PRESS_KIT.md`, `COMMERCIAL_LICENSE.md`, `site/index.html`, `site/about.html`) for RDG/StBerG/§ 203 StGB compliance.

---

## 2. Hard Engineering Invariants

All pull requests modifying formal rules, evaluators, schemas, or showcase pages must preserve these invariants:

1. **Zero Floating-Point Arithmetic:** All monetary, basis-point, and calendar calculations in `lean/NormVM/*.lean` and `crates/normvm-core/src/` must use exact integer sorts (`Int` in Lean 4; `i64`/`i128` in `#![no_std]` Rust). `Float`, `f32`, and `f64` are strictly forbidden in core statutory evaluators.
2. **Zero Proof Shortcuts:** Every theorem and lemma in `lean/NormVM/*.lean` must be checked cleanly by the Lean 4 kernel with `0 sorry`, `0 admit`, `0 axiom`, and `0 native_decide`.
3. **100% Lean ↔ Rust Parity:** Any change to a statutory model in `lean/NormVM/` must maintain exact integer parity with `crates/normvm-core/` and pass the deterministic fixture suites in `fixtures/`.
4. **Verbatim Statutory Grounding:** Cite exact statute identifiers, paragraph/Absatz numbers, and commit-pinned source snapshots (`data/normgraph_de_corpus_pin.json`) when adding or refining rules.
5. **Zero-Telemetry Browser Showcase:** Static explorers and pages under `site/` must operate 100% client-side with zero outbound network requests (`Content-Security-Policy: connect-src 'none'`).
6. **RDG / StBerG Compliance:** Any documentation or HTML UI addition must pass `python3 scripts/lint_rdg_stberg.py` with `0` violations.

---

## 3. Contributor Licensing & Dual-License Model

NormVM is distributed under a dual-licensing model:
- Core source code (`lean/`, `crates/`, `site/`, `fixtures/`, `scripts/`) is licensed under **`AGPL-3.0-or-later`** or a separate Commercial License (see [`LICENSE`](LICENSE) and [`COMMERCIAL_LICENSE.md`](COMMERCIAL_LICENSE.md)).
- Schema and Proof-Carrying Certificate specifications under `schemas/` are licensed under **`Apache-2.0`** (see [`LICENSE-APACHE-PCC`](LICENSE-APACHE-PCC)).

By submitting a pull request or contribution to this repository, you confirm that:
1. Your contribution is your original work (or you have the necessary rights to submit it); and
2. You grant the copyright holder (**Khalil Ounzarni**) a perpetual, worldwide, non-exclusive, royalty-free, irrevocable license to include, distribute, and sublicense your contribution under **both** the open-source license (`AGPL-3.0-or-later`, or `Apache-2.0` for `schemas/`) and the commercial licensing track described in [`COMMERCIAL_LICENSE.md`](COMMERCIAL_LICENSE.md), unless you explicitly mark the submission otherwise in writing prior to acceptance.

---

## 4. Submitting Changes

1. Fork [https://github.com/KhalilouKarl/normvm](https://github.com/KhalilouKarl/normvm) and create a focused feature branch.
2. Keep changes minimal, tested, and strictly scoped to the task.
3. Include exact reproduction output from `bash scripts/verify_public.sh` in your pull request description.
4. For architectural discussions or commercial contribution inquiries, reach out via [LinkedIn](https://www.linkedin.com/in/khalil-ounzarni/) or open a GitHub issue.
