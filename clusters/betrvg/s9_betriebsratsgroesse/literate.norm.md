# BetrVG § 9 — Größe des Betriebsrats (Formal Specification)

Formal specification of `BetrVG § 9` (seat-count steps) in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel takes the number of wahlberechtigte Arbeitnehmer, the total number of Arbeitnehmer and the number of council members. It maps the counts into the step table printed in the pinned slice and compares. The slice uses two bases: the eligible count selects the step up to 50, and the total count selects the step from 51 on. `core.lean` proves non-empty Silent, Negated and Holds witnesses, a boundary transition at 20 versus 21 employees, and a boundary at 100 versus 101 total employees.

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
| wahlberechtigte Arbeitnehmer (in der Regel) | count of eligible employees; selects the step for 5 to 50 | `eligibleEmployees` (Int) |
| Arbeitnehmer (total) | count of all employees; selects the step from 51 on | `totalEmployees` (Int) |
| Mitglieder des Betriebsrats | council members as stated | `councilMembers` (Int) |

Step table as printed in the slice. The first two rows test the eligible count. From the third row on (`51 wahlberechtigten Arbeitnehmern bis 100 Arbeitnehmern`), the upper bounds count all employees:

| Count tested | Range | Members |
|---|---|---|
| eligible | 5 to 20 | 1 |
| eligible | 21 to 50 | 3 |
| total | 51 (eligible) to 100 | 5 |
| total | 101 to 200 | 7 |
| total | 201 to 400 | 9 |
| total | 401 to 700 | 11 |
| total | 701 to 1.000 | 13 |
| total | 1.001 to 1.500 | 15 |
| total | 1.501 to 2.000 | 17 |
| total | 2.001 to 2.500 | 19 |
| total | 2.501 to 3.000 | 21 |
| total | 3.001 to 3.500 | 23 |

## Three-Valued Verdict

The step value is computed first. The verdict then compares it with the stated council size:

1. If the eligible count is below 5, no row applies: `Silent`.
2. If the eligible count is 5 to 20, the step value is 1. If it is 21 to 50, the step value is 3.
3. If the eligible count is 51 or more, the step value is taken from the total count: 5 for up to 100, 7 for up to 200, and so on up to 23 for up to 3.500.
4. If the total count is above 3.500, no row applies: `Silent`.
5. `Holds` if the stated council size equals the step value; otherwise `Negated`.

- **`Holds`:** the step value is found and the stated council size equals it. Examples: 21 eligible and 3 members; 100 eligible, 101 total and 7 members (the total of 101 selects 7).
- **`Negated`:** the step value is found and the stated council size differs from it. Examples: 21 eligible and 1 member (the step value is 3); 100 eligible, 101 total and 5 members (the step value is 7).
- **`Silent`:** no row of the printed table applies. That is the case below 5 eligible employees and above 3.500 total employees. The slice does not print the steps above 3.500, so this cluster makes no determination there. `Silent` here means this slice is silent. It does not state that § 9 is not engaged for those counts.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness` (4 eligible employees) and `silent_above_range_witness` (3.000 eligible, 3.501 total), `negated_witness` and `holds_witness` (21 eligible and total employees with 1 and 3 members), non-empty and decided by kernel evaluation.
- `boundary_witness`: 20 employees with 1 member (`Holds`) versus 21 employees with 1 member (`Negated`), with total equal to eligible in both. The step from 20 to 21 employees moves the required count from 1 to 3.
- `total_boundary_witness`: 100 eligible and 101 total employees with 7 members (`Holds`) versus 5 members (`Negated`). The total of 101 moves the step from 5 to 7, so a council of 5 is `Negated` even though 100 employees alone would give 5.
- `export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`, `export_total_boundary_holds_witness` and `export_total_boundary_negated_witness`.

## Scope of the Slice

- The step table covers 5 to 3.500 employees only. The sinneinheit label of this bounty mentions a range up to 9.000 and above. That figure is not in the pinned slice and is not used here.
- The kernel takes the eligible count and the total count as given. It does not check that eligible ≤ total. For inputs with eligible above total, the step is still computed from the two counts as stated.
- The slice carries the phrase *in der Regel* (as a rule). The kernel takes both counts as inputs and does not model the rule-of-thumb reading.
- The slice does not define *wahlberechtigt*. The kernel takes the count as given.

## Contested Doctrine (*Streitstand*)

The slice does not say how the count is determined for a given date, or how the rule applies to split or joint operations. This cluster takes the count as an input and does not decide those questions. Recording any recognized doctrinal split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
