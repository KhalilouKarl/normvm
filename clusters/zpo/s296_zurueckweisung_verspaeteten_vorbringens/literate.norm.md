# ZPO § 296 — Zurückweisung verspäteten Vorbringens

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 296, 430917, 432093, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Angriffs- und Verteidigungsmittel, die erst nach Ablauf einer hierfür gesetzten Frist (§ 273 Abs. 2 Nr. 1 und, soweit die Fristsetzung gegenüber einer Partei ergeht, 5, § 275 Abs. 1 Satz 1, Abs. 3, 4, § 276 Abs. 1 Satz 2, Abs. 3, § 277) vorgebracht werden, sind nur zuzulassen, wenn nach der freien Überzeugung des Gerichts ihre Zulassung die Erledigung des Rechtsstreits nicht verzögern würde oder wenn die Partei die Verspätung genügend entschuldigt.</P><P>(2) Angriffs- und Verteidigungsmittel, die entgegen § 282 Abs. 1 nicht rechtzeitig vorgebracht oder entgegen § 282 Abs. 2 nicht rechtzeitig mitgeteilt werden, können zurückgewiesen werden, wenn ihre Zulassung nach der freien Überzeugung des Gerichts die Erledigung des Rechtsstreits verzögern würde und die Verspätung auf grober Nachlässigkeit beruht.</P><P>(3) Verspätete Rügen, die die Zulässigkeit der Klage betreffen und auf die der Beklagte verzichten kann, sind nur zuzulassen, wenn der Beklagte die Verspätung genügend entschuldigt.</P><P>(4) In den Fällen der Absätze 1 und 3 ist der Entschuldigungsgrund auf Verlangen des Gerichts glaubhaft zu machen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 296 Abs. 2** (Zurückweisung von Angriffs- und Verteidigungsmitteln, die entgegen § 282 Abs. 1 nicht rechtzeitig vorgebracht oder entgegen § 282 Abs. 2 nicht rechtzeitig mitgeteilt werden). The operative sentence is `können zurückgewiesen werden, wenn ihre Zulassung nach der freien Überzeugung des Gerichts die Erledigung des Rechtsstreits verzögern würde und die Verspätung auf grober Nachlässigkeit beruht.`

Out of scope: Abs. 1 (Fristsetzung and the Zulassung rule with `Entschuldigungsgrund`), Abs. 3 (late Rügen on the admissibility of the Klage) and Abs. 4 (Glaubhaftmachung). The cross-references in Abs. 1 to §§ 273, 275, 276 and 277 are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `late_under_282` (trigger) | BOOL | `Angriffs- und Verteidigungsmittel` … `entgegen § 282 Abs. 1 nicht rechtzeitig vorgebracht oder entgegen § 282 Abs. 2 nicht rechtzeitig mitgeteilt` | `lateUnder282` |
| `delays_proceedings` | BOOL | `nach der freien Überzeugung des Gerichts ihre Zulassung die Erledigung des Rechtsstreits verzögern würde` | `delaysProceedings` |
| `gross_negligence` | BOOL | `die Verspätung auf grober Nachlässigkeit beruht` | `grossNegligence` |

No element is an integer: the slice states no period, amount or count for this subsection. The consequence (`zurückgewiesen werden`) is not an input element. The discretionary wording (`können`) is not modelled as a separate condition: `Holds` means that the conditions of Abs. 2 are met, not that the means must be rejected.

## Verdict rule

- **`Holds`:** `late_under_282`, `delays_proceedings` and `gross_negligence` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the delay or the gross negligence fails.
- **`Silent`:** the trigger fails. The means was not submitted or notified late, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS296`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same late means with the delay and the gross negligence present, `Holds`, versus the same means with gross negligence absent, `Negated`. Only `gross_negligence` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the delay and the gross negligence.
- `silent_requires_no_late_means`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). The seat questions for `late_under_282` cover both alternatives of the trigger (`nicht rechtzeitig vorgebracht` and `nicht rechtzeitig mitgeteilt`). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (no delay and no negligence), `Silent` (not late), the trigger flip from `Holds` (`Silent`), and one isolated flip per remaining element from the `Holds` vector (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the free conviction of the court is formed, how the Verspätung is established, or what procedural consequence follows from a rejection.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
