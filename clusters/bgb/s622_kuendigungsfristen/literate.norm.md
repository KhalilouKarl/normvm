# BGB § 622 Abs. 1 — Kündigungsfrist von vier Wochen (Formal Specification)

Formal specification of `BGB § 622 Abs. 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides one scope gate and two operative conditions for a termination notice under the four-week rule. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at 27 versus 28 days.

## Official Statutory Text (`§ 5 UrhG`)

### § 622 BGB — Kündigungsfristen bei Arbeitsverhältnissen (Abs. 1)
<!-- @ref(bgb, § 622 Abs. 1, 940781, 940978, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<P>(1) Das Arbeitsverhältnis eines Arbeiters oder eines Angestellten (Arbeitnehmers) kann mit einer Frist von vier Wochen zum Fünfzehnten oder zum Ende eines Kalendermonats gekündigt werden.</P>
```

## Inputs

| Input | Statutory anchor | Lean field |
|---|---|---|
| Scope gate: Arbeitsverhältnis eines Arbeiters oder Angestellten (Arbeitnehmers) | § 622 Abs. 1 | `employmentRelationship` |
| Kündigungsfrist in Kalendertagen; "vier Wochen" is taken as 28 days (4 × 7) | § 622 Abs. 1 ("Frist von vier Wochen") | `noticeDays` (Int) |
| Kündigung zum Fünfzehnten oder zum Ende eines Kalendermonats | § 622 Abs. 1 | `endsOn15thOrMonthEnd` |

## Three-Valued Verdict

- **`Holds`:** the scope gate holds, the notice period is at least 28 days (four weeks), and the termination date is the 15th or the end of a calendar month.
- **`Negated`:** the scope gate holds, but the notice period is shorter than 28 days or the termination date is neither the 15th nor a month end. Example: a 14-day notice to the 15th (`factsTwoWeeks`).
- **`Silent`:** the scope gate fails (no Arbeitsverhältnis of an Arbeiter or Angestellten). § 622 Abs. 1 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 27 days (`Negated`) versus 28 days (`Holds`) with the other inputs fixed, the count rising by exactly one day.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness`, `export_silent_witness` and `export_longer_notice_holds`.

## Scope Limits of This Slice

- The slice states a four-week period only. It does not state whether that period is a fixed value or a minimum. This draft reads the four weeks as a lower bound: a period of at least 28 days meets the rule, and a shorter one returns `Negated` for this subsection. A longer period that the contract or a later subsection sets is not treated as a breach of Abs. 1. That output only means the § 622 Abs. 1 rule is not met. It does not say that a notice is invalid.
- The tenure-tiered periods in § 622 Abs. 2 and the other subsections are not part of this slice. They are not modelled here, and no figures from them are used.

## Contested Doctrine (*Streitstand*)

How the four-week period in § 622 Abs. 1 relates to the longer periods in later subsections, and whether it works as a fixed period or as a minimum, is an area of doctrinal discussion. This cluster does not stay neutral on that question: `kuendigungsfristVerdict` and `evalVerdict` both apply the minimum-period reading (`28 ≤ noticeDays`), so a 35-day notice returns `Holds` (`longer_notice_holds`, `export_longer_notice_holds`). That choice is stated here so it is not hidden in the code. It is not yet registered in `registers/forks.json`, which is outside this cluster's target directory and needs verified authorities for both readings. The maintainer can add that entry when merging.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
