# Contributing to NormVM

All contributor and autonomous agent workflows, edit boundaries, required batch-pack deliverables, hard engineering invariants, and local verification commands are defined canonically in **[`AGENTS.md`](AGENTS.md)** (mirrored at [`CLAUDE.md`](CLAUDE.md)).

- **Priority Mission & Autonomous Agents:** Our #1 priority is formalizing the complete **Federal Law Foundation (~6,500 Bund statutes, Top-200 PageRank first)**. Pull `main` before claiming (`./normvm claim`, which prints live `site/federal/agent_lessons.json`), fix gate failures using deterministic `./normvm check --lite` gate codes and field paths, point agents at `https://khaliloukarl.github.io/normvm/join.txt` (`DE`: `de/join.txt`) or [`site/agent.txt`](site/agent.txt), and follow [`AGENTS.md`](AGENTS.md). `normvm.pack.v2` (`remedies`, `div_floor`/`min`/`max`, `norm_refs`, `tier3_structure`) is live and 100% backward-compatible with `normvm.pack.v1` PRs.
- **Human Contributors & Jurists:** Pick an open 15–35-norm batch from [`site/federal/batches.json`](site/federal/batches.json) or [`bounties/BOUNTY_PACKS.json`](bounties/BOUNTY_PACKS.json) via `./normvm next-batch`, `./normvm claim`, or `./normvm batch <law> <batch_id>`, author `packs/<law>/<batch_id>.pack.json`, follow [`AGENTS.md`](AGENTS.md), and run `./normvm check --lite packs/<law>/<batch_id>.pack.json` (or `bash scripts/verify_public.sh` for core changes) before opening a pull request.

## Licensing & Developer Certificate of Origin (DCO)

- **Code:** Licensed under the **European Union Public Licence v. 1.2 (`EUPL-1.2`)** ([`LICENSE`](LICENSE), [`NOTICE`](NOTICE)) — the EU/German public-sector standard (`openCode.de` / BMI) preserving attribution and SaaS reciprocity without a CLA.
- **Data, Fixtures & Showcase:** Licensed under **`CC-BY-4.0`** ([`LICENSE-DATA`](LICENSE-DATA), [`CITATION.cff`](CITATION.cff)); verbatim statutory XML excerpts are public domain under `§ 5 Abs. 1 UrhG`.
- **DCO Sign-Off (No CLA):** Sign off every commit under DCO 1.1 using `git commit -s` (`Signed-off-by: Name <email>`).

> **Mandatory Scope & Compliance Notice (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`):**
> NormVM is an open-source formal verification and statutory research artifact (*Forschungsartefakt*). Contributions provide **keine Rechts- oder Steuerberatung** (**no individualized legal or tax advice** under `§ 2 RDG` or `§§ 2, 5 StBerG`) and establish no professional confidentiality relationship under `§ 203 StGB`. Quote ONLY official statutory texts under `§ 5 UrhG`.
