# ZPO § 29a — Ausschließlicher Gerichtsstand bei Miet- oder Pachträumen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 29a, 152224, 152623, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Für Streitigkeiten über Ansprüche aus Miet- oder Pachtverhältnissen über Räume oder über das Bestehen solcher Verhältnisse ist das Gericht ausschließlich zuständig, in dessen Bezirk sich die Räume befinden.</P><P>(2) Absatz 1 ist nicht anzuwenden, wenn es sich um Wohnraum der in § 549 Abs. 2 Nr. 1 bis 3 des Bürgerlichen Gesetzbuchs genannten Art handelt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 29a Abs. 1** (ausschließlicher Gerichtsstand für Streitigkeiten über Miet- oder Pachträume). The exception in **Abs. 2** (`Absatz 1 ist nicht anzuwenden, wenn es sich um Wohnraum … handelt`) is modelled as a third element. Both subsections are in the slice above; no other subsection of § 29a is in the slice.

| Element id | Kind | Words of the slice | Lean parameter |
|---|---|---|---|
| `rental_dispute_over_rooms` (trigger) | BOOL | `Für Streitigkeiten über Ansprüche aus Miet- oder Pachtverhältnissen über Räume oder über das Bestehen solcher Verhältnisse` | `rentalDisputeOverRooms` |
| `rooms_in_court_district` | BOOL | `in dessen Bezirk sich die Räume befinden` | `roomsInCourtDistrict` |
| `excluded_residential_549` | BOOL | `wenn es sich um Wohnraum der in § 549 Abs. 2 Nr. 1 bis 3 des Bürgerlichen Gesetzbuchs genannten Art handelt` (Abs. 2) | `excludedResidential549` |

No element is an integer: the slice states no amount, period or count. The consequence (`ist das Gericht ausschließlich zuständig`) is not an input element. `Holds` means that the court-district condition is met and the Abs. 2 exception does not apply. The alternatives of the trigger (Ansprüche aus Mietverhältnissen, Ansprüche aus Pachtverhältnissen, Bestehen solcher Verhältnisse) are all covered by the single trigger element and by the seat questions.

## Verdict rule

- **`Holds`:** the trigger holds, `rooms_in_court_district` holds, and `excluded_residential_549` does not hold (`holds` = `all` of the trigger and the court-district condition, and `not` of the exception).
- **`Negated`:** the trigger holds but the court-district condition fails or the Abs. 2 exception applies.
- **`Silent`:** the trigger fails. No dispute of the kind named in Abs. 1 is present, so § 29a is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS29a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same dispute with the rooms in the court's district and no exception, `Holds`, versus the same dispute with the Abs. 2 exception present, `Negated`. Only `excluded_residential_549` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the court-district condition and the absence of the exception.
- `silent_requires_no_dispute`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). The trigger question names every alternative of the slice in one question (Miet- or Pachtverhältnis, Bestehen solcher Verhältnisse). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (single and multiple failures), `Silent` (trigger absent, with and without other facts set), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the court-district flip and the exception flip give `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 29a Abs. 1 and Abs. 2 are met in the input facts. It does not decide which court is the court of the district in which the rooms are located, does not model the classification of a premises under § 549 Abs. 2 BGB beyond the Boolean input, and does not model the procedural consequences of a jurisdiction finding.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
