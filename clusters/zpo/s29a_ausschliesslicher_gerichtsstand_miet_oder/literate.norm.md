# ZPO § 29a — Ausschließlicher Gerichtsstand bei Miet- oder Pachträumen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 29a, 152224, 152623, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Für Streitigkeiten über Ansprüche aus Miet- oder Pachtverhältnissen über Räume oder über das Bestehen solcher Verhältnisse ist das Gericht ausschließlich zuständig, in dessen Bezirk sich die Räume befinden.</P><P>(2) Absatz 1 ist nicht anzuwenden, wenn es sich um Wohnraum der in § 549 Abs. 2 Nr. 1 bis 3 des Bürgerlichen Gesetzbuchs genannten Art handelt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 29a Abs. 1** (ausschließlicher Gerichtsstand für Streitigkeiten über Miet- oder Pachträume). The scope exclusion in **Abs. 2** (`Absatz 1 ist nicht anzuwenden, wenn es sich um Wohnraum … handelt`) is modelled as a third element that takes the case out of Abs. 1 (part of the trigger, not of `holds`). Both subsections are in the slice above; no other subsection of § 29a is in the slice.

| Element id | Kind | Words of the slice | Lean parameter |
|---|---|---|---|
| `rental_dispute_over_rooms` (trigger) | BOOL | `Für Streitigkeiten über Ansprüche aus Miet- oder Pachtverhältnissen über Räume oder über das Bestehen solcher Verhältnisse` | `rentalDisputeOverRooms` |
| `rooms_in_court_district` | BOOL | `in dessen Bezirk sich die Räume befinden` | `roomsInCourtDistrict` |
| `excluded_residential_549` | BOOL | `wenn es sich um Wohnraum der in § 549 Abs. 2 Nr. 1 bis 3 des Bürgerlichen Gesetzbuchs genannten Art handelt` (Abs. 2) | `excludedResidential549` |

No element is an integer: the slice states no amount, period or count. The consequence (`ist das Gericht ausschließlich zuständig`) is not an input element. `Holds` means that Abs. 1 is engaged (the trigger holds and the Abs. 2 exclusion does not apply) and the court-district condition is met. The alternatives of the trigger (Ansprüche aus Mietverhältnissen, Ansprüche aus Pachtverhältnissen, Bestehen solcher Verhältnisse) are all covered by the single trigger element and by the seat questions.

## Verdict rule

- **Trigger:** `all` of `rental_dispute_over_rooms` and `not` of `excluded_residential_549`. Abs. 2 says Absatz 1 `ist nicht anzuwenden`; a scope exclusion means Abs. 1 is not engaged, so it belongs in the trigger.
- **`Holds`:** the trigger holds and `rooms_in_court_district` holds (`holds` = `all` of `rental_dispute_over_rooms` and the court-district condition).
- **`Negated`:** the trigger holds (dispute present, no Abs. 2 exclusion) but the court-district condition fails.
- **`Silent`:** no dispute of the kind named in Abs. 1 is present, or the Abs. 2 residential exclusion applies. In both cases Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS29a`):
- `silent_witness`, `negated_witness`, `holds_witness`, `excluded_silent_witness` (decided by kernel evaluation).
- `boundary_witness`: the same dispute with the rooms in the court's district and no exclusion, `Holds`, versus the same dispute with the Abs. 2 exclusion present, `Silent`. Only `excluded_residential_549` differs.
- `holds_requires_all_elements`: `Holds` forces the dispute, the court-district condition and the absence of the exclusion.
- `negated_requires_outside_district`: `Negated` forces the dispute, the absence of the exclusion and rooms outside the district.
- `silent_requires_no_dispute_or_exclusion`: `Silent` is reached only when no dispute is present or the Abs. 2 exclusion applies.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`, `export_excluded_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). The trigger question names every alternative of the slice in one question (Miet- or Pachtverhältnis, Bestehen solcher Verhältnisse). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (rooms outside the district), `Silent` (no dispute, with and without other facts set; Abs. 2 exclusion, with and without the court-district condition), and one isolated flip per element from the `Holds` vector (the dispute flip and the exclusion flip give `Silent`, the court-district flip gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 29a Abs. 1 and Abs. 2 are met in the input facts. It does not decide which court is the court of the district in which the rooms are located, does not model the classification of a premises under § 549 Abs. 2 BGB beyond the Boolean input, and does not model the procedural consequences of a jurisdiction finding.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
