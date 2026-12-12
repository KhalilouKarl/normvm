# NormCore — Protected Verification Kernel Contracts

`NormCore/` holds the maintainer-locked schema contracts, SSH signer keys, and legal notice templates reviewed via `CODEOWNERS` for 15–35-norm batch packs (`packs/<law>/<batch_id>.pack.json`) and compiled clusters:

- `NormCore/pack.schema.json` — JSON Schema (`normvm.pack.v1`) for contributor batch-pack PRs in `packs/<law>/<batch_id>.pack.json`.
- `NormCore/bounty_pack.schema.json` — JSON Schema for curated statutory bounty metadata in `bounties/*/BOUNTY_PACK.json`.
- `NormCore/manifest.schema.json` — JSON Schema (`EUR_CENTS_AND_ISO8601_ONLY`, 3-valued `StatutoryVerdict`, opposing seats, `ui_calculator`) for compiled clusters.
- `NormCore/rdg_banner.json` — Mandatory non-advice banner injected into generated seat calculators.
- `NormCore/allowed_signers` — Maintainer SSH signer keys for HG1 legal review gates.

All contributor edit boundaries, engineering invariants, Lean 4 / Rust parity requirements, and verification commands are defined canonically in [`AGENTS.md`](../AGENTS.md).

> **Mandatory Research Boundary (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`):** NormVM is a scientific *research artifact* (*Forschungsartefakt*) providing **no legal or tax advice** (**keine Rechts- oder Steuerberatung**) and establishing no confidentiality obligation under `§ 203 StGB`. Quote ONLY verbatim official statutory texts under `§ 5 UrhG`.
