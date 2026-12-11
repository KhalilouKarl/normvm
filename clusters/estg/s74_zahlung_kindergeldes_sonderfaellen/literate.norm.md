# EStG § 74 — Zahlung des Kindergeldes in Sonderfällen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 74, 1351418, 1352245, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Das für ein Kind festgesetzte Kindergeld nach § 66 Absatz 1 kann an das Kind ausgezahlt werden, wenn der Kindergeldberechtigte ihm gegenüber seiner gesetzlichen Unterhaltspflicht nicht nachkommt. <SUP class="Rec">2</SUP>Dies gilt auch, wenn der Kindergeldberechtigte mangels Leistungsfähigkeit nicht unterhaltspflichtig ist oder nur Unterhalt in Höhe eines Betrags zu leisten braucht, der geringer ist als das für die Auszahlung in Betracht kommende Kindergeld. <SUP class="Rec">3</SUP>Die Auszahlung kann auch an die Person oder Stelle erfolgen, die dem Kind Unterhalt gewährt.</P><P>(2) Für Erstattungsansprüche der Träger von Sozialleistungen gegen die Familienkasse gelten die §§ 102 bis 109 und 111 bis 113 des Zehnten Buches Sozialgesetzbuch entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 74 Abs. 1** (Auszahlung des für ein Kind festgesetzten Kindergeldes an das Kind). Sentence 1 carries the rule (`kann an das Kind ausgezahlt werden, wenn der Kindergeldberechtigte ihm gegenüber seiner gesetzlichen Unterhaltspflicht nicht nachkommt`). Sentence 2 (`Dies gilt auch, wenn ...`) extends the same consequence to two further cases, which are modelled together as one element. The consequence itself (payment to the child may be made) is not an input element.

Out of scope: Abs. 1 Satz 3 (payment to a person or body that grants maintenance to the child, an alternative payee rule and not a condition), and Abs. 2 (Erstattungsansprüche, a cross-reference to §§ 102 bis 109 and 111 bis 113 SGB X). The amount of the Kindergeld and the amount of maintenance are not modelled; Satz 2 enters only as the Boolean `mangels_leistungsfaehigkeit_oder_geringerer_unterhalt`, which records whether either case applies.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `kindergeld_festgesetzt` (trigger) | BOOL | `Das für ein Kind festgesetzte Kindergeld nach § 66 Absatz 1` (Abs. 1 Satz 1) | `kindergeldFestgesetzt` |
| `unterhalt_nicht_erfuellt` | BOOL | `wenn der Kindergeldberechtigte ihm gegenüber seiner gesetzlichen Unterhaltspflicht nicht nachkommt` (Satz 1) | `unterhaltNichtErfuellt` |
| `mangels_leistungsfaehigkeit_oder_geringerer_unterhalt` | BOOL | `Dies gilt auch, wenn der Kindergeldberechtigte mangels Leistungsfähigkeit nicht unterhaltspflichtig ist oder nur Unterhalt in Höhe eines Betrags zu leisten braucht, der geringer ist als das für die Auszahlung in Betracht kommende Kindergeld` (Satz 2) | `mangelsLeistungsfaehigkeitOderGeringer` |

No element is an integer: the thresholds in Satz 2 (`geringer ist als das ... Kindergeld`) are a comparison of amounts that the slice does not state as numbers, so the comparison is recorded as the Boolean answer of the question. The consequence is not an input element. `Holds` means that the consequence of Abs. 1 applies.

## Verdict rule

- **`Holds`:** `kindergeld_festgesetzt` holds, and `unterhalt_nicht_erfuellt` or `mangels_leistungsfaehigkeit_oder_geringerer_unterhalt` holds (`holds` = `all` of the trigger and `any` of the two conditions).
- **`Negated`:** the trigger holds but neither condition holds. Example: `factsNegated` in `core.lean`.
- **`Silent`:** the trigger fails. No Kindergeld is fixed for the child, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS74`):
- `silent_witness`, `negated_witness`, `holds_witness`, `holds_satz2_witness` (decided by kernel evaluation).
- `boundary_witness`: the same Kindergeld fixed case with the Satz 1 condition present (`Holds`) versus absent (`Negated`). Only `unterhalt_nicht_erfuellt` differs.
- `holds_requires_trigger_and_condition`: `Holds` forces the trigger and at least one of the two conditions.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/kind.json` (Kind) and `seats/kindergeldberechtigter.json` (Kindergeldberechtigter). The Satz 2 seat question covers both alternatives of the element (no capacity to maintain, and maintenance below the Kindergeld amount) in one question. `tests/mirror_cases.json` holds eight cases, one per vector of the three Boolean elements: three `Holds` (Satz 1 only, Satz 2 only, both), one `Negated` (neither condition, which is also the isolated flip of each condition from a `Holds` vector), and four `Silent` (trigger absent, including the isolated trigger flips of the `Holds` vectors).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model the amount of Kindergeld, the amount of maintenance, the calculation of Leistungsfähigkeit, the choice of payee under Satz 3, or the reimbursement rules of Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
