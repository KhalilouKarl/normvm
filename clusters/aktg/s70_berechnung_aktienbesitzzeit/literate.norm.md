# AktG § 70 — Berechnung der Aktienbesitzzeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 70, 136302, 137082, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>Ist die Ausübung von Rechten aus der Aktie davon abhängig, dass der Aktionär während eines bestimmten Zeitraums Inhaber der Aktie gewesen ist, so steht dem Eigentum ein Anspruch auf Übereignung gegen ein Kreditinstitut, ein Finanzdienstleistungsinstitut, ein Wertpapierinstitut oder ein nach § 53 Absatz 1 Satz 1 oder § 53b Absatz 1 Satz 1 oder Absatz 7 des Kreditwesengesetzes tätiges Unternehmen gleich. Die Eigentumszeit eines Rechtsvorgängers wird dem Aktionär zugerechnet, wenn er die Aktie unentgeltlich, von seinem Treuhänder, als Gesamtrechtsnachfolger, bei Auseinandersetzung einer Gemeinschaft oder bei einer Bestandsübertragung nach § 13 des Versicherungsaufsichtsgesetzes oder § 14 des Gesetzes über Bausparkassen erworben hat.</P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 70 Satz 1** (first sentence: Gleichstellung eines Anspruchs auf Übereignung mit dem Eigentum, wenn die Ausübung von Rechten aus der Aktie von einer Inhaberzeit abhängt). Satz 2 (Zurechnung der Eigentumszeit eines Rechtsvorgängers) is out of scope and not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `holding_period_required` (trigger) | BOOL | `Ist die Ausübung von Rechten aus der Aktie davon abhängig, dass der Aktionär während eines bestimmten Zeitraums Inhaber der Aktie gewesen ist` | `holdingPeriodRequired` |
| `transfer_claim_held` | BOOL | `ein Anspruch auf Übereignung` | `transferClaimHeld` |
| `obligor_listed_institution` | BOOL | `gegen ein Kreditinstitut, ein Finanzdienstleistungsinstitut, ein Wertpapierinstitut oder ein nach § 53 Absatz 1 Satz 1 oder § 53b Absatz 1 Satz 1 oder Absatz 7 des Kreditwesengesetzes tätiges Unternehmen` | `obligorListedInstitution` |

No element is an integer: the slice states no period in days, months or years and no amount. The period `eines bestimmten Zeitraums` is left open by the text and is therefore a BOOL, not a number. The consequence (`steht dem Eigentum … gleich`) is not an input element; `Holds` means that the equation with ownership applies.

## Verdict rule

- **`Holds`:** the trigger holds, a transfer claim is held, and the claim lies against one of the listed institutions (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the transfer claim is absent or lies against an obligor outside the list. Example: `Negated` with the obligor not listed (`factsNoListedObligor`).
- **`Silent`:** the trigger fails. No holding-period dependency exists, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS70`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same position with a transfer claim against a listed institution, `Holds`, versus the same position against an obligor that is not listed, `Negated`. Only `obligor_listed_institution` differs.
- `holds_requires_all_elements`: `Holds` forces all three elements.
- `silent_requires_no_trigger`: `Silent` is reached only when the holding-period dependency is absent.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/aktionaer.json` (Aktionär) and `seats/gesellschaft.json` (Gesellschaft). Each seat question for the obligor element names all four statutory alternatives in one question. `tests/mirror_cases.json` holds eight cases, one per truth vector of the three Booleans: `Holds`, the isolated flips of the Holds vector (claim flip and obligor flip give `Negated`, trigger flip gives `Silent`), a further `Negated` vector, and three `Silent` vectors.

## Scope and limits

The verdict only states whether the conditions of § 70 Satz 1 are met in the input facts. It does not model Satz 2, the calculation of the holding period, the question whether a holding period is required by the rights in a given case, or the consequences of the equation for voting or dividend rights.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
