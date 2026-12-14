# NormCore — Protected Verification Kernel Contracts

`NormCore/` holds the maintainer-locked schema contracts, SSH signer keys, and legal notice templates reviewed via `CODEOWNERS` for 15–35-norm batch packs (`packs/<law>/<batch_id>.pack.json`) and compiled clusters:

- **Schemas**: `NormCore/pack.schema.json` (`normvm.pack.v1` batch packs in `packs/<law>/<batch_id>.pack.json`), `NormCore/bounty_pack.schema.json` (`bounties/*/BOUNTY_PACK.json`), and `NormCore/manifest.schema.json` (`EUR_CENTS_AND_ISO8601_ONLY`, 3-valued `StatutoryVerdict`, opposing seats, `ui_calculator` for compiled clusters).
- **Governance & compliance**: `NormCore/rdg_banner.json` (mandatory non-advice banner for generated seat calculators) and `NormCore/allowed_signers` (maintainer SSH signer keys for HG1 legal review gates).

All contributor edit boundaries, engineering invariants, Lean 4 / Rust parity requirements, and verification commands are defined canonically in [`AGENTS.md`](../AGENTS.md).

> **Mandatory Research Boundary (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`):** NormVM is a scientific *research artifact* (*Forschungsartefakt*) providing **no legal or tax advice** (**keine Rechts- oder Steuerberatung**) and establishing no confidentiality obligation under `§ 203 StGB`. Quote ONLY verbatim official statutory texts under `§ 5 UrhG`.
