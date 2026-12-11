# VwGO § 80b — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 80b, 116996, 117744, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Die aufschiebende Wirkung des Widerspruchs und der Anfechtungsklage endet mit der Unanfechtbarkeit oder, wenn die Anfechtungsklage im ersten Rechtszug abgewiesen worden ist, drei Monate nach Ablauf der gesetzlichen Begründungsfrist des gegen die abweisende Entscheidung gegebenen Rechtsmittels. Dies gilt auch, wenn die Vollziehung durch die Behörde ausgesetzt oder die aufschiebende Wirkung durch das Gericht wiederhergestellt oder angeordnet worden ist, es sei denn, die Behörde hat die Vollziehung bis zur Unanfechtbarkeit ausgesetzt.</P><P>(2) Das Rechtsmittelgericht kann auf Antrag anordnen, daß die aufschiebende Wirkung fortdauert.</P><P>(3) § 80 Abs. 5 bis 8 und die §§ 80a und 80c gelten entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 80b Abs. 1 Satz 1, zweite Alternative** (Ende der aufschiebenden Wirkung, wenn die Anfechtungsklage im ersten Rechtszug abgewiesen worden ist: drei Monate nach Ablauf der gesetzlichen Begründungsfrist des gegen die abweisende Entscheidung gegebenen Rechtsmittels). Abs. 1 Satz 2 contributes the Ausnahme (`es sei denn, die Behörde hat die Vollziehung bis zur Unanfechtbarkeit ausgesetzt`). Out of scope: the first alternative of Abs. 1 Satz 1 (`mit der Unanfechtbarkeit`, a separate route to the same consequence), the general Satz 2 extension for suspended enforcement or restored suspensive effect beyond the Ausnahme, Abs. 2 (Rechtsmittelgericht) and Abs. 3 (cross-reference to § 80 Abs. 5 bis 8, §§ 80a, 80c).

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `suspensive_effect_pending` (trigger) | BOOL | `Die aufschiebende Wirkung des Widerspruchs und der Anfechtungsklage` (the subject that `endet`) | engages the norm; Silent when false |
| `klage_abgewiesen_erster_rechtszug` | BOOL | `wenn die Anfechtungsklage im ersten Rechtszug abgewiesen worden ist` | condition of the second alternative |
| `drei_monate_nach_begruendungsfrist` | BOOL | `drei Monate nach Ablauf der gesetzlichen Begründungsfrist des gegen die abweisende Entscheidung gegebenen Rechtsmittels` | condition (period in months, therefore BOOL, not an integer) |
| `vollziehung_bis_unanfechtbarkeit_ausgesetzt` | BOOL | `es sei denn, die Behörde hat die Vollziehung bis zur Unanfechtbarkeit ausgesetzt` | exception; its presence blocks the second alternative |

No element is an integer: the period is stated in months and the rule is modelled as a Boolean fact. The consequence (`endet`) is not an input element. `Holds` means that the end of the suspensive effect applies.

## Verdict rule

- **`Holds`:** `suspensive_effect_pending` and `klage_abgewiesen_erster_rechtszug` and `drei_monate_nach_begruendungsfrist` hold, and `vollziehung_bis_unanfechtbarkeit_ausgesetzt` does not (`holds` = `all` of the three positive elements and `not` of the exception).
- **`Negated`:** the trigger holds but at least one condition fails or the Ausnahme applies.
- **`Silent`:** the trigger fails. No suspensive effect is in place, so § 80b Abs. 1 is not engaged.

Reading note: the Ausnahme is applied to the second alternative only, as a blocking condition. This is one reading of the `Dies gilt auch … es sei denn` construction; it is recorded here so that it can be checked.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS80b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with the three-month period passed (`Holds`) versus not yet passed (`Negated`). Only `drei_monate_nach_begruendungsfrist` differs.
- `holds_requires_all_elements`: `Holds` forces the three positive conditions and the absence of the Ausnahme.
- `silent_requires_no_suspensive_effect`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/klaeger.json` (Kläger, action for annulment) and `seats/behoerde.json` (Behörde). `tests/mirror_cases.json` holds nine cases: `Holds` (C1), `Negated` with several failures (C2, C5, C6, C7, C8), `Silent` (C3, C9), and one isolated flip per element from the `Holds` vector C1 (C4 trigger flip gives `Silent`; C5, C6, C7 give `Negated`). No two input vectors are identical.

## Scope and limits

The verdict only states whether the conditions of the second alternative of Abs. 1 Satz 1 are met in the input facts. It does not model when the decision became unanfechtbar, how the Begründungsfrist is computed, or the court's power under Abs. 2 to order the continuation of the suspensive effect.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
