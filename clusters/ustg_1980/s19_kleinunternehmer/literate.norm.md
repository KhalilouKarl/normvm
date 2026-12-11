# UStG § 19 — Kleinunternehmerregelung (Formal Specification)

Formal specification of `§ 19 Abs. 1 Satz 1 UStG` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel takes an in-scope flag and two Gesamtumsatz values (EUR cents) as inputs and decides the small-business exemption threshold test. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition one cent above the current-year limit of EUR 100 000.

## Official Statutory Text (`§ 5 UrhG`)

### § 19 Abs. 1 UStG — Kleinunternehmer (Satz 1 und Satz 2)
<!-- @ref(ustg_1980, § 19 Abs. 1 UStG, 343527, 344390, e22524d9026a5b284b214a524b4b7604ce482a631682e207db0826c0f99f46d0) -->
```xml-slice
<P>(1) Ein von einem im Inland oder in den in § 1 Absatz 3 bezeichneten Gebieten ansässigen Unternehmer bewirkter Umsatz im Sinne des § 1 Absatz 1 Nummer 1 ist steuerfrei, wenn der Gesamtumsatz nach Absatz 2 im vorangegangenen Kalenderjahr 25 000 Euro nicht überschritten hat und im laufenden Kalenderjahr 100 000 Euro nicht überschreitet. In den Fällen des Satzes 1 finden die Vorschriften über die Steuerbefreiung innergemeinschaftlicher Lieferungen (§ 4 Nummer 1 Buchstabe b, § 6a), über den Verzicht auf Steuerbefreiungen (§ 9), über die Angabe der Umsatzsteuer-Identifikationsnummern in einer Rechnung (§ 14a Absatz 1 Satz 3, Absatz 3 Satz 2 und Absatz 7 Satz 2) und über die Erklärungspflichten (§ 18 Absatz 1 bis 4) keine Anwendung; § 149 Absatz 1 Satz 2 der Abgabenordnung und § 18 Absatz 4a dieses Gesetzes bleiben unberührt.</P>
```

## Inputs

| Input | Statutory anchor | Lean field | Unit |
|---|---|---|---|
| Domestic turnover scope | Umsatz nach § 1 Abs. 1 Nr. 1 durch einen im Inland oder in den § 1 Abs. 3 Gebieten ansässigen Unternehmer (Satz 1) | `domesticTurnover` | Bool |
| Prior-year Gesamtumsatz | Gesamtumsatz nach Absatz 2 im vorangegangenen Kalenderjahr (Satz 1) | `prevYearGesamtumsatzCents` | EUR cents |
| Current-year Gesamtumsatz | Gesamtumsatz nach Absatz 2 im laufenden Kalenderjahr (Satz 1) | `currentYearGesamtumsatzCents` | EUR cents |

The computation of Gesamtumsatz under Absatz 2 is not part of this slice. The kernel takes its result as an input.

## Thresholds

- Previous calendar year: "nicht überschritten hat" 25 000 Euro = 2500000 cents.
- Current calendar year: "nicht überschreitet" 100 000 Euro = 10000000 cents.

Both amounts are quoted from the slice words "25 000 Euro" and "100 000 Euro".

## Three-Valued Verdict

- **`Holds`:** in-scope domestic turnover, previous-year Gesamtumsatz at most EUR 25 000 and current-year Gesamtumsatz at most EUR 100 000. The exemption of Satz 1 applies.
- **`Negated`:** in-scope turnover, but at least one of the two limits is exceeded. The exemption does not apply.
- **`Silent`:** no in-scope turnover under § 1 Abs. 1 Nr. 1 by a domestic entrepreneur. § 19 is not engaged.

Satz 2 lists consequences of the exemption (exclusion of § 4 Nr. 1 Buchst. b, § 6a, § 9, the § 14a identification rules and the § 18 declaration duties). The kernel decides only the Satz 1 condition and does not model these consequences.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: current-year Gesamtumsatz at 10 000 000 cents (Holds) versus 10 000 001 cents (Negated), one cent apart.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Contested Doctrine (*Streitstand*)

The slice does not define how Gesamtumsatz is computed (Absatz 2). This cluster takes both Gesamtumsatz values as inputs and does not decide that computation. Recording any recognized doctrinal split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
