# ZPO § 23 — Besonderer Gerichtsstand des Vermögens und des Gegenstands

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 23, 147040, 147507, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Für Klagen wegen vermögensrechtlicher Ansprüche gegen eine Person, die im Inland keinen Wohnsitz hat, ist das Gericht zuständig, in dessen Bezirk sich Vermögen derselben oder der mit der Klage in Anspruch genommene Gegenstand befindet. Bei Forderungen gilt als der Ort, wo das Vermögen sich befindet, der Wohnsitz des Schuldners und, wenn für die Forderungen eine Sache zur Sicherheit haftet, auch der Ort, wo die Sache sich befindet.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 23 Satz 1** (Gerichtsstand für Klagen wegen vermögensrechtlicher Ansprüche gegen eine Person ohne inländischen Wohnsitz). Satz 2 (Forderungen: Ort des Vermögens gilt als Wohnsitz des Schuldners bzw. Lage der Sicherheit) is out of scope and not modelled as elements.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `vermoegensrechtlicher_anspruch` (trigger) | BOOL | `Für Klagen wegen vermögensrechtlicher Ansprüche` | `vermoegensrechtlicherAnspruch` |
| `kein_inlaendischer_wohnsitz` | BOOL | `gegen eine Person, die im Inland keinen Wohnsitz hat` | `keinInlaendischerWohnsitz` |
| `vermoegen_oder_gegenstand_im_bezirk` | BOOL | `in dessen Bezirk sich Vermögen derselben oder der mit der Klage in Anspruch genommene Gegenstand befindet` (both alternatives in one condition) | `vermoegenOderGegenstandImBezirk` |

No element is an integer: the slice states no amount, period or count. The consequence (`ist das Gericht zuständig`) is not an input element. `Holds` means that the conditions of Satz 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, the person has no domestic residence, and the assets of that person or the claimed object are in the district (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the residence or the district condition fails.
- **`Silent`:** the trigger fails. The action is not a claim for pecuniary claims, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS23`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same action with all conditions met, `Holds`, versus the same action where the assets or claimed object are not in the district, `Negated`. Only `vermoegen_oder_gegenstand_im_bezirk` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_claim`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (single and multiple failures), `Silent` (trigger absent), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Satz 1 are met in the input facts. It does not model the Satz 2 deeming rule for Forderungen, the determination of the Wohnsitz or of the location of assets, the Streitwert, or the question which court within the district is competent.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
