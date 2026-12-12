# ZPO § 64 — Hauptintervention

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 64, 186929, 187346, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Wer die Sache oder das Recht, worüber zwischen anderen Personen ein Rechtsstreit anhängig geworden ist, ganz oder teilweise für sich in Anspruch nimmt, ist bis zur rechtskräftigen Entscheidung dieses Rechtsstreits berechtigt, seinen Anspruch durch eine gegen beide Parteien gerichtete Klage bei dem Gericht geltend zu machen, vor dem der Rechtsstreit im ersten Rechtszug anhängig wurde.</P></Content>
```

## Tatbestand → elements

Modelled sentence: **§ 64 Satz 1** (single sentence of the norm, Hauptintervention). The norm has no other subsection. The whole sentence is modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `dispute_between_others_pending` (trigger) | BOOL | `ein Rechtsstreit zwischen anderen Personen anhängig geworden ist` | `disputeBetweenOthersPending` |
| `claims_subject_in_whole_or_part` | BOOL | `Wer die Sache oder das Recht, worüber ... ganz oder teilweise für sich in Anspruch nimmt` | `claimsSubjectInWholeOrPart` |
| `before_final_judgment` | BOOL | `bis zur rechtskräftigen Entscheidung dieses Rechtsstreits` | `beforeFinalJudgment` |

No element is an integer: the slice states no amount, day count or other number. The entitlement itself (`ist ... berechtigt`), the form of action (`Klage gegen beide Parteien`) and the venue (`bei dem Gericht ... im ersten Rechtszug anhängig`) are not input elements. They describe the consequence or the procedural form, and `Holds` already means that the entitlement applies.

## Verdict rule

- **`Silent`:** the trigger fails. No dispute between other persons is pending, so § 64 is not engaged.
- **`Holds`:** the trigger holds, the claim in whole or in part holds and the intervention is made before the final legally binding decision (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the claim or the time condition fails.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS64`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same intervention before final judgment, `Holds`, versus the same intervention after final judgment, `Negated`. Only `before_final_judgment` differs.
- `holds_requires_all_elements`: `Holds` forces the pending dispute, the claim and the time condition.
- `silent_requires_no_dispute`: `Silent` is reached only when no dispute between other persons is pending.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/hauptintervenient.json` (Hauptintervenient) and `seats/rechtsstreitpartei.json` (Partei des Rechtsstreits). The seat question for the claim covers both alternatives of the statute, `ganz` and `teilweise`. `tests/mirror_cases.json` holds eight cases: the `Holds` vector, all eight distinct input vectors of the three elements (`Holds`, `Negated` and `Silent`), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 64 are met in the input facts. It does not model how the facts are established, whether a claim is well-founded, the court's competence, or the procedural consequences of an intervention.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
