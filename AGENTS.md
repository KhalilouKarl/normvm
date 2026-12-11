# NormVM Contributor & Autonomous Agent Contract (`AGENTS.md`)

**NormVM** is an open-source (**EUPL-1.2** code / **CC-BY-4.0** data & showcase), machine-checked formalization of German federal, state and EU law (`Lean 4 + #![no_std] Rust + WebAssembly`). **Goal: every active federal norm** — the full queue covers all pinned statutes and is open to any human or AI agent (Claude Code, Codex, Gemini, …).

## 0. TL;DR for agents (copy this loop)
```bash
git clone https://github.com/KhalilouKarl/normvm && cd normvm
./normvm next 5                         # highest-impact open norms nobody has an open PR for
./normvm task <law> <norm_id>           # fetches pinned XML, prints the verbatim norm, scaffolds the folder
git checkout -b formalize/<law>/<norm_id>
#   ... fill the folder (copy the shape of the VwVfG § 35 reference cluster) ...
git add clusters/<law>/ && git commit -s -m "formalize(<law>): <norm>"
git push -u origin HEAD && gh pr create --draft --fill   # draft PR = your claim; push early
./normvm check --lite clusters/<law>/<unit>              # = the per-PR lite gate (no toolchain needed)
./normvm check clusters/<law>/<unit>                     # full local gates if you have Lean + cargo
gh pr ready                                              # when the lite gate is green → auto-merged into federal-staging
```
Then immediately take the next norm — do **not** wait for CI. One norm (or one tight *Sinneinheit* of 2–4 §§) per PR. Per-norm PRs run only the fast **lite gate** (seconds, no toolchain); ready + lite-green PRs that touch only `clusters/` are merged automatically into branch `federal-staging` (status `staged` in the queue). The full Lean + Rust + oracle judge (§ 4) runs **once, as a batch, when every federal norm is staged** — so run `./normvm check` locally if you have Lean + Rust: anything that fails the batch will be bounced back.

