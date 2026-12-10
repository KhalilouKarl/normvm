# Security Policy

## Supported Scope

Security reports are welcomed for the public NormVM verification stack (`https://github.com/KhalilouKarl/normvm`):

- **Formal Soundness & Parity Defects:** Discrepancies between Lean 4 kernel proofs (`lean/NormVM/*.lean`) and `#![no_std]` Rust / WebAssembly evaluators (`crates/normvm-core/`, `crates/normvm-wasm*`), integer overflow or sign-extension edge cases, or unintended proof bypasses (`sorry`, `axiom`, `native_decide`).
- **CLI, JSON/MCP & Schema Parsing Bugs:** Crashes, panics, or malformed envelope handling in `crates/normvm-cli/` or schema validation defects against `schemas/mcp_tools.json`.
- **Browser Showcase & WASM Sandbox Issues:** Cross-site scripting (XSS), `#scenario=` URL deserialization flaws, or regressions violating air-gapped zero-egress browser execution (`Content-Security-Policy: connect-src 'none'`) in `site/`.

---

## Reporting a Vulnerability

Please **do not** disclose unpatched security or soundness vulnerabilities in public GitHub issues or pull requests.

To report an issue confidentially:

1. **GitHub Private Security Advisory (Preferred):** Submit a private report via [GitHub Security Advisories](https://github.com/KhalilouKarl/normvm/security/advisories/new) on `KhalilouKarl/normvm`.
2. **Direct Maintainer Contact:** Message **Khalil Ounzarni** directly on [LinkedIn](https://www.linkedin.com/in/khalil-ounzarni/) referencing `[NormVM Security]` to arrange an encrypted PGP/disclosure channel.

Please include:
- Affected component (`lean/`, `crates/`, `schemas/`, or `site/`) and commit SHA
- Minimal reproducible input JSON, CLI invocation, or Lean witness snippet
- Expected vs. observed output and potential impact

We aim to acknowledge reports within **3 business days** and coordinate fixes or public advisories promptly once verified.

---

## Non-Advice & Statutory Boundary (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`)

NormVM is a formal verification and statutory research artifact (*Forschungsartefakt*). It provides **keine Rechts- oder Steuerberatung** (**no individualized legal or tax advice** under `§ 2 RDG` or `§§ 2, 5 StBerG`) and creates no privileged attorney-client confidentiality (`§ 203 StGB`). Security advisories address software integrity and verification soundness, not legal liability or individualized compliance advice.
