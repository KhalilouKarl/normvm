# KSchG § 1 — Soziale Rechtfertigung der Kündigung (Formal Specification)

Formal specification of `KSchG § 1 Abs. 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides whether a cancellation of an Arbeitnehmer is rechtsunwirksam under the tenure gate and the sozial ungerechtfertigt condition of § 1 Abs. 1. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at six versus seven months of tenure.

## Official Statutory Text (`§ 5 UrhG`)

### § 1 KSchG — Sozial ungerechtfertigte Kündigung, Unwirksamkeit (Absatz 1)
<!-- @ref(kschg, § 1, 1761, 2025, e4d9da79504ba8cda7ac849b01fd4e55232223ed2c5e40d982e670cfca3abdb5) -->
```xml-slice
<P>(1) Die Kündigung des Arbeitsverhältnisses gegenüber einem Arbeitnehmer, dessen Arbeitsverhältnis in demselben Betrieb oder Unternehmen ohne Unterbrechung länger als sechs Monate bestanden hat, ist rechtsunwirksam, wenn sie sozial ungerechtfertigt ist.</P>
```

## Inputs

| Input | Statutory anchor | Lean field |
|---|---|---|
| Scope gate: Kündigung gegenüber einem Arbeitnehmer | § 1 Abs. 1 (Kündigung gegenüber einem Arbeitnehmer) | `cancellationOfEmployee` |
| Arbeitsverhältnis ohne Unterbrechung im selben Betrieb oder Unternehmen | § 1 Abs. 1 | `uninterruptedSameEnterprise` |
| Dauer des Arbeitsverhältnisses in Monaten, gate: länger als sechs Monate | § 1 Abs. 1 | `tenureMonths` |
| Kündigung ist sozial ungerechtfertigt | § 1 Abs. 1 | `sociallyUnjustified` |

## Three-Valued Verdict

- **`Holds`:** `cancellationOfEmployee` is true, the employment relation was uninterrupted in the same Betrieb or Unternehmen, its tenure is more than six months, and the cancellation is sozial ungerechtfertigt. The operative consequence of § 1 Abs. 1 applies: the cancellation is rechtsunwirksam.
- **`Negated`:** `cancellationOfEmployee` is true, and the tenure gate is not passed (not uninterrupted, or tenure of six months or less), or the cancellation is not sozial ungerechtfertigt. The consequence does not apply. Example: three months of tenure.
- **`Silent`:** `cancellationOfEmployee` is false. § 1 Abs. 1 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: six months of tenure (`Negated`, the gate is not longer than six months) versus seven months (`Holds`), with the month count rising by exactly one.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope Note

The slice quotes only the first sentence of § 1 Abs. 1. Its tenure gate counts months as an integer input. The slice does not give the rule for partial months, so the Boolean and integer inputs are taken as given. The sinneinheit label refers to Sozialauswahl, which is in § 1 Abs. 3 and is not in this slice, so it is not modelled. The small-business exclusion is also not in this slice and is not modelled.

## Contested Doctrine (*Streitstand*)

The slice does not define "sozial ungerechtfertigt" and does not set out the content of the social-justification test. This cluster takes `sociallyUnjustified` as a Boolean input and does not decide that question. No appellate split is recorded in this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
