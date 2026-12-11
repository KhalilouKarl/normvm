# ArbZG § 3 — Werktägliche Arbeitszeit (Formal Specification)

Formal specification of `ArbZG § 3 Satz 1 und 2` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides a daily working-time ceiling of 8 hours, with an extension to 10 hours only under the averaging condition. `core.lean` proves non-empty Silent, Negated and Holds witnesses, a boundary transition at 8 versus 9 hours, and an extension witness.

## Official Statutory Text (`§ 5 UrhG`)

### § 3 ArbZG — Arbeitszeit der Arbeitnehmer (Satz 1 und Satz 2)
<!-- @ref(arbzg, § 3, 4265, 4556, 1bb557bc762742bbbdcd897feccb2db1b1d162ec81ea79902eaeedb5a000695e) -->
```xml-slice
<P>Die werktägliche Arbeitszeit der Arbeitnehmer darf acht Stunden nicht überschreiten. Sie kann auf bis zu zehn Stunden nur verlängert werden, wenn innerhalb von sechs Kalendermonaten oder innerhalb von 24 Wochen im Durchschnitt acht Stunden werktäglich nicht überschritten werden.</P>
```

## Inputs

| Input | Statutory anchor | Lean field |
|---|---|---|
| Scope gate: Arbeitnehmer arbeitet werktags | werktägliche Arbeitszeit (§ 3 Satz 1) | `isEmployeeWorkday` |
| Actual working time that day, in whole hours | acht Stunden (§ 3 Satz 1), bis zu zehn Stunden (§ 3 Satz 2) | `dailyHours` |
| Averaging: im Durchschnitt acht Stunden werktäglich innerhalb von sechs Kalendermonaten oder 24 Wochen nicht überschritten | § 3 Satz 2 | `averagingCompliant` |

## Three-Valued Verdict

- **`Holds`:** a working day is in scope and either `dailyHours` is at most 8, or `dailyHours` is at most 10 and `averagingCompliant` is true. The § 3 limit is satisfied.
- **`Negated`:** a working day is in scope, `dailyHours` exceeds 8, and either it exceeds 10 or `averagingCompliant` is false. The § 3 limit is not satisfied.
- **`Silent`:** no working day is in scope (`isEmployeeWorkday` is false). § 3 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 8 hours (`Holds`) versus 9 hours without averaging (`Negated`), with the hour count rising by exactly one.
- `extension_witness`: 10 hours is `Holds` with averaging and `Negated` without it.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope Note

The slice does not define when a day counts as a working day, the rest periods, or the Ausnahmen in § 7. Those are not inputs here. The averaging condition is taken as one Boolean input and is not further decided.

## Contested Doctrine (*Streitstand*)

The slice does not settle how the averaging period is calculated when it spans several calendar months or weeks. This cluster takes `averagingCompliant` as a Boolean input and does not decide that question. No appellate split is recorded here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
