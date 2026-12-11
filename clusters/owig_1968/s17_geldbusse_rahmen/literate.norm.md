# OWiG § 17 — Geldbußenrahmen (Formal Specification)

Formal specification of `OWiG § 17 Abs. 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides whether a fine is imposed (scope gate), whether the minimum of five euros is reached, and whether the default ceiling of one thousand euros is respected. Amounts are in EUR cents. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at 100000 versus 100001 cents.

## Official Statutory Text (`§ 5 UrhG`)

### § 17 OWiG — Geldbuße, Rahmen (Absatz 1)
<!-- @ref(owig_1968, § 17 Abs. 1, 97948, 98077, 35ff3c067e04e0eb6adeb7d468b60faf31ffed7d6ecbf9634b757e529ce5a6cc) -->
```xml-slice
<P>(1) Die Geldbuße beträgt mindestens fünf Euro und, wenn das Gesetz nichts anderes bestimmt, höchstens eintausend Euro.</P>
```

## Elements and Inputs

| Element | Statutory anchor | Lean field |
|---|---|---|
| E1 | eine Geldbuße wird festgesetzt (scope gate) | `fineImposed` |
| E2 | Mindestbetrag: mindestens fünf Euro (§ 17 Abs. 1, erster Teil) | `amountCents` ≥ 500 |
| E3 | Höchstbetrag: höchstens eintausend Euro, wenn das Gesetz nichts anderes bestimmt | `amountCents` ≤ 100000, unless `specialLawSetsMaximum` |
| — | wenn das Gesetz nichts anderes bestimmt (condition of E3) | `specialLawSetsMaximum` |

Amounts are integers in EUR cents: five euros is 500 and one thousand euros is 100000. The pinned slice gives the default ceiling only. A specific law that sets another maximum is an input, and this cluster does not model its amount.

## Three-Valued Verdict

- **`Holds`:** E1 holds, the amount is at least 500 cents, and either the special law sets its own maximum or the amount is at most 100000 cents. Example: a fine of 500 euros (50000 cents) with no special maximum.
- **`Negated`:** E1 holds but the minimum fails, or the default ceiling applies and the amount exceeds it. Example: a fine of 1000.01 euros (100001 cents) with no special maximum.
- **`Silent`:** E1 fails. No fine is imposed, so § 17 Abs. 1 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 100000 cents (`Holds`) versus 100001 cents (`Negated`) under the default ceiling, with the amount rising by exactly one cent.
- `export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope of the Slice

The pinned slice quotes `§ 17 Abs. 1` only. Ceilings set by other statutes are not in it and are not modelled; for those, `specialLawSetsMaximum` is true and only the minimum is checked. The sinneinheit label of this bounty mentions the same default ceiling and minimum, and both are in the slice.

## Contested Doctrine (*Streitstand*)

The slice does not say how the amount is determined within the range, nor how the minimum interacts with other sanction provisions. This cluster takes the amount and the three flags as inputs and does not decide them. Recording any recognized doctrinal split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
