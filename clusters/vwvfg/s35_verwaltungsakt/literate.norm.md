# VwVfG § 35 — Verwaltungsakt & Außenwirkungstest (Formal Specification)

Formal specification of `VwVfG § 35 Satz 1 und 2` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides five cumulative elements of the Verwaltungsakt definition. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at 4 versus 5 satisfied elements.

## Official Statutory Text (`§ 5 UrhG`)

### § 35 VwVfG — Verwaltungsakt (Satz 1 und Satz 2)
<!-- @ref(vwvfg, § 35, 105530, 106032, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<P>Verwaltungsakt ist jede Verfügung, Entscheidung oder andere hoheitliche Maßnahme, die eine Behörde zur Regelung eines Einzelfalls auf dem Gebiet des öffentlichen Rechts trifft und die auf unmittelbare Rechtswirkung nach außen gerichtet ist. Allgemeinverfügung ist ein Verwaltungsakt, der sich an einen nach allgemeinen Merkmalen bestimmten oder bestimmbaren Personenkreis richtet oder die öffentlich-rechtliche Eigenschaft einer Sache oder ihre Benutzung durch die Allgemeinheit betrifft.</P>
```

## Five Cumulative Elements

| Element | Statutory anchor | Lean field |
|---|---|---|
| E1 | Verfügung, Entscheidung oder andere hoheitliche Maßnahme (§ 35 Satz 1) | `sovereignMeasure` |
| E2 | eine Behörde trifft die Maßnahme (§ 35 Satz 1) | `byAuthority` |
| E3 | Regelung eines Einzelfalls (Satz 1) oder Allgemeinverfügung (Satz 2) | `individualOrGeneral` |
| E4 | auf dem Gebiet des öffentlichen Rechts (§ 35 Satz 1) | `publicLaw` |
| E5 | auf unmittelbare Rechtswirkung nach außen gerichtet (§ 35 Satz 1) | `directExternal` |

## Three-Valued Verdict

- **`Holds`:** E1 to E5 all hold. The measure is a Verwaltungsakt under § 35.
- **`Negated`:** E1 holds but at least one of E2 to E5 fails. Example: an internal instruction with no external legal effect (E5 fails, 4 of 5 elements).
- **`Silent`:** E1 fails. No sovereign measure is present, so § 35 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 4 of 5 elements (internal instruction, `Negated`) versus 5 of 5 elements (external act, `Holds`), with the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_measure` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing Seats and Mirror Invariance

Two seats project onto the same `eval_vwvfg_2026` record: `seats/behoerde.json` (issuing authority) and `seats/adressat.json` (addressee). Both map the same sixteen core fields under distinct terminology. `tests/mirror_cases.json` holds seven fixtures; `scripts/verify_mirror_seats.py` checks that both seats return identical CLI results.

## Scope and Context Fields

Only `is_administrative_act_35` is a § 35 input. The CLI tool `eval_vwvfg_2026` requires the full VwVfG record, so the other fifteen fields are context for §§ 41, 43, 44, 48 and 49. Fixtures hold them at neutral values. They do not change the § 35 verdict. The CLI outputs `va_legally_effective_43`, `withdrawal_48_permitted` and `revocation_49_permitted` are not part of this cluster's verdict. Fixture C6 shows the separation: a nullity ground under § 44(2) sets `va_legally_effective_43` to false while the § 35 verdict stays `Holds`, because the definition is met and the effect test is a separate question.

## Contested Doctrine (*Streitstand*)

The concept of *unmittelbare Rechtswirkung nach außen* (E5) and the scope of the *Allgemeinverfügung* in § 35 Satz 2 (E3) are areas of doctrinal discussion. This cluster takes both as Boolean inputs and does not decide them. Recording the split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
