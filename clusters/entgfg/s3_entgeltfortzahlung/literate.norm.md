# EntgFG § 3 — Entgeltfortzahlung im Krankheitsfall (Formal Specification)

Formal specification of `EntgFG § 3 Abs. 1 und Satz 2` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides whether an incapacity period from illness without fault falls within the remaining six-week entitlement, including the repeat-illness rule of Satz 2. `core.lean` proves non-empty Silent, Negated and Holds witnesses, repeat-case witnesses (Negated and Holds), a Satz 2 reset witness, and a boundary transition at six versus seven weeks.

## Official Statutory Text (`§ 5 UrhG`)

### § 3 EntgFG — Anspruch auf Entgeltfortzahlung (Absatz 1 und Satz 2)
<!-- @ref(entgfg, § 3, 2938, 3857, 84c1be84ada9a2589fb0c494582580ea904ef16ab782b87e2f153b77365f108f) -->
```xml-slice
<P>(1) Wird ein Arbeitnehmer durch Arbeitsunfähigkeit infolge Krankheit an seiner Arbeitsleistung verhindert, ohne daß ihn ein Verschulden trifft, so hat er Anspruch auf Entgeltfortzahlung im Krankheitsfall durch den Arbeitgeber für die Zeit der Arbeitsunfähigkeit bis zur Dauer von sechs Wochen. Wird der Arbeitnehmer infolge derselben Krankheit erneut arbeitsunfähig, so verliert er wegen der erneuten Arbeitsunfähigkeit den Anspruch nach Satz 1 für einen weiteren Zeitraum von höchstens sechs Wochen nicht, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">er vor der erneuten Arbeitsunfähigkeit mindestens sechs Monate nicht infolge derselben Krankheit arbeitsunfähig war oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">seit Beginn der ersten Arbeitsunfähigkeit infolge derselben Krankheit eine Frist von zwölf Monaten abgelaufen ist.</LA></DD> </DL> </P>
```

## Inputs

| Input | Statutory anchor | Lean field |
|---|---|---|
| Scope gate: Arbeitnehmer | § 3 Abs. 1 Satz 1 (Arbeitnehmer) | `isEmployee` |
| Arbeitsunfähigkeit infolge Krankheit, ohne Verschulden | § 3 Abs. 1 Satz 1 | `illnessWithoutFault` |
| Erneute Arbeitsunfähigkeit infolge derselben Krankheit | § 3 Abs. 1 Satz 2 | `repeatIllness` |
| Nr. 1: mindestens sechs Monate nicht infolge derselben Krankheit arbeitsunfähig | § 3 Abs. 1 Satz 2 Nr. 1 | `sixMonthsWithoutSameIllness` |
| Nr. 2: seit Beginn der ersten Arbeitsunfähigkeit zwölf Monate abgelaufen | § 3 Abs. 1 Satz 2 Nr. 2 | `twelveMonthsSinceFirstIncapacity` |
| Ordinal week of the current incapacity, 1 = first week | bis zur Dauer von sechs Wochen (§ 3 Abs. 1 Satz 1) | `assessedWeek : Int` |
| Weeks already paid for an earlier incapacity from the same illness | bis zur Dauer von sechs Wochen (§ 3 Abs. 1 Satz 1 und Satz 2) | `priorWeeksSameIllness : Int` |

The Satz 2 conditions are joined by "oder" in the slice, so either Nr. 1 or Nr. 2 opens the repeat claim.

## Remaining-Allowance Model

The model reads the six-week period as a remaining allowance. Each incapacity period draws on the same six-week entitlement, and weeks already used are not restored unless Satz 2 applies.

- `countedPrior` is `priorWeeksSameIllness` when `repeatIllness` is true and neither Nr. 1 nor Nr. 2 holds. In every other case `countedPrior` is 0.
- A Satz 2 reset (Nr. 1 or Nr. 2) renews the six-week entitlement, so earlier weeks are not counted against it.
- Without a reset, the six-week cap is not renewed, but weeks not yet used remain. The current incapacity may therefore run only for the weeks left.

## Three-Valued Verdict

- **`Holds`:** `isEmployee` is true, `illnessWithoutFault` is true, `assessedWeek` is at least 1, and `assessedWeek + countedPrior` is at most 6.
- **`Negated`:** `isEmployee` is true, and either `illnessWithoutFault` is false, `assessedWeek` is below 1, or `assessedWeek + countedPrior` exceeds 6. Example: a repeat illness in week 6 after one prior week, with neither Satz 2 condition met.
- **`Silent`:** `isEmployee` is false. § 3 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness` (fault-based illness), `holds_witness` (first illness, week 3): non-empty, decided by kernel evaluation.
- `repeat_holds_witness`: repeat illness, no Satz 2 reset, one prior week, week 5 (5 + 1 = 6) stays `Holds`.
- `repeat_negated_witness`: the same repeat case in week 6 (6 + 1 = 7) is `Negated`.
- `reset_holds_witness`: repeat illness with Satz 2 Nr. 1 met, six prior weeks, week 6 is `Holds`, because the prior weeks are not counted.
- `boundary_witness`: first illness, week 6 (`Holds`) versus week 7 (`Negated`), with the week count rising by exactly one.

`export.lean`: `evalVerdict` restates the same rule, checked by `export_holds_witness`, `export_negated_witness`, `export_repeat_holds_witness`, `export_reset_witness` and `export_silent_witness`.

## Limits

- **Reading of the slice.** The slice fixes the six-week cap and the two Satz 2 conditions. It does not say in terms how weeks from an earlier incapacity are counted against a later one. The remaining-allowance reading is the model's interpretation. It is not a quotation of the slice.
- **Input contract.** `assessedWeek` and `priorWeeksSameIllness` are taken as given. The model does not check that they are consistent with the dates of earlier incapacities. `priorWeeksSameIllness` is not validated for negative values.
- **Scope note.** The sinneinheit label mentions a four-week waiting period. That period is not in this slice, so it is not modelled and no statement is made about it here. The `sgb_4` dependency is also not quoted in this slice. The verdict is a statement about the six-week period under this slice only: a period beyond the remaining allowance returns `Negated` for this norm, and that label does not say the employer owes nothing under other provisions.
- **Doctrine.** The slice does not define "Verschulden" or what counts as "dieselbe Krankheit". Those are taken as Boolean inputs and are not decided here. No appellate split is recorded in this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
