# SGB 5 § 5 — Versicherungspflicht (Formal Specification)

Formal specification of `SGB 5 § 5 Abs. 1` (Satz 1, Nr. 1 und Nr. 2) in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides the four visible elements of the pinned slice (E1 to E4). `core.lean` proves non-empty Silent, Negated and Holds witnesses, a Holds witness for the suspension alternative in Nr. 2, and two boundary transitions: 1 versus 2 satisfied elements (Negated to Holds) and 0 versus 1 satisfied elements (Silent to Holds).

**Scope of the pinned slice.** The pinned slice ends mid-element at byte 750, inside Nr. 2a. Items Nr. 2a onward are not in the slice and are not modelled. The annual salary threshold (Jahresarbeitsentgeltgrenze) named in the sinneinheit title does not appear in the slice, so no threshold figure is used here.

## Official Statutory Text (`§ 5 UrhG`)

### § 5 SGB 5 — Versicherungspflicht (Abs. 1, Nr. 1 und Nr. 2)
<!-- @ref(sgb_5, § 5 Abs. 1 Nr. 1 und 2, 38567, 39317, 2da7d2cf13a87b0b904e857002087c033df39b41fa0d02a3a8cbbc727ab3256f) -->
```xml-slice
<P>(1) Versicherungspflichtig sind <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Arbeiter, Angestellte und zu ihrer Berufsausbildung Beschäftigte, die gegen Arbeitsentgelt beschäftigt sind,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Personen in der Zeit, für die sie Arbeitslosengeld nach dem Dritten Buch beziehen oder nur deshalb nicht beziehen, weil der Anspruch wegen einer Sperrzeit (§ 159 des Dritten Buches) oder wegen einer Urlaubsabgeltung (§ 157 Absatz 2 des Dritten Buches) ruht; dies gilt auch, wenn die Entscheidung, die zum Bezug der Leistung geführt hat, rückwirkend aufgehoben oder die Leistung zurückgefordert oder zurückgezahlt worden ist,</LA></DD><DT>2a.</DT><DD Font="normal
```

## Elements of the Visible Categories

| Element | Statutory anchor | Lean field |
|---|---|---|
| E1 | Arbeiter, Angestellte und zu ihrer Berufsausbildung Beschäftigte (Abs. 1 Nr. 1) | `employedWorker` |
| E2 | die gegen Arbeitsentgelt beschäftigt sind (Abs. 1 Nr. 1) | `paidForRemuneration` |
| E3 | Personen in der Zeit, für die sie Arbeitslosengeld nach dem Dritten Buch beziehen (Abs. 1 Nr. 2) | `unemploymentBenefitReceipt` |
| E4 | Personen, die nur deshalb nicht beziehen, weil der Anspruch wegen einer Sperrzeit (§ 159 des Dritten Buches) oder wegen einer Urlaubsabgeltung (§ 157 Absatz 2 des Dritten Buches) ruht (Abs. 1 Nr. 2) | `benefitSuspendedOnlyBySperrzeitOrUrlaubsabgeltung` |

E3 and E4 are the two alternatives of Nr. 2. E4 is the case in which the person would receive Arbeitslosengeld but for the suspension, and it is modelled as a separate Boolean input so that it can be set without E3.

## Three-Valued Verdict

- **`Holds`:** E3 holds, or E4 holds (either alternative of Nr. 2), or E1 and E2 both hold (employed worker against Arbeitsentgelt within Nr. 1).
- **`Negated`:** E1 holds, E2 fails, and neither E3 nor E4 holds. Example: an employed worker whose employment is not against Arbeitsentgelt, with no Arbeitslosengeld receipt and no suspension.
- **`Silent`:** E1, E3 and E4 all fail. No visible category of the pinned slice is engaged, so the list does not place the person in scope.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `suspension_holds_witness`: E4 alone (suspension by Sperrzeit or Urlaubsabgeltung, no employment element, no receipt), `Holds`.
- `boundary_witness`: 1 of 4 elements (employed worker, `Negated`) versus 2 of 4 elements (employed worker against Arbeitsentgelt, `Holds`), with the count rising by exactly one.
- `suspension_boundary_witness`: 0 of 4 elements (`Silent`) versus 1 of 4 elements (suspension alone, `Holds`), with the count rising by exactly one.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness`, `export_silent_witness` and `export_suspension_holds_witness`.

## Contested Doctrine (*Streitstand*)

No doctrinal split is recorded for this unit. The model takes the visible Nr. 1 and Nr. 2 terms (E1 to E4) as Boolean inputs. `registers/forks.json` is outside this cluster's target directory and is not edited.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
