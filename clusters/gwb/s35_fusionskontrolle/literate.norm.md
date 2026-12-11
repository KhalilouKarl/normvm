# GWB § 35 — Zusammenschlusskontrolle, Umsatzschwellen (Formal Specification)

Formal specification of `GWB § 35 Abs. 1` (merger-control scope, turnover thresholds) in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides the turnover conditions of Nr. 1 and Nr. 2 in integer EUR cents. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at exactly 500 million euros versus one cent above it.

**Scope of the pinned slice.** The pinned slice is Abs. 1 in full (535 bytes). It contains the global threshold of more than 500 million euros, the domestic threshold of more than 50 million euros for one participating undertaking, and more than 17.5 million euros for another. All numbers used here appear in the slice. The slice reads the turnover figures for the last business year before the Zusammenschluss. Abs. 2 and later paragraphs are not in the slice and are not modelled.

## Official Statutory Text (`§ 5 UrhG`)

### § 35 GWB — Zusammenschlusskontrolle, Anwendungsbereich (Abs. 1)
<!-- @ref(gwb, § 35 Abs. 1, 168184, 168719, c197e700268b91dbe191816de80c48f706e419856015be92454aeae6f29fa4cb) -->
```xml-slice
<P>(1) Die Vorschriften über die Zusammenschlusskontrolle finden Anwendung, wenn im letzten Geschäftsjahr vor dem Zusammenschluss <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>die beteiligten Unternehmen insgesamt weltweit Umsatzerlöse von mehr als 500 Millionen Euro und</LA></DD><DT>2.</DT><DD Font="normal"><LA>im Inland mindestens ein beteiligtes Unternehmen Umsatzerlöse von mehr als 50 Millionen Euro und ein anderes beteiligtes Unternehmen Umsatzerlöse von mehr als 17,5 Millionen Euro</LA></DD></DL>erzielt haben.</P>
```

## Inputs and Thresholds

All amounts are integers in EUR cents (`Int`). Each is compared with the statutory threshold, which is strictly greater than the stated amount ("mehr als").

| Input | Statutory anchor | Threshold (EUR cents) | Lean field |
|---|---|---|---|
| Gate | Vorschriften über die Zusammenschlusskontrolle, vor dem Zusammenschluss (Abs. 1) | none | `zusammenschlussPresent` |
| T1 | beteiligte Unternehmen insgesamt weltweit Umsatzerlöse von mehr als 500 Millionen Euro (Nr. 1) | 50000000000 | `worldwideTurnoverCents` |
| T2a | im Inland ein beteiligtes Unternehmen Umsatzerlöse von mehr als 50 Millionen Euro (Nr. 2) | 5000000000 | `domesticTurnoverACents` |
| T2b | ein anderes beteiligtes Unternehmen Umsatzerlöse von mehr als 17,5 Millionen Euro (Nr. 2) | 1750000000 | `domesticTurnoverBCents` |

The domestic condition in Nr. 2 needs two distinct participating undertakings. The model accepts the pair in either order: field A above 50 million with field B above 17.5 million, or field B above 50 million with field A above 17.5 million.

## Three-Valued Verdict

- **`Holds`:** the gate holds, the worldwide turnover exceeds 500 million euros (T1), and the domestic pair condition holds (one undertaking above 50 million and another above 17.5 million).
- **`Negated`:** the gate holds, but T1 or the domestic pair condition fails. Example: worldwide turnover of 600 million euros, one domestic undertaking at 60 million, and the other at 10 million euros (below 17.5 million).
- **`Silent`:** the gate fails. No Zusammenschluss is present, so Abs. 1 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: worldwide turnover of exactly 500 million euros (`Negated`, since the statute requires more than) versus one cent more (`Holds`), with all other inputs fixed and the value rising by exactly one cent.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Contested Doctrine (*Streitstand*)

No doctrinal split is recorded for this unit. The model takes the turnover figures as inputs and does not decide how they are attributed to undertakings, which is outside the slice. `registers/forks.json` is outside this cluster's target directory and is not edited.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
