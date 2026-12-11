# VwGO § 102 — Ladung zur mündlichen Verhandlung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 102, 149633, 150320, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Sobald der Termin zur mündlichen Verhandlung bestimmt ist, sind die Beteiligten mit einer Ladungsfrist von mindestens zwei Wochen, bei dem Bundesverwaltungsgericht von mindestens vier Wochen, zu laden. In dringenden Fällen kann der Vorsitzende die Frist abkürzen.</P><P>(2) Bei der Ladung ist darauf hinzuweisen, daß beim Ausbleiben eines Beteiligten auch ohne ihn verhandelt und entschieden werden kann.</P><P>(3) Die Gerichte der Verwaltungsgerichtsbarkeit können Sitzungen auch außerhalb des Gerichtssitzes abhalten, wenn dies zur sachdienlichen Erledigung notwendig ist.</P><P>(4) § 227 Abs. 3 Satz 1 der Zivilprozeßordnung ist nicht anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 102 Abs. 1** (Ladungsfrist zur mündlichen Verhandlung). Sentence 1 carries the duty to summon with a minimum notice period, once the hearing date is fixed. Sentence 2 carries the exception that the presiding judge may shorten the period in urgent cases. Abs. 2 (notice of the consequence of absence), Abs. 3 (sessions outside the court seat), and Abs. 4 (inapplicability of § 227 Abs. 3 Satz 1 ZPO) are out of scope and not modelled.

The consequence (`sind ... zu laden`) is not an input element. `Holds` means that the summons complies with Abs. 1.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `hearing_date_fixed` (trigger) | BOOL | `Sobald der Termin zur mündlichen Verhandlung bestimmt ist` | trigger |
| `notice_period_met` | BOOL | `mit einer Ladungsfrist von mindestens zwei Wochen, bei dem Bundesverwaltungsgericht von mindestens vier Wochen` | Satz 1, minimum period |
| `urgent_case` | BOOL | `In dringenden Fällen` | Satz 2, condition of the exception |
| `period_shortened_by_chair` | BOOL | `kann der Vorsitzende die Frist abkürzen` | Satz 2, exercise of the exception |

The minimum periods (two weeks, four weeks at the Bundesverwaltungsgericht) are stated in weeks, not days, so no integer element is used. The court-dependent period is folded into the single BOOL `notice_period_met`, which reads "met with the minimum period for the court concerned".

## Verdict rule

- **`Holds`:** the trigger holds, and either `notice_period_met` holds, or both `urgent_case` and `period_shortened_by_chair` hold. In Lean: `hearing_date_fixed && (notice_period_met || (urgent_case && period_shortened_by_chair))`.
- **`Negated`:** the trigger holds but neither alternative is satisfied.
- **`Silent`:** the trigger fails. No hearing date is fixed, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS102`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: a summons with the minimum period met (`Holds`) versus the same summons with the period not met and no urgent case (`Negated`). Only `notice_period_met` differs.
- `holds_requires_trigger_and_period`: `Holds` forces the trigger and one of the two alternatives.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). The seat question for `notice_period_met` names both statutory periods (two weeks; four weeks at the Bundesverwaltungsgericht). `tests/mirror_cases.json` holds nine cases: three `Holds`, three `Silent`, and three `Negated`. Three of the `Negated` cases are isolated flips of a `Holds` vector, one per element (trigger flip gives `Silent`). The flips of `urgent_case` and `period_shortened_by_chair` start from the urgent-case `Holds` vector, because each of these elements is only necessary in that branch.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model whether the summons was actually sent, when it was sent, how the periods are computed, whether a shortened period is reasonable in the circumstances, or the consequences of a summons that does not meet Abs. 1.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
