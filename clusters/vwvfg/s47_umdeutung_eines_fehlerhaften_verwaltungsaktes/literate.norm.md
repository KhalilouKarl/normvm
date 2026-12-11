# VwVfG § 47 — Umdeutung eines fehlerhaften Verwaltungsaktes

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 47, 126103, 127034, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Ein fehlerhafter Verwaltungsakt kann in einen anderen Verwaltungsakt umgedeutet werden, wenn er auf das gleiche Ziel gerichtet ist, von der erlassenden Behörde in der geschehenen Verfahrensweise und Form rechtmäßig hätte erlassen werden können und wenn die Voraussetzungen für dessen Erlass erfüllt sind.</P><P>(2) Absatz 1 gilt nicht, wenn der Verwaltungsakt, in den der fehlerhafte Verwaltungsakt umzudeuten wäre, der erkennbaren Absicht der erlassenden Behörde widerspräche oder seine Rechtsfolgen für den Betroffenen ungünstiger wären als die des fehlerhaften Verwaltungsaktes. Eine Umdeutung ist ferner unzulässig, wenn der fehlerhafte Verwaltungsakt nicht zurückgenommen werden dürfte.</P><P>(3) Eine Entscheidung, die nur als gesetzlich gebundene Entscheidung ergehen kann, kann nicht in eine Ermessensentscheidung umgedeutet werden.</P><P>(4) § 28 ist entsprechend anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 47 Abs. 1** (Umdeutung eines fehlerhaften Verwaltungsaktes in einen anderen Verwaltungsakt). Sentence 1 carries the conditions of the rule (`Ein fehlerhafter Verwaltungsakt kann in einen anderen Verwaltungsakt umgedeutet werden, wenn er auf das gleiche Ziel gerichtet ist, von der erlassenden Behörde in der geschehenen Verfahrensweise und Form rechtmäßig hätte erlassen werden können und wenn die Voraussetzungen für dessen Erlass erfüllt sind.`).

Out of scope: Abs. 2 (exclusions: contrary intent of the authority, less favourable legal consequences, and the case where the defective act could not be withdrawn), Abs. 3 (bound decisions cannot be converted into discretionary decisions), and Abs. 4 (`§ 28 ist entsprechend anzuwenden.`, a cross-reference to the hearing rule, not modelled).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `defective_act` (trigger) | BOOL | `Ein fehlerhafter Verwaltungsakt` (subject of Satz 1) | `defectiveAct` |
| `same_objective` | BOOL | `wenn er auf das gleiche Ziel gerichtet ist` | `sameObjective` |
| `lawful_form_and_procedure` | BOOL | `von der erlassenden Behörde in der geschehenen Verfahrensweise und Form rechtmäßig hätte erlassen werden können` | `lawfulFormAndProcedure` |
| `replacement_requirements_met` | BOOL | `wenn die Voraussetzungen für dessen Erlass erfüllt sind` | `replacementRequirementsMet` |

No element is an integer: the slice states no amount, period or count. The consequence (`in einen anderen Verwaltungsakt umgedeutet werden`) is not an input element. `Holds` means that the conditions of Abs. 1 are met, so the conversion is permitted under Abs. 1.

## Verdict rule

- **`Holds`:** the trigger holds and `same_objective`, `lawful_form_and_procedure` and `replacement_requirements_met` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three conditions fails.
- **`Silent`:** the trigger fails. No defective administrative act exists, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS47`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same defective act with all conditions met, `Holds`, versus the same act where only `same_objective` is absent, `Negated`.
- `holds_requires_all_elements`: `Holds` forces the trigger and every condition of Abs. 1.
- `silent_requires_no_defective_act`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/behoerde.json` (Erlassende Behörde) and `seats/betroffener.json` (Betroffene Person). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no defective act, all false), `Silent` (trigger flip from the `Holds` vector), and one isolated flip for each of the three remaining conditions (each gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model the exclusions in Abs. 2, the bound-decision limit in Abs. 3, the hearing rule referenced in Abs. 4, or the legal consequences of a conversion.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
