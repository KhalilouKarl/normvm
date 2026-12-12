# BUrlG § 3 — Mindesturlaub (Formal Specification)

Formal specification of `BUrlG § 3 Abs. 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides whether the annual leave granted meets the statutory minimum of 24 Werktage. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at 23 versus 24 Werktage.

## Official Statutory Text (`§ 5 UrhG`)

### § 3 BUrlG — Dauer des Urlaubs (Absatz 1)
<!-- @ref(burlg, § 3, 2554, 2618, 2d9b4283d7e3a3197923c9a79712b952873646699b8965ad7daa8e92b7bc2170) -->
```xml-slice
<P>(1) Der Urlaub beträgt jährlich mindestens 24 Werktage.</P>
```

## Inputs

| Input | Statutory anchor | Lean field |
|---|---|---|
| Scope gate: employment relation within the Bundesurlaubsgesetz | Geltungsbereich (not quoted in this slice) | `inScope` |
| Annual leave granted for the year, in Werktage | § 3 Abs. 1: jährlich mindestens 24 Werktage | `annualLeaveDays` |

## Three-Valued Verdict

- **`Holds`:** `inScope` is true and `annualLeaveDays` is at least 24. The § 3 Abs. 1 minimum is met.
- **`Negated`:** `inScope` is true and `annualLeaveDays` is below 24. Example: 20 Werktage.
- **`Silent`:** `inScope` is false. § 3 Abs. 1 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 23 Werktage (`Negated`) versus 24 Werktage (`Holds`), with the day count rising by exactly one.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope Note

The slice quotes only § 3 Abs. 1. The personal scope of the Bundesurlaubsgesetz is not in the slice and is taken as the Boolean input `inScope`. The slice also does not define Werktage, so the count is taken as given. Leave periods beyond the annual minimum are not modelled.

## Contested Doctrine (*Streitstand*)

The slice does not say how partial years or the counting of Werktage are handled. This cluster takes `annualLeaveDays` as an input and does not decide those questions. No appellate split is recorded here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
