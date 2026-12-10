# NormCore — Protected Verification Kernel Contracts

`NormCore/` holds the maintainer-locked schema contracts and legal notice templates reviewed via `CODEOWNERS` and shared by every atomic cluster in `clusters/<law>/<sinneinheit>/`:

- `NormCore/manifest.schema.json` — JSON Schema (`EUR_CENTS_AND_ISO8601_ONLY`, 3-valued `StatutoryVerdict`, opposing seats, `ui_calculator`).
- `NormCore/rdg_banner.json` — Mandatory non-advice banner injected into generated seat calculators.

All contributor edit boundaries, engineering invariants, Lean 4 / Rust parity requirements, and verification commands are defined canonically in [`AGENTS.md`](../AGENTS.md).

> **Mandatory Research Boundary (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`):** NormVM is a scientific *research artifact* (*Forschungsartefakt*) providing **no legal or tax advice** (**keine Rechts- oder Steuerberatung**) and establishing no confidentiality obligation under `§ 203 StGB`. Quote ONLY verbatim official statutory texts under `§ 5 UrhG`.
