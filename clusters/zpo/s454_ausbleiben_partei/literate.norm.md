# ZPO § 454 — Ausbleiben der Partei

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 454, 593236, 593825, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Bleibt die Partei in dem zu ihrer Vernehmung oder Beeidigung bestimmten Termin aus, so entscheidet das Gericht unter Berücksichtigung aller Umstände, insbesondere auch etwaiger von der Partei für ihr Ausbleiben angegebener Gründe, nach freiem Ermessen, ob die Aussage als verweigert anzusehen ist.</P><P>(2) War der Termin zur Vernehmung oder Beeidigung der Partei vor dem Prozessgericht bestimmt, so ist im Falle ihres Ausbleibens, wenn nicht das Gericht die Anberaumung eines neuen Vernehmungstermins für geboten erachtet, zur Hauptsache zu verhandeln.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 454 Abs. 2 Satz 1** (Termin vor dem Prozessgericht, Ausbleiben der Partei, Verhandlung zur Hauptsache). Abs. 2 is the only sentence modelled here. Abs. 1 is out of scope: it is a free judicial assessment of whether the testimony counts as refused, based on a weighing of all circumstances, and does not reduce to Boolean conditions. The consequence `zur Hauptsache zu verhandeln` is the outcome of Abs. 2 and is not modelled as an element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `hearing_set_before_prozessgericht` (trigger) | BOOL | `War der Termin zur Vernehmung oder Beeidigung der Partei vor dem Prozessgericht bestimmt` | `hearingSetBeforeProzessgericht` |
| `party_absent` | BOOL | `im Falle ihres Ausbleibens` | `partyAbsent` |
| `new_hearing_deemed_necessary` | BOOL | `wenn nicht das Gericht die Anberaumung eines neuen Vernehmungstermins für geboten erachtet` (the element is negated in `holds`) | `newHearingDeemedNecessary` |

No element is an integer: the slice states no number, amount or period. The consequence `zur Hauptsache zu verhandeln` is not an input element. `Holds` means that the consequence of Abs. 2 Satz 1 applies.

## Verdict rule

- **`Holds`:** the trigger holds, `party_absent` holds, and `new_hearing_deemed_necessary` does not hold (`holds` = `all` of the two positive elements and `not` of the court-deemed-necessary element).
- **`Negated`:** the trigger holds but the party did not fail to appear, or the court deems a new examination hearing necessary.
- **`Silent`:** the trigger fails. The hearing was not set before the Prozessgericht, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS454`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with the court not deeming a new hearing necessary, `Holds`, versus the same facts with the court deeming a new hearing necessary, `Negated`. Only `new_hearing_deemed_necessary` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and `party_absent`, and the absence of `new_hearing_deemed_necessary`.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/party_a.json` (Gegenpartei der ausgebliebenen Partei) and `seats/party_b.json` (die zur Vernehmung bestimmte Partei). `tests/mirror_cases.json` holds eight cases: three base cases (`Holds`, `Negated` with both failures, `Silent`) and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the other two flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts. It does not model Abs. 1, the free judicial assessment of reasons given for the absence, the content of the new examination hearing, or the procedural steps that follow the consequence.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
