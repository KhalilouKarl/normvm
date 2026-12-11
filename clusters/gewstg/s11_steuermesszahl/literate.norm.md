# GewStG § 11 — Steuermessbetrag, Abrundung und Freibetrag (Formal Specification)

Formal specification of `§ 11 Abs. 1 GewStG` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel rounds the Gewerbeertrag down to full 100 euro, applies the Freibetrag of the statutory group, and caps the deduction at the rounded Gewerbeertrag. It decides whether a claimed deduction matches that result. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition one cent below the Freibetrag of EUR 24 500.

## Official Statutory Text (`§ 5 UrhG`)

### § 11 Abs. 1 GewStG — Steuermessbetrag und Kürzung (Satz 1 bis 3)
<!-- @ref(gewstg, § 11 Abs. 1 GewStG, 81689, 82564, 1f4e7ee6607f51658062302ae3837bb486f144b7b148df540529427ce2b1f2a9) -->
```xml-slice
<P>(1) <SUP class="Rec">1</SUP>Bei der Berechnung der Gewerbesteuer ist von einem Steuermessbetrag auszugehen. <SUP class="Rec">2</SUP>Dieser ist durch Anwendung eines Prozentsatzes (Steuermesszahl) auf den Gewerbeertrag zu ermitteln. <SUP class="Rec">3</SUP>Der Gewerbeertrag ist auf volle 100 Euro nach unten abzurunden und <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei natürlichen Personen sowie bei Personengesellschaften um einen Freibetrag in Höhe von 24 500 Euro,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">bei Unternehmen im Sinne des § 2 Abs. 3 und des § 3 Nr. 5, 6, 8, 9, 15, 17, 21, 26, 27, 28 und 29 sowie bei Unternehmen von juristischen Personen des öffentlichen Rechts um einen Freibetrag in Höhe von 5 000 Euro,</LA></DD></DL>höchstens jedoch in Höhe des abgerundeten Gewerbeertrags, zu kürzen.</P>
```

## Inputs

| Input | Statutory anchor | Lean field | Unit |
|---|---|---|---|
| Scope | Berechnung der Gewerbesteuer (Satz 1; outside the slice's detail, taken as input) | `tradeTaxEngaged` | Bool |
| Group 1 | natürliche Personen sowie Personengesellschaften (Satz 3 Nr. 1) | `naturalPersonOrPartnership` | Bool |
| Group 2 | Unternehmen im Sinne der Liste in Satz 3 Nr. 2 sowie juristische Personen des öffentlichen Rechts | `nr2Undertaking` | Bool |
| Gewerbeertrag | Gewerbeertrag vor Abrundung | `gewerbeertragCents` | Int (EUR cents) |
| Claimed deduction | vom Rechtsanwender angesetzte Kürzung | `claimedDeductionCents` | Int (EUR cents) |

The slice does not define the Gewerbeertrag itself (§ 7 GewStG, outside this slice). The kernel takes it as an input.

## Amounts (from the slice)

- Rounding: Gewerbeertrag "auf volle 100 Euro nach unten abzurunden" = floor to a multiple of 10000 cents.
- Group 1 Freibetrag: "24 500 Euro" = 2450000 cents.
- Group 2 Freibetrag: "5 000 Euro" = 500000 cents.
- Cap: "höchstens jedoch in Höhe des abgerundeten Gewerbeertrags" = the deduction is the smaller of the Freibetrag and the rounded Gewerbeertrag.

The slice does not contain the Steuermesszahl percentage. The sinneinheit description mentions a 3.5 percent basic federal multiplier. That number is not in the quoted slice, so it is not used and the Steuermessbetrag is not computed here.

## Three-Valued Verdict

- **`Holds`:** trade tax is engaged, exactly one Freibetrag group applies, and the claimed deduction equals the statutory deduction.
- **`Negated`:** trade tax is engaged, exactly one group applies, and the claimed deduction differs from the statutory deduction.
- **`Silent`:** no trade tax is engaged, or neither or both groups apply. § 11 Satz 3 is not engaged for the input.

The slice assigns the Freibetrag to two groups and does not say what happens when an entity falls into neither or both. The kernel reads that case as outside scope. This is a modelling choice and is listed under Contested Doctrine.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: Gewerbeertrag of 2449999 cents rounds down to 2440000 and is capped there, so the claim of 2450000 is Negated; Gewerbeertrag of 2450000 cents gives the Freibetrag and the same claim is Holds.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Contested Doctrine (*Streitstand*)

Two points are not decided by the slice:
- how a case in which neither or both Freibetrag groups seem to apply should be classified;
- how the Gewerbeertrag is determined before rounding (§ 7 GewStG and the Hinzurechnungen and Kürzungen of the GewStG, outside this slice).

This cluster takes the group membership and the Gewerbeertrag as inputs and does not decide those questions. Recording any recognized doctrinal split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
