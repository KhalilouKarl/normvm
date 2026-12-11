# BBauG § 34 — Zulässigkeit im Innenbereich (Formal Specification)

Formal specification of `BBauG § 34 Abs. 1` (unplanned inner-zone compatibility, the `Innenbereich` criterion) in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides a scope gate and five cumulative elements named in the pinned slice. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at 4 versus 5 satisfied elements.

**Scope of the pinned slice.** The pinned slice is the single paragraph Abs. 1, 427 bytes long and complete. It contains no numeric threshold, so the boundary uses a count of satisfied elements, as the brief allows. Abs. 2 and the planning-law rules outside the slice are not modelled. The sinneinheit title refers to a court-derived bridge; no such ruling is quoted or used here.

## Official Statutory Text (`§ 5 UrhG`)

### § 34 BBauG — Innenbereich (Abs. 1)
<!-- @ref(bbaug, § 34 Abs. 1, 183025, 183452, 46605c1a6de6c682dd57215826c421187b177b1eb63fd4be48f5cf5b2904da03) -->
```xml-slice
<P>(1) Innerhalb der im Zusammenhang bebauten Ortsteile ist ein Vorhaben zulässig, wenn es sich nach Art und Maß der baulichen Nutzung, der Bauweise und der Grundstücksfläche, die überbaut werden soll, in die Eigenart der näheren Umgebung einfügt und die Erschließung gesichert ist. Die Anforderungen an gesunde Wohn- und Arbeitsverhältnisse müssen gewahrt bleiben; das Ortsbild darf nicht beeinträchtigt werden.</P>
```

## Scope Gate and Five Cumulative Elements

| Element | Statutory anchor | Lean field |
|---|---|---|
| G | Innerhalb der im Zusammenhang bebauten Ortsteile (Abs. 1, Satz 1) | `inBuiltUpLocalityArea` |
| E1 | nach Art der baulichen Nutzung in die Eigenart der näheren Umgebung einfügt (Satz 1) | `fitsNatureOfUse` |
| E2 | nach Maß der baulichen Nutzung, der Bauweise und der überbauten Grundstücksfläche einfügt (Satz 1) | `fitsMeasureAndLayout` |
| E3 | die Erschließung gesichert ist (Satz 1) | `developmentSecured` |
| E4 | die Anforderungen an gesunde Wohn- und Arbeitsverhältnisse gewahrt bleiben (Satz 2) | `healthyLivingConditionsKept` |
| E5 | das Ortsbild nicht beeinträchtigt wird (Satz 2) | `townscapeKept` |

The gate `G` is the scope test. Without it the paragraph is not engaged. The count of satisfied elements is the number of E1 to E5 that hold (0 to 5).

## Three-Valued Verdict

- **`Holds`:** G holds, and E1 to E5 all hold. The Vorhaben is zulässig under Abs. 1.
- **`Negated`:** G holds, but at least one of E1 to E5 fails. Example: all elements except the townscape requirement (E5 fails, 4 of 5 elements).
- **`Silent`:** G fails. The Vorhaben is not in the built-up locality, so Abs. 1 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 4 of 5 elements (townscape requirement fails, `Negated`) versus 5 of 5 elements (`Holds`), with the count rising by exactly one.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Contested Doctrine (*Streitstand*)

The reading of *Eigenart der näheren Umgebung* (E1 and E2) and of *Ortsbild* (E5) is an area of doctrinal discussion. This cluster takes each element as a Boolean input and does not decide it. No split is recorded here. `registers/forks.json` is outside this cluster's target directory and is not edited.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
