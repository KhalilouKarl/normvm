# EStG § 75 — Aufrechnung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 75, 1352485, 1353304, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) Mit Ansprüchen auf Erstattung von Kindergeld kann die Familienkasse gegen Ansprüche auf Kindergeld bis zu deren Hälfte aufrechnen, wenn der Leistungsberechtigte nicht nachweist, dass er dadurch hilfebedürftig im Sinne der Vorschriften des Zwölften Buches Sozialgesetzbuch über die Hilfe zum Lebensunterhalt oder im Sinne der Vorschriften des Zweiten Buches Sozialgesetzbuch über die Leistungen zur Sicherung des Lebensunterhalts wird.</P><P>(2) Absatz 1 gilt für die Aufrechnung eines Anspruchs auf Erstattung von Kindergeld gegen einen späteren Kindergeldanspruch eines mit dem Erstattungspflichtigen in Haushaltsgemeinschaft lebenden Berechtigten entsprechend, soweit es sich um laufendes Kindergeld für ein Kind handelt, das bei beiden berücksichtigt werden kann oder konnte.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 75 Abs. 1** (Aufrechnung eines Erstattungsanspruchs auf Kindergeld durch die Familienkasse gegen einen Kindergeldanspruch). Sentence 1 carries the rule: `Mit Ansprüchen auf Erstattung von Kindergeld kann die Familienkasse gegen Ansprüche auf Kindergeld bis zu deren Hälfte aufrechnen, wenn der Leistungsberechtigte nicht nachweist, dass er dadurch hilfebedürftig … wird.` The permission (`kann … aufrechnen`) is the consequence that `Holds` expresses. The measure (`bis zu deren Hälfte`) is not an element.

Out of scope: **Abs. 2** (`Absatz 1 gilt für die Aufrechnung … gegen einen späteren Kindergeldanspruch eines … in Haushaltsgemeinschaft lebenden Berechtigten entsprechend`), which applies Abs. 1 correspondingly to a later Kindergeld claim of a person in a household community. It is not modelled here.

The hardship alternatives (`im Sinne der Vorschriften des Zwölften Buches Sozialgesetzbuch … oder im Sinne der Vorschriften des Zweiten Buches Sozialgesetzbuch`) are one element, so that the "A or B" alternative is not split across elements.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `refund_claim_kindergeld` (trigger) | BOOL | `Mit Ansprüchen auf Erstattung von Kindergeld kann die Familienkasse` | `refundClaimKindergeld` |
| `offset_target_kindergeld_claim` | BOOL | `gegen Ansprüche auf Kindergeld` | `offsetTargetKindergeldClaim` |
| `beneficiary_proves_hardship` | BOOL | `wenn der Leistungsberechtigte nicht nachweist, dass er dadurch hilfebedürftig … wird` (the element is true when the proof is given, so the statutory `nicht nachweist` enters `holds` as `not`) | `beneficiaryProvesHardship` |

No element is an integer: the slice states the measure `bis zu deren Hälfte` only as the consequence, and no period, amount or count is given as a condition. The offset itself (`aufrechnen`) is not an input element.

## Verdict rule

- **`Holds`:** the trigger holds, `offset_target_kindergeld_claim` holds, and `beneficiary_proves_hardship` does not hold (`holds` = `all` of the trigger and the offset target, plus `not` of the hardship proof).
- **`Negated`:** the trigger holds but the offset target is absent or the beneficiary proves hardship. Example: `Negated` with the hardship proof present (`factsHardshipProven`).
- **`Silent`:** the trigger fails. No refund claim for Kindergeld is present, so § 75 Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS75`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same offset with the refund claim and the offset target present, `Holds` (no hardship proof), versus the same offset with the hardship proof present, `Negated`. Only `beneficiary_proves_hardship` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the offset target and the absence of the hardship proof.
- `silent_requires_no_refund_claim`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/familienkasse.json` (Familienkasse) and `seats/leistungsberechtigter.json` (Leistungsberechtigter). The hardship question in both seats covers both statutory alternatives (SGB XII and SGB II). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (hardship proven), `Negated` (no offset target), `Silent` (no refund claim, offset target present), `Silent` (all absent), `Silent` (no refund claim, hardship proven) and `Negated` (no offset target, hardship proven). Each element has one isolated flip from the `Holds` vector: the trigger flip gives `Silent`, the other two give `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, the amount of the offset (`bis zu deren Hälfte`), the household-community rule of Abs. 2, or the tax consequences of an offset.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
