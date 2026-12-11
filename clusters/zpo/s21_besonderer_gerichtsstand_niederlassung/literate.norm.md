# ZPO § 21 — Besonderer Gerichtsstand der Niederlassung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 21, 145456, 146130, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Hat jemand zum Betrieb einer Fabrik, einer Handlung oder eines anderen Gewerbes eine Niederlassung, von der aus unmittelbar Geschäfte geschlossen werden, so können gegen ihn alle Klagen, die auf den Geschäftsbetrieb der Niederlassung Bezug haben, bei dem Gericht des Ortes erhoben werden, wo die Niederlassung sich befindet.</P><P>(2) Der Gerichtsstand der Niederlassung ist auch für Klagen gegen Personen begründet, die ein mit Wohn- und Wirtschaftsgebäuden versehenes Gut als Eigentümer, Nutznießer oder Pächter bewirtschaften, soweit diese Klagen die auf die Bewirtschaftung des Gutes sich beziehenden Rechtsverhältnisse betreffen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 21 Abs. 1** (besonderer Gerichtsstand der Niederlassung). The other subsection, **Abs. 2** (Gerichtsstand für Klagen gegen Bewirtschafter eines Gutes), is out of scope and is not modelled.

Within Abs. 1, the words `Hat jemand … eine Niederlassung, von der aus unmittelbar Geschäfte geschlossen werden` form one statutory fact (the branch is defined by its direct contracting), so they are modelled as one element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `operates_trade_enterprise` (trigger) | BOOL | `zum Betrieb einer Fabrik, einer Handlung oder eines anderen Gewerbes` | `operatesTradeEnterprise` |
| `direct_contract_branch` | BOOL | `eine Niederlassung, von der aus unmittelbar Geschäfte geschlossen werden` | `directContractBranch` |
| `claim_relates_to_branch_business` | BOOL | `alle Klagen, die auf den Geschäftsbetrieb der Niederlassung Bezug haben` | `claimRelatesToBranchBusiness` |

No element is an integer: the slice states no amount, period or count. The consequence (`können … bei dem Gericht des Ortes erhoben werden`) is not an input element. `Holds` means that the conditions of Abs. 1 are met, so that the forum at the place of the branch is available under the subsection.

## Verdict rule

- **`Holds`:** the trigger holds, `direct_contract_branch` holds and `claim_relates_to_branch_business` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but a further condition fails.
- **`Silent`:** the trigger fails. No trade enterprise is operated in the sense of Abs. 1, so the subsection is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS21`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with all conditions met, `Holds`, versus the same facts with `claim_relates_to_branch_business` absent, `Negated`. Only that element differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_no_trade`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (several failures), `Silent` (all false and a trigger-only case), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model whether a branch is a Niederlassung in the sense of case law beyond the words of the slice, the determination of the place of the branch, the Abs. 2 forum for estates, or the choice among several competent courts.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
