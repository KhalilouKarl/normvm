# BetrVG § 9 — Größe des Betriebsrats (Formal Specification)

Formal specification of `BetrVG § 9` (seat-count steps) in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel takes the number of wahlberechtigte Arbeitnehmer and the number of council members, maps the first into the step table printed in the pinned slice, and compares. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at 20 versus 21 employees.

## Official Statutory Text (`§ 5 UrhG`)

### § 9 BetrVG — Betriebsratsgröße (Stufen)
<!-- @ref(betrvg, § 9, 23181, 23931, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<P>Der Betriebsrat besteht in Betrieben mit in der Regel <BR/>5 bis 20 wahlberechtigten Arbeitnehmern aus einer Person, <BR/>21 bis 50 wahlberechtigten Arbeitnehmern aus 3 Mitgliedern, <BR/>51 wahlberechtigten Arbeitnehmern <BR/>bis 100 Arbeitnehmern aus 5 Mitgliedern, <BR/>101 bis 200 Arbeitnehmern aus 7 Mitgliedern, <BR/>201 bis 400 Arbeitnehmern aus 9 Mitgliedern, <BR/>401 bis 700 Arbeitnehmern aus 11 Mitgliedern, <BR/>701 bis 1.000 Arbeitnehmern aus 13 Mitgliedern, <BR/>1.001 bis 1.500 Arbeitnehmern aus 15 Mitgliedern, <BR/>1.501 bis 2.000 Arbeitnehmern aus 17 Mitgliedern, <BR/>2.001 bis 2.500 Arbeitnehmern aus 19 Mitgliedern, <BR/>2.501 bis 3.000 Arbeitnehmern aus 21 Mitgliedern, <BR/>3.001 bis 3.500 Arbeitnehmern aus 23 Mitgliedern, <
```

The pinned slice ends inside the last table row (`3.001 bis 3.500 Arbeitnehmern aus 23 Mitgliedern`) and in the middle of a tag. The slice was quoted byte-exactly as the pack supplies it. It does not print the steps above 3.500 employees.

## Inputs and Step Table

| Input | Meaning | Lean field |
|---|---|---|
| wahlberechtigte Arbeitnehmer (in der Regel) | count of eligible employees | `eligibleEmployees` (Int) |
| Mitglieder des Betriebsrats | council members as stated | `councilMembers` (Int) |

Step table as printed in the slice (eligible employees → members):

| Eligible employees | Members |
|---|---|
| 5 to 20 | 1 |
| 21 to 50 | 3 |
| 51 to 100 | 5 |
| 101 to 200 | 7 |
| 201 to 400 | 9 |
| 401 to 700 | 11 |
| 701 to 1.000 | 13 |
| 1.001 to 1.500 | 15 |
| 1.501 to 2.000 | 17 |
| 2.001 to 2.500 | 19 |
| 2.501 to 3.000 | 21 |
| 3.001 to 3.500 | 23 |

## Three-Valued Verdict

- **`Holds`:** the eligible count lies in 5 to 3.500 and the stated council size equals the step value for that count. Example: 21 employees and 3 members.
- **`Negated`:** the eligible count lies in 5 to 3.500 and the stated council size differs from the step value. Example: 21 employees and 1 member (the step value is 3).
- **`Silent`:** the eligible count lies outside 5 to 3.500. Below 5 the slice's table does not start. Above 3.500 the slice prints no steps, so this cluster makes no determination. `Silent` here means this slice is silent. It does not state that § 9 is not engaged for those counts.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness` (4 employees), `negated_witness` and `holds_witness` (21 employees with 1 and 3 members), non-empty and decided by kernel evaluation.
- `boundary_witness`: 20 employees with 1 member (`Holds`) versus 21 employees with 1 member (`Negated`). The step from 20 to 21 employees moves the required count from 1 to 3.
- `export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope of the Slice

- The step table covers 5 to 3.500 eligible employees only. The sinneinheit label of this bounty mentions a range up to 9.000 and above. That figure is not in the pinned slice and is not used here.
- The slice carries the phrase *in der Regel* (as a rule). The kernel takes the eligible count as a single input and does not model the rule-of-thumb reading.
- The slice does not define *wahlberechtigt*. The kernel takes the count as given.

## Contested Doctrine (*Streitstand*)

The slice does not say how the count is determined for a given date, or how the rule applies to split or joint operations. This cluster takes the count as an input and does not decide those questions. Recording any recognized doctrinal split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
