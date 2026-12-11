# EntgFG § 3 — Entgeltfortzahlung im Krankheitsfall (Formal Specification)

Formal specification of `EntgFG § 3 Abs. 1 und Satz 2` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides whether an incapacity period from illness without fault falls within the six-week entitlement, including the repeat-illness rule of Satz 2. `core.lean` proves non-empty Silent, Negated and Holds witnesses, a repeat-case witness, and a boundary transition at six versus seven weeks.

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
| Dauer der Arbeitsunfähigkeit in Wochen | bis zur Dauer von sechs Wochen (§ 3 Abs. 1 Satz 1) | `incapacityWeeks` |

The Satz 2 conditions are joined by "oder" in the slice, so either Nr. 1 or Nr. 2 opens the repeat claim.

## Three-Valued Verdict

- **`Holds`:** `isEmployee` is true, `illnessWithoutFault` is true, the repeat gate is open (no repeat illness, or Nr. 1 or Nr. 2 holds), and `incapacityWeeks` is at most 6.
- **`Negated`:** `isEmployee` is true, and the claim gate is closed (no fault-free illness, or a repeat illness with neither Satz 2 condition), or `incapacityWeeks` exceeds 6. Example: a repeat illness after 3 weeks with neither condition met.
- **`Silent`:** `isEmployee` is false. § 3 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `repeat_holds_witness`: a repeat illness with Satz 2 Nr. 1 met stays within the six-week entitlement.
- `boundary_witness`: six weeks (`Holds`) versus seven weeks (`Negated`), with the week count rising by exactly one.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope Note

The sinneinheit label mentions a four-week waiting period. That period is not in this slice, so it is not modelled and no statement is made about it here. The `sgb_4` dependency is also not quoted in this slice. The verdict is a statement about the six-week period under this slice only: a period longer than six weeks returns `Negated` for this norm, and that label does not say the employer owes nothing under other provisions.

## Contested Doctrine (*Streitstand*)

The slice does not define "Verschulden" or what counts as "dieselbe Krankheit". Those are taken as Boolean inputs and are not decided here. No appellate split is recorded in this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
