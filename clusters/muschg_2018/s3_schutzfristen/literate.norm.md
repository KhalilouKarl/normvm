# MuSchG § 3 — Schutzfrist vor der Entbindung (Formal Specification)

Formal specification of `§ 3 Abs. 1 MuSchG` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel takes a scope flag, the calendar days remaining until the expected day of birth, and an express consent flag as inputs. It decides whether the employer's prohibition on employing the pregnant woman applies in the six weeks (42 days) before birth. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at 42 versus 43 days before the expected birth.

## Official Statutory Text (`§ 5 UrhG`)

### § 3 Abs. 1 MuSchG — Schutzfrist vor der Entbindung (Satz 1 bis 4)
<!-- @ref(muschg_2018, § 3 Abs. 1 MuSchG, 18611, 19279, 86e5885e53bbddbfda7733ac5a400a91b697ff361b7c607b81f5072205c5bbde) -->
```xml-slice
<P>(1) Der Arbeitgeber darf eine schwangere Frau in den letzten sechs Wochen vor der Entbindung nicht beschäftigen (Schutzfrist vor der Entbindung), soweit sie sich nicht zur Arbeitsleistung ausdrücklich bereit erklärt. Sie kann die Erklärung nach Satz 1 jederzeit mit Wirkung für die Zukunft widerrufen. Für die Berechnung der Schutzfrist vor der Entbindung ist der voraussichtliche Tag der Entbindung maßgeblich, wie er sich aus dem ärztlichen Zeugnis oder dem Zeugnis einer Hebamme oder eines Entbindungspflegers ergibt. Entbindet eine Frau nicht am voraussichtlichen Tag, verkürzt oder verlängert sich die Schutzfrist vor der Entbindung entsprechend.</P>
```

## Inputs

| Input | Statutory anchor | Lean field | Unit |
|---|---|---|---|
| Scope | schwangere Frau, vom Arbeitgeber beschäftigt (Satz 1) | `pregnantEmployee` | Bool |
| Days until expected birth | letzte sechs Wochen (= 42 Kalendertage) vor der Entbindung; voraussichtlicher Tag der Entbindung nach ärztlichem Zeugnis oder Hebammenzeugnis (Satz 1 und 3) | `daysUntilExpectedBirth` | Int (calendar days; 0 = expected day, positive = days before it, negative = days after it) |
| Consent to work | ausdrücklich erklärte Bereitschaft zur Arbeitsleistung (Satz 1) | `consentToWork` | Bool |

The slice says the period is shortened or lengthened if the actual birth differs from the expected day (Satz 4). The kernel does not model that adjustment. It takes the current count of calendar days as its input. The count is taken as given; how the days are counted from the certificate is not modelled.

## Three-Valued Verdict

- **`Holds`:** the employee is a pregnant woman in scope, `0 ≤ daysUntilExpectedBirth ≤ 42` (the expected day itself counts as 0, and 42 days is six weeks), and she has not expressly declared willingness to work. The prohibition of Satz 1 applies.
- **`Negated`:** in scope, but the prohibition does not apply. Either she is outside the six-week period (`daysUntilExpectedBirth ≥ 43`, or negative after the birth) or she has expressly declared willingness to work.
- **`Silent`:** not a pregnant employee in scope. § 3 Abs. 1 is not engaged.

Satz 2 (revocation of the declaration with effect for the future) is not modelled as a state change. The kernel takes the current declaration as its input.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 42 calendar days before the expected birth without consent (Holds) versus 43 days (Negated), with the count rising by exactly one.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`, plus `export_boundary_holds` (42 days, Holds) and `export_boundary_negated` (43 days, Negated).

## Not Modelled

The sinneinheit description mentions 6-week pre-birth and 8-week post-birth protection periods. Only the 6-week pre-birth period appears in the quoted slice. The 8-week post-birth period is not in the slice, so it is not encoded here.

## Contested Doctrine (*Streitstand*)

The slice does not define how the expected day of birth is established beyond naming the certificate, nor how the adjustment in Satz 4 is computed for a late or early birth. This cluster takes the day count as an input and does not decide those questions. Recording any recognized doctrinal split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