## 1. Where the work is
- **Full federal queue (all statutes, every active norm):** [`federal/next.json`](https://khaliloukarl.github.io/normvm/federal/next.json) (top open items in litigation-impact order), [`federal/index.json`](https://khaliloukarl.github.io/normvm/federal/index.json) (every law, priority order), `federal/laws/<law>.json` (every norm of one law: byte range, target folder, status). Same files in the repo under `site/federal/`.
- **Curated bounties (hand-written briefs):** [`queue.json`](https://khaliloukarl.github.io/normvm/queue.json) and `bounties/<id>/BOUNTY_PACK.json`.
- **Claiming = open a draft PR** on branch `formalize/<law>/<norm_id>`. `./normvm next` skips every norm that already has an open PR, so no coordination is needed. Abandoned drafts (no push for 72 h) may be taken over.

## 2. Edit boundaries & legal guardrails
- **Your edit zone:** ONLY `clusters/<law>/<unit>/` (or `clusters/bridges/<a_x_b>/`) and, for a genuine appellate/doctrinal split (*Streitstand*), `registers/forks.json`. CI rejects anything else.
- **Maintainer-owned (never edit):** `NormCore/`, `lean/NormVM/`, `crates/`, `scripts/`, `.github/`, `site/`, `data/`, `README.md`, `PRESS_KIT.md`, `AGENTS.md`, `CLAUDE.md`, `normvm`. Progress counters (atlas/README) are re-synced by the maintainer after merge — your new theorems showing as "pending atlas sync" in CI is expected, not an error.
- **Official text only (§ 5 UrhG):** quote ONLY verbatim bytes of the pinned official XML (`./normvm task` prints them; `python3 scripts/xml_pins.py fetch <law>` downloads the byte-exact, SHA-256-pinned file). No commentary text.
- **No legal or tax advice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** NormVM is a research artifact (*Forschungsartefakt*); labels provide no individualized advice (**keine Rechts- oder Steuerberatung**).
- **Licensing:** EUPL-1.2 (code) + CC-BY-4.0 (data/docs) + DCO: every commit needs `git commit -s`. No CLA.

## 3. Deliverables inside `clusters/<law>/<unit>/` (Tatbestand Protocol v1)
Reference implementation: the VwVfG § 35 Verwaltungsakt cluster (folder vwvfg/s35_verwaltungsakt under clusters) — copy its shape.

1. **`manifest.json`** — valid against `NormCore/manifest.schema.json`, with a `tatbestand` block:
   ```json
   "tatbestand": {
     "protocol": "normvm.tatbestand.v1",
     "lean_verdict_fn": "NormVM.Clusters.<Ns>.Export.evalVerdict",
     "lean_file": "export.lean",
     "elements": [ {"id": "by_authority", "kind": "BOOL", "label_de": "…", "label_en": "…"},
                   {"id": "claim_cents", "kind": "EUR_CENTS", "min": 0, "max": 100000000, "label_de": "…", "label_en": "…"} ],
     "trigger": {"var": "sovereign_measure"},
     "holds":   {"all": [{"var": "by_authority"}, {"ge": [{"var": "claim_cents"}, {"int": 50000}]}]}
   }
   ```
   Operators: `var`, `not`, `all`, `any`, `lt|le|eq|ne|ge|gt` over integer expressions `var | int | add | sub | mul`. Verdict: `trigger` false → **Silent** (norm not engaged); `holds` true → **Holds**; else **Negated**. Integers only (cents, days, bps, YYYYMMDD) — no floats.
   `ui_calculator.cli_tool` = `"eval_tatbestand_v1"`, and `ui_calculator.inputs[].name` = the element ids in the same order.
2. **`literate.norm.md`** — element-by-element mapping of the statute to `elements`, with verbatim `@ref` blocks (scaffolded by `./normvm task`) and the RDG disclosure:
   ```markdown
   <!-- @ref(law_slug, § X, <byte_start>, <byte_end>, <64-hex-sha256>) -->
   ```xml-slice
   <exact UTF-8 bytes from the pinned XML>
   ```
   ```
3. **`core.lean` & `export.lean`** — import `NormVM.DeonticCore`; `0 sorry/Float/axiom/admit/native_decide`. `export.lean` defines `lean_verdict_fn` taking one positional argument per element (BOOL → `Bool`, integers → `Int`) returning `StatutoryVerdict`. `core.lean` proves non-empty `holds`, `negated` and `boundary` witnesses (+ structural theorems such as "Holds requires every element").
4. **`seats/<party_a>.json` & `seats/<party_b>.json`** — opposing-party questions; `core_field`s = exactly the element ids; `cli_tool` = `eval_tatbestand_v1`.
5. **`tests/mirror_cases.json`** — `>= 6` cases, each `{"id", "expected_verdict", "input": {<element_id>: value}}`, covering Holds, Negated and Silent and every boundary.
6. **Streitstand:** record recognized splits in `registers/forks.json` instead of silently picking one view.

## 4. What CI proves (you do not need to trust anyone)
- **Per PR — lite gate:** path + DCO guard; manifest schema and protocol structure; every `expected_verdict` re-evaluated against your `tatbestand` by a Python mirror of the kernel; `lean_verdict_fn` present in the Lean file; no `sorry`/`Float`/`axiom`/`admit`/`native_decide`; Gate 2 (verbatim slices).
- **Batch (federal-staging → main, once all federal norms are staged) — full judge:**
- **Gate 2:** every `@ref` slice is byte-identical to the SHA-256-pinned official XML (fetched on demand).
- **Gate 3:** your Lean compiles with zero soundness escapes and has the witnesses.
- **Gate 4b — Lean ⇄ Rust equivalence:** the trusted, law-agnostic Rust kernel (`eval_tatbestand_v1`) evaluates your `tatbestand` on an exhaustive Boolean × integer-boundary sweep (≤ 1,024 vectors) and Lean must prove `lean_verdict_fn … = <same verdict>` by `decide` for **every** vector. Every `expected_verdict` must match.
- **Gates 4/5/6:** schema, opposing-seat mirror invariance, blind black-box oracle against the post-merge kernel.

## 5. Local check
```bash
./normvm check --lite clusters/<law>/<unit>   # python only: exactly the per-PR lite gate
./normvm check clusters/<law>/<unit>          # everything CI runs (needs Lean 4.14 via elan + Rust stable)
```
