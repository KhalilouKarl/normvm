# KStG § 23 — Körperschaftsteuersatz (Formal Specification)

Formal specification of `§ 23 Abs. 1 KStG` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel takes a scope flag, an assessment year and a claimed rate in percent as inputs. It decides whether the claimed rate matches the rate listed in the slice for that Veranlagungszeitraum. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at the year threshold 2027 versus 2028.

## Official Statutory Text (`§ 5 UrhG`)

### § 23 Abs. 1 KStG — Steuersatz (Nr. 1 bis 6)
<!-- @ref(kstg_1977, § 23 Abs. 1 KStG, 150791, 151502, 26b626af4cdda0710b99b18cca7ea8e7be8e326117d424be18e93dd37c75f36e) -->
```xml-slice
<P>(1) Die Körperschaftsteuer beträgt für <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Veranlagungszeiträume bis 2027 15 Prozent,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">den Veranlagungszeitraum 2028 14 Prozent,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">den Veranlagungszeitraum 2029 13 Prozent,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">den Veranlagungszeitraum 2030 12 Prozent,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">den Veranlagungszeitraum 2031 11 Prozent und</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">Veranlagungszeiträume ab 2032 10 Prozent</LA></DD></DL>des zu versteuernden Einkommens.</P>
```

## Inputs

| Input | Statutory anchor | Lean field | Unit |
|---|---|---|---|
| Scope | Körperschaft, deren zu versteuerndes Einkommen besteuert wird (outside this slice, taken as input) | `isKoerperschaft` | Bool |
| Veranlagungszeitraum | Jahr, auf das sich die Rate bezieht (Nr. 1 bis 6) | `assessmentYear` | Int (calendar year) |
| Claimed rate | Vom Rechtsanwender angesetzter Satz | `claimedRatePercent` | Int (percent) |

The slice does not define who is a Körperschaft (§ 1 KStG is outside it). The kernel takes that scope as an input.

## Rate Table (from the slice)

| Veranlagungszeitraum | Rate |
|---|---|
| bis 2027 (Nr. 1) | 15 Prozent |
| 2028 (Nr. 2) | 14 Prozent |
| 2029 (Nr. 3) | 13 Prozent |
| 2030 (Nr. 4) | 12 Prozent |
| 2031 (Nr. 5) | 11 Prozent |
| ab 2032 (Nr. 6) | 10 Prozent |

The rate applies to the zu versteuerndes Einkommen. Computing the tax amount is not part of this cluster.

## Three-Valued Verdict

- **`Holds`:** in scope, and the claimed rate equals the statutory rate for the assessment year.
- **`Negated`:** in scope, and the claimed rate differs from the statutory rate for the assessment year.
- **`Silent`:** not a Körperschaft in scope. § 23 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: claimed rate 15 for 2027 (Holds) versus claimed rate 15 for 2028 (Negated), with the year rising by exactly one.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Note on the Sinneinheit Description

The sinneinheit description reads "fixed 15% corporate income tax base rate". The quoted slice does not say that. It sets 15 percent only for Veranlagungszeiträume up to 2027, then a declining schedule. This cluster follows the slice and does not encode a fixed 15 percent.

## Contested Doctrine (*Streitstand*)

The slice does not address the scope question (who is a Körperschaft) or how the rate is applied to the base. This cluster takes the scope as an input and does not decide those questions. Recording any recognized doctrinal split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
