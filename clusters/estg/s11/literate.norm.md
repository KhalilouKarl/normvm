# EStG § 11 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 11, 454132, 455761, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Einnahmen sind innerhalb des Kalenderjahres bezogen, in dem sie dem Steuerpflichtigen zugeflossen sind. <SUP class="Rec">2</SUP>Regelmäßig wiederkehrende Einnahmen, die dem Steuerpflichtigen kurze Zeit vor Beginn oder kurze Zeit nach Beendigung des Kalenderjahres, zu dem sie wirtschaftlich gehören, zugeflossen sind, gelten als in diesem Kalenderjahr bezogen. <SUP class="Rec">3</SUP>Der Steuerpflichtige kann Einnahmen, die auf einer Nutzungsüberlassung im Sinne des Absatzes 2 Satz 3 beruhen, insgesamt auf den Zeitraum gleichmäßig verteilen, für den die Vorauszahlung geleistet wird. <SUP class="Rec">4</SUP>Für Einnahmen aus nichtselbständiger Arbeit gilt § 38a Absatz 1 Satz 2 und 3 und § 40 Absatz 3 Satz 2. <SUP class="Rec">5</SUP>Die Vorschriften über die Gewinnermittlung (§ 4 Absatz 1, § 5) bleiben unberührt.</P><P>(2) <SUP class="Rec">1</SUP>Ausgaben sind für das Kalenderjahr abzusetzen, in dem sie geleistet worden sind. <SUP class="Rec">2</SUP>Für regelmäßig wiederkehrende Ausgaben gilt Absatz 1 Satz 2 entsprechend. <SUP class="Rec">3</SUP><I>Werden Ausgaben für eine Nutzungsüberlassung von mehr als fünf Jahren im Voraus geleistet, sind sie insgesamt auf den Zeitraum gleichmäßig zu verteilen, für den die Vorauszahlung geleistet wird.</I> <SUP class="Rec">4</SUP>Satz 3 ist auf ein Damnum oder Disagio nicht anzuwenden, soweit dieses marktüblich ist. <SUP class="Rec">5</SUP>§ 42 der Abgabenordnung bleibt unberührt. <SUP class="Rec">6</SUP>Die Vorschriften über die Gewinnermittlung (§ 4 Absatz 1, § 5) bleiben unberührt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 11 Abs. 2 Satz 3 with the exception in Satz 4** (Vorauszahlung für eine Nutzungsüberlassung von mehr als fünf Jahren). The Satz 4 exception is modelled as one Boolean element. Out of scope: Abs. 1 (Zufluss-Regel für Einnahmen), Abs. 2 Satz 1 and Satz 2 (Zuordnung zum Kalenderjahr, which says only WHEN the consequence applies and is therefore not a condition), Abs. 2 Satz 5 and Satz 6 (cross-references to § 42 AO and § 4 Abs. 1, § 5, not modelled), and Abs. 2 Satz 3 itself as a consequence (the even distribution over the prepayment period is the result, not an input). The period "fünf Jahren" is a period in years and therefore a BOOL element, not an integer.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `prepaid_rental_expense` (trigger) | BOOL | `Werden Ausgaben für eine Nutzungsüberlassung` … `im Voraus geleistet` (Abs. 2 Satz 3) | `prepaidRentalExpense` |
| `prepayment_exceeds_five_years` | BOOL | `von mehr als fünf Jahren` (Abs. 2 Satz 3) | `prepaymentExceedsFiveYears` |
| `excluded_damnum_disagio_marktueblich` | BOOL | `Satz 3 ist auf ein Damnum oder Disagio nicht anzuwenden, soweit dieses marktüblich ist` (Abs. 2 Satz 4, exception) | `excludedDamnumDisagioMarktueblich` |

No element is an integer: the slice states no amount in EUR and no period in days; the only period is in years and is modelled as a BOOL. The consequence (`sind insgesamt auf den Zeitraum gleichmäßig zu verteilen`) is not an input element. `Holds` means that the conditions of Abs. 2 Satz 3 are met and the Satz 4 exception does not apply.

## Verdict rule

- **`Holds`:** the trigger holds, the prepayment exceeds five years, and `excluded_damnum_disagio_marktueblich` does not hold (`holds` = `all` of the trigger, the five-year element and `not` of the exception).
- **`Negated`:** the trigger holds but the prepayment does not exceed five years, or the Satz 4 exception applies.
- **`Silent`:** the trigger fails. No expense for a rental of use is prepaid, so Abs. 2 Satz 3 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS11`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the prepayment exceeding five years with the Satz 4 exception absent gives `Holds`; flipping only the five-year element gives `Negated`; flipping only the Satz 4 exception gives `Negated`.
- `holds_requires_all_elements`: `Holds` forces the trigger, the five-year element and the absence of the exception.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzamt.json` (Finanzamt). The seat question for the Satz 4 exception covers both statutory alternatives, Damnum and Disagio, together with the market-usual condition. `tests/mirror_cases.json` holds eight cases that cover all eight input vectors exactly once: `Holds` (C1), one isolated flip per element from the `Holds` vector (C2 trigger flip gives `Silent`; C3 five-year flip and C4 exception flip give `Negated`), and the remaining vectors (C5 `Negated`; C6, C7, C8 `Silent`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 3 are met for the facts given. Satz 4 applies `soweit` the Damnum or Disagio is market-usual, i.e. partially. A Boolean element cannot represent a partial application, so the model treats the exception as all-or-nothing for one expense. This is recorded as an open point and not resolved here. The model does not represent the amount distributed or the period over which it is distributed, nor the cross-reference to § 42 AO in Abs. 2 Satz 5.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
