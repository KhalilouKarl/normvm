# SGB 6 § 235 — Regelaltersrente, Geburtsjahrgang und Altersuntergrenze (Formal Specification)

Formal specification of `SGB 6 § 235 Abs. 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides the birth-cohort gate, the two conditions of Nr. 1 and Nr. 2, and the age floor of 65 years stated in the final sentence. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at 64 versus 65 completed years.

**Scope of the pinned slice.** The pinned slice contains only the 1964 birth-cohort gate, the two conditions of Nr. 1 and Nr. 2, and the sentence that the Regelaltersgrenze is reached no earlier than the completion of the 65th year of life. The sinneinheit title refers to a staircase from 65 to 67 years in exact months. That staircase is not in the slice and is not modelled. Whether the Regelaltersgrenze has been reached is therefore an input (`regelaltersgrenzeReached`), not computed from a birth-year rule.

## Official Statutory Text (`§ 5 UrhG`)

### § 235 SGB 6 — Regelaltersrente (Abs. 1)
<!-- @ref(sgb_6, § 235 Abs. 1, 756200, 756620, 0f5b4ad78e910cd3d626ff3c2b493088511f487f4d2df1acb05448283603174f) -->
```xml-slice
<P>(1) Versicherte, die vor dem 1. Januar 1964 geboren sind, haben Anspruch auf Regelaltersrente, wenn sie <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Regelaltersgrenze erreicht und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die allgemeine Wartezeit erfüllt</LA></DD></DL>haben. Die Regelaltersgrenze wird frühestens mit Vollendung des 65. Lebensjahres erreicht.</P>
```

## Elements and Inputs

| Element | Statutory anchor | Lean field |
|---|---|---|
| G | Versicherte, die vor dem 1. Januar 1964 geboren sind (Abs. 1) | `bornBefore1964` |
| E1 | die Regelaltersgrenze erreicht (Abs. 1 Nr. 1) | `regelaltersgrenzeReached` |
| E2 | die allgemeine Wartezeit erfüllt (Abs. 1 Nr. 2) | `wartezeitFulfilled` |
| F | Die Regelaltersgrenze wird frühestens mit Vollendung des 65. Lebensjahres erreicht (Abs. 1, letzter Satz) | `ageYears >= 65` |

`ageYears` is the number of completed years of age (`Int`). The floor of 65 is a necessary condition in the slice, so `Holds` also requires `ageYears >= 65`.

## Three-Valued Verdict

- **`Holds`:** the person was born before 1 January 1964, E1 and E2 hold, and the completed age is at least 65.
- **`Negated`:** the person was born before 1 January 1964, but at least one of E1, E2 or the age floor fails. Example: E1 and E2 hold, but the completed age is 64, below the 65 floor.
- **`Silent`:** the person was not born before 1 January 1964. The cohort gate of Abs. 1 is not engaged, so this model does not decide the case.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: completed age 64 (`Negated`) versus completed age 65 (`Holds`), with all other inputs fixed and the age rising by exactly one year.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Contested Doctrine (*Streitstand*)

No doctrinal split is recorded for this unit. The model takes the Regelaltersgrenze reached as a Boolean input, so it does not decide the cohort-specific age. `registers/forks.json` is outside this cluster's target directory and is not edited.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
