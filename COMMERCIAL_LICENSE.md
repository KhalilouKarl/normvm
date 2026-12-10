# NormVM Commercial & Smart Open-Core Licensing Guide

> **Non-Advice & Statutory Boundary Notice (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`):**  
> NormVM is an open-source research and formal statutory verification artifact (*Forschungsartefakt*). Neither the open-source distribution nor any commercial license conveys individualized legal or tax advice (**keine Rechts- oder Steuerberatung** — *Rechtsdienstleistung* under `§ 2 RDG` or *Hilfeleistung in Steuersachen* under `§§ 2, 5 StBerG`), nor does any distribution establish privileged professional counsel under `§ 203 StGB`. Outputs do not replace licensed *Rechtsanwälte*, *Notare*, *Steuerberater*, or *Insolvenzverwalter*.

---

NormVM uses a **Smart Open-Core** dual-licensing architecture designed to keep foundational German statutory verification open and auditable for society, academia, and public institutions while funding sustained engineering, statutory maintenance, and enterprise compliance integrations.

| Track | License Instrument | Scope | Primary Audience |
| :--- | :--- | :--- | :--- |
| **Track 1 — Open Source** | [`LICENSE`](LICENSE) (`AGPL-3.0-or-later`) | Full core codebase (`lean/`, `crates/`, `site/`, `fixtures/`, `scripts/`) | Academic researchers, journalists, Bundestag & ministry policy analysts, nonprofits, AGPL-compatible open-source tools |
| **Track 2 — PCC Verification Spec** | [`LICENSE-APACHE-PCC`](LICENSE-APACHE-PCC) (`Apache-2.0`) | `schemas/` & independent Proof-Carrying Certificate (PCC) format verification tools | Regulators, courts, tax authorities, banks, auditors, transaction counterparties |
| **Track 3 — Commercial / Enterprise** | Bespoke Commercial Agreement | Proprietary embedding, closed-source SaaS/API, SLA, & custom statutory modules | LegalTech, TaxTech, ERP/Treasury vendors, D&O/specialty insurers, law firms, *Steuerberatung* & Big-4 advisory practices |

---

## Track 1 — GNU AGPL-3.0-or-later (Free / Open Source)

All core verification modules—including the Lean 4 statutory proofs (`lean/`), `#![no_std]` Rust and WebAssembly engines (`crates/`), interactive browser showcase (`site/`), golden deterministic fixtures (`fixtures/`), and public verification scripts (`scripts/`)—are available free of charge under the **GNU Affero General Public License, Version 3 or later** ([`LICENSE`](LICENSE)).

Under **AGPL-3.0**, you may freely study, fork, modify, benchmark, and redistribute NormVM, **provided that**:

1. All derivative works and redistributed binaries are accompanied by complete corresponding source code under `AGPL-3.0-or-later`; and
2. **Network Interaction Clause (Section 13):** If you operate a modified or unmodified version of NormVM over a computer network (e.g., an internal SaaS compliance engine, cloud REST/MCP microservice, or web-hosted statutory simulator) where external or client users interact with it remotely, you must make the Complete Corresponding Source Code of your hosted deployment available to those users under AGPL-3.0.

Ideal for:
- University research groups, law faculties, and formal-methods labs
- Investigative journalists, civic-tech initiatives, and public-interest nonprofits
- Bundestag committee staff, *Bundesministerium* policy teams, and legislative drafting analysts
- AGPL-compatible open-source projects

---

## Track 2 — Apache-2.0 (`schemas/` & Independent PCC Verification)

Verification of a **Proof-Carrying Certificate (PCC)** must never lock an auditor, regulator, court, or counterparty into copyleft obligations on their own infrastructure.

Accordingly, [`LICENSE-APACHE-PCC`](LICENSE-APACHE-PCC) grants a permissive **Apache License, Version 2.0** exclusively for:

1. All JSON, MCP, and Proof-Carrying Certificate schema specifications under `schemas/` (including [`schemas/mcp_tools.json`](schemas/mcp_tools.json)); and
2. Independent third-party PCC bundle parsers, schema validators, SHA-256 / Merkle hash-commitment checkers, and certificate audit tools built to verify NormVM outputs.

Banks, insurers, courts, *Finanzämter*, corporate counterparties, and enterprise audit pipelines may integrate Apache-2.0 PCC verification freely into proprietary software without triggering AGPL-3.0 source-disclosure requirements—provided they do not embed or link the core AGPL-3.0 `lean/` or `crates/` execution engines without a Track 3 Commercial License.

---

## Track 3 — Commercial / Enterprise License

A **Commercial License** exempts your organization from the AGPL-3.0 source-disclosure and Section 13 network-interaction obligations and unlocks enterprise engineering support.

You need a **Commercial License** if you intend to:
- **LegalTech & TaxTech Products:** Embed `normvm-core`, Rust/WASM modules, or Lean-derived statutory rule evaluators inside proprietary commercial software or closed-source client applications.
- **ERP, Treasury & Corporate Compliance Hooks:** Integrate automated insolvency (`InsO § 15b`), corporate-deal agency/voting (`GmbHG §§ 37, 47(4)`, `UmwG`), deadline (`BGB § 193`), or tax-cliff checks into commercial ERP, treasury, or board-governance workflows.
- **Commercial SaaS & Cloud APIs:** Expose NormVM evaluators, JSON/MCP tool endpoints (`normvm-cli --json`), or minimal-cost cure synthesizers behind a hosted SaaS platform or private API without publishing your application's source code under AGPL-3.0.
- **D&O & Insurance Underwriting:** Deploy deterministic statutory-risk, liquidity-cliff (`InsO § 17`), or officer-liability evaluation inside commercial underwriting, actuarial pricing, or claims-triage pipelines.
- **Law Firm & Big-4 Advisory Deployments:** Operate custom or proprietary internal knowledge tools, client-facing deal/restructuring simulators, or audit workbenches across multi-office practices without AGPL-3.0 redistribution triggers.
- **Certified Builds, SLA & Bespoke Statutory Modules:** Obtain reproducible cryptographic build attestations, statutory-amendment update SLAs (tracking *Bundesgesetzblatt* / *QuantLaw/gesetze-im-internet* snapshots), or custom Lean 4 + `#![no_std]` Rust formalizations for specialized federal/state/EU regulatory regimes.

---

## Direct Licensing & Enterprise Inquiries

For commercial licensing terms, OEM embedding, advisory-firm site licenses, or bespoke statutory formalization engagements, contact the founder directly:

- **Khalil Ounzarni** — Founder & Principal Author (Frankfurt am Main)
- **LinkedIn:** [https://www.linkedin.com/in/khalil-ounzarni/](https://www.linkedin.com/in/khalil-ounzarni/)
- **Repository:** [https://github.com/KhalilouKarl/normvm](https://github.com/KhalilouKarl/normvm)
- **Live Showcase:** [https://khaliloukarl.github.io/normvm/](https://khaliloukarl.github.io/normvm/)
