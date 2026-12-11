# PartG § 18 — Maßstäbe der staatlichen Parteienfinanzierung (Formal Specification)

Formal specification of `§ 18 Abs. 1 PartG` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel takes a scope flag and three Maßstäbe flags as inputs. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at two versus three satisfied Maßstäbe, because the slice contains no numeric threshold.

## Official Statutory Text (`§ 5 UrhG`)

### § 18 Abs. 1 PartG — Teilfinanzierung und Maßstäbe (Satz 1 und Satz 2)
<!-- @ref(partg, § 18 Abs. 1 PartG, 28748, 29139, 0edcb7901b0d8d389193f4739465a9b1f605efe5d6f6f93026fb1fcb1e18d326) -->
```xml-slice
<P>(1) Die Parteien erhalten Mittel als Teilfinanzierung der allgemein ihnen nach dem Grundgesetz obliegenden Tätigkeit. Maßstäbe für die Verteilung der staatlichen Mittel bilden der Erfolg, den eine Partei bei den Wählern bei Europa-, Bundestags- und Landtagswahlen erzielt, die Summe ihrer Mitglieds- und Mandatsträgerbeiträge sowie der Umfang der von ihr eingeworbenen Spenden.</P>
```

## Inputs

| Input | Statutory anchor | Lean field | Unit |
|---|---|---|---|
| Distribution in scope | Verteilung der staatlichen Mittel (Satz 2) | `distributesStateFunds` | Bool |
| Electoral success | Erfolg bei Europa-, Bundestags- und Landtagswahlen (Satz 2) | `electoralSuccess` | Bool |
| Member and mandate-holder contributions | Summe der Mitglieds- und Mandatsträgerbeiträge (Satz 2) | `memberAndMandateContributions` | Bool |
| Donations | Umfang der von ihr eingeworbenen Spenden (Satz 2) | `donationsCollected` | Bool |

The slice contains no amounts, percentages or ceilings. No Int field is used.

## Three-Valued Verdict

- **`Holds`:** state funds are distributed and the distribution uses all three Maßstäbe listed in Satz 2.
- **`Negated`:** state funds are distributed but the distribution does not use all three listed Maßstäbe.
- **`Silent`:** no distribution of state funds is in scope. § 18 is not engaged.

The slice joins the three Maßstäbe with "sowie". The kernel reads them as cumulative. This is a modelling choice made for the witnesses, and the slice itself does not state it. See Contested Doctrine below.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: two of three Maßstäbe (Negated) versus three of three (Holds), with the count rising by exactly one.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Not Modelled

The sinneinheit description mentions an absolute ceiling and a matching-funds formula. Neither appears in the quoted slice, so neither is encoded here. They would need their own slice before they can be modelled.

## Contested Doctrine (*Streitstand*)

The slice does not say whether the three Maßstäbe are cumulative ("sowie") or alternative, nor how they are weighted against each other. This cluster takes them as cumulative and does not decide the question. Recording any recognized doctrinal split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
