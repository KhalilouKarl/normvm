# ZPO § 116 — Partei kraft Amtes; juristische Person; parteifähige Vereinigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 116, 246949, 248072, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Prozesskostenhilfe erhalten auf Antrag <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">eine Partei kraft Amtes, wenn die Kosten aus der verwalteten Vermögensmasse nicht aufgebracht werden können und den am Gegenstand des Rechtsstreits wirtschaftlich Beteiligten nicht zuzumuten ist, die Kosten aufzubringen;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">eine juristische Person oder parteifähige Vereinigung, die im Inland, in einem anderen Mitgliedstaat der Europäischen Union oder einem anderen Vertragsstaat des Abkommens über den Europäischen Wirtschaftsraum gegründet und dort ansässig ist, wenn die Kosten weder von ihr noch von den am Gegenstand des Rechtsstreits wirtschaftlich Beteiligten aufgebracht werden können und wenn die Unterlassung der Rechtsverfolgung oder Rechtsverteidigung allgemeinen Interessen zuwiderlaufen würde.</LA></DD></DL>§ 114 Absatz 1 Satz 1 letzter Halbsatz und Absatz 2 ist anzuwenden. Können die Kosten nur zum Teil oder nur in Teilbeträgen aufgebracht werden, so sind die entsprechenden Beträge zu zahlen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 116 Nr. 2** (Prozesskostenhilfe für eine juristische Person oder parteifähige Vereinigung). The rule is the clause `eine juristische Person oder parteifähige Vereinigung, die im Inland, ... gegründet und dort ansässig ist, wenn ... ; und wenn ...`. Nr. 1 (`eine Partei kraft Amtes`) is out of scope. The cross-reference to `§ 114 Absatz 1 Satz 1 letzter Halbsatz und Absatz 2` is not modelled, and so is the partial-payment sentence (`Können die Kosten nur zum Teil ...`), which states a consequence and not a condition.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `is_legal_person_or_association` (trigger) | BOOL | `eine juristische Person oder parteifähige Vereinigung` | `legalPersonOrAssociation` |
| `founded_and_seated_in_scope` | BOOL | `die im Inland, in einem anderen Mitgliedstaat der Europäischen Union oder einem anderen Vertragsstaat des Abkommens über den Europäischen Wirtschaftsraum gegründet und dort ansässig ist` | `foundedAndSeatedInScope` |
| `costs_not_raisable_by_entity_or_beneficiaries` | BOOL | `wenn die Kosten weder von ihr noch von den am Gegenstand des Rechtsstreits wirtschaftlich Beteiligten aufgebracht werden können` | `costsNotRaisable` |
| `omission_contrary_to_general_interests` | BOOL | `wenn die Unterlassung der Rechtsverfolgung oder Rechtsverteidigung allgemeinen Interessen zuwiderlaufen würde` | `omissionContrary` |

No element is an integer: the Nr. 2 text states no amount, period or count. The consequence (`Prozesskostenhilfe erhalten`) is not an input element. `Holds` means that the conditions of Nr. 2 are met.

## Verdict rule

- **`Holds`:** the trigger holds, and `founded_and_seated_in_scope`, `costs_not_raisable_by_entity_or_beneficiaries` and `omission_contrary_to_general_interests` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three remaining conditions fails.
- **`Silent`:** the trigger fails. The applicant is not a juristische Person or parteifähige Vereinigung, so Nr. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS116`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same legal person with all conditions met, `Holds`, versus the same legal person with `costs_not_raisable_by_entity_or_beneficiaries` set to false, `Negated`. Only that element differs.
- `holds_requires_all_elements`: `Holds` forces every condition of Nr. 2.
- `silent_requires_trigger_absent`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller.json` (antragstellende Partei) and `seats/gegenpartei.json` (Gegenpartei). The seat questions cover each alternative of the seat element (Inland, another EU Member State, another EEA contracting state) and both alternatives of the trigger (juristische Person, parteifähige Vereinigung). `tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (multiple failures), `Silent` (natural person with no conditions), a trigger-only `Silent` flip from the `Holds` vector, and one isolated flip per remaining element from the `Holds` vector (each `Negated`).

## Scope and limits

The verdict only states whether the conditions of Nr. 2 are met in the input facts. It does not model the economic circumstances of the applicant or of the beneficially interested parties, the assessment of the general interest, the partial-payment rule, or Nr. 1.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
