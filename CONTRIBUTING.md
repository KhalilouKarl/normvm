# Contributing to NormVM

All contributor and autonomous agent workflows, edit boundaries, required batch-pack deliverables, hard engineering invariants, and local verification commands are defined canonically in **[`AGENTS.md`](AGENTS.md)** (mirrored at [`CLAUDE.md`](CLAUDE.md)).

- **Autonomous Agents:** Point your agent at `https://khaliloukarl.github.io/normvm/join.txt` (`DE`: `de/join.txt`) or [`site/agent.txt`](site/agent.txt) and follow [`AGENTS.md`](AGENTS.md).
- **Human Contributors & Jurists:** Pick an open 15–35-norm batch from [`site/federal/batches.json`](site/federal/batches.json) via `./normvm next-batch`, `./normvm claim`, or `./normvm batch <law> <batch_id>`, author `packs/<law>/<batch_id>.pack.json`, follow [`AGENTS.md`](AGENTS.md), and run `./normvm check --lite packs/<law>/<batch_id>.pack.json` (or `bash scripts/verify_public.sh` for core changes) before opening a pull request.

## Licensing & Developer Certificate of Origin (DCO)

- **Code:** Licensed under the **European Union Public Licence v. 1.2 (`EUPL-1.2`)** ([`LICENSE`](LICENSE), [`NOTICE`](NOTICE)) — the EU/German public-sector standard (`openCode.de` / BMI) preserving attribution and SaaS reciprocity without a CLA.
- **Data, Fixtures & Showcase:** Licensed under **`CC-BY-4.0`** ([`LICENSE-DATA`](LICENSE-DATA), [`CITATION.cff`](CITATION.cff)); verbatim statutory XML excerpts are public domain under `§ 5 Abs. 1 UrhG`.
- **DCO Sign-Off (No CLA):** Sign off every commit under DCO 1.1 using `git commit -s` (`Signed-off-by: Name <email>`).

> **Mandatory Scope & Compliance Notice (`§ 2 RDG` · `§§ 2, 5 StBerG` · `§ 203 StGB`):**
> NormVM is an open-source formal verification and statutory research artifact (*Forschungsartefakt*). Contributions provide **keine Rechts- oder Steuerberatung** (**no individualized legal or tax advice** under `§ 2 RDG` or `§§ 2, 5 StBerG`) and establish no professional confidentiality relationship under `§ 203 StGB`. Quote ONLY official statutory texts under `§ 5 UrhG`.
