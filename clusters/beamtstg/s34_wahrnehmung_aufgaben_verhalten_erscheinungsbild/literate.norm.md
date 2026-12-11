# BeamtStG § 34 — Wahrnehmung der Aufgaben, Verhalten und Erscheinungsbild

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(beamtstg, § 34, 61828, 63551, 56ceea477290b7661e34024ab4e9dc7a721782030864a4a365e74df2dfc07e8c) -->
```xml-slice
<Content><P>(1) Beamtinnen und Beamte haben sich mit vollem persönlichem Einsatz ihrem Beruf zu widmen. Sie haben die übertragenen Aufgaben uneigennützig nach bestem Gewissen wahrzunehmen. Ihr Verhalten innerhalb und außerhalb des Dienstes muss der Achtung und dem Vertrauen gerecht werden, die ihr Beruf erfordern.</P><P>(2) Beamtinnen und Beamte haben bei der Ausübung des Dienstes oder bei einer Tätigkeit mit unmittelbarem Dienstbezug auch hinsichtlich ihres Erscheinungsbilds Rücksicht auf das ihrem Amt entgegengebrachte Vertrauen zu nehmen. Insbesondere das Tragen von bestimmten Kleidungsstücken, Schmuck, Symbolen und Tätowierungen im sichtbaren Bereich sowie die Art der Haar- und Barttracht können eingeschränkt oder untersagt werden, soweit die Funktionsfähigkeit der Verwaltung oder die Pflicht zum achtungs- und vertrauenswürdigen Verhalten dies erfordert. Das ist insbesondere dann der Fall, wenn Merkmale des Erscheinungsbilds nach Satz 2 durch ihre über das übliche Maß hinausgehende besonders individualisierende Art geeignet sind, die amtliche Funktion der Beamtin oder des Beamten in den Hintergrund zu drängen. Religiös oder weltanschaulich konnotierte Merkmale des Erscheinungsbilds nach Satz 2 können nur dann eingeschränkt oder untersagt werden, wenn sie objektiv geeignet sind, das Vertrauen in die neutrale Amtsführung der Beamtin oder des Beamten zu beeinträchtigen. Die Einzelheiten nach den Sätzen 2 bis 4 können durch Landesrecht bestimmt werden. Die Verhüllung des Gesichts bei der Ausübung des Dienstes oder bei einer Tätigkeit mit unmittelbarem Dienstbezug ist stets unzulässig, es sei denn, dienstliche oder gesundheitliche Gründe erfordern dies.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 34 Abs. 2 Satz 6** (the sentence beginning "Die Verhüllung des Gesichts"). The other sentences of Abs. 1 and Abs. 2 (Satz 1 to Satz 5) and Abs. 1 are out of scope and are not modelled here. The modelled sentence contains no numeric threshold, so every element is a `BOOL`.

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `face_covered` | BOOL | "Die Verhüllung des Gesichts" | trigger: Silent when false |
| `service_context` | BOOL | "bei der Ausübung des Dienstes oder bei einer Tätigkeit mit unmittelbarem Dienstbezug" | condition |
| `dienstlicher_grund` | BOOL | "dienstliche Gründe erfordern dies" | exception (must be false for Holds) |
| `gesundheitlicher_grund` | BOOL | "gesundheitliche Gründe erfordern dies" | exception (must be false for Holds) |

The clause "ist stets unzulässig" is the legal consequence. It is not an element. `Holds` means that this consequence applies.

## Verdict rule

- `trigger` = `face_covered`. If it is false, the verdict is `Silent`.
- `holds` = `face_covered` AND `service_context` AND NOT `dienstlicher_grund` AND NOT `gesundheitlicher_grund`.
- Otherwise (trigger true, holds false) the verdict is `Negated`.

Both exceptions are read through the statute's clause "es sei denn, dienstliche oder gesundheitliche Gründe erfordern dies": a covering that is required by official or health grounds is not captured by `Holds`.

## Witnesses

`core.lean` (namespace `NormVM.Clusters.BeamtstgS34`):
- `silent_witness`: no face covering (`factsSilent`).
- `negated_witness`: covering outside the service context (`factsOutsideService`).
- `holds_witness`: covering in the service context with no justifying ground (`factsProhibited`).
- `boundary_witness`: the two inputs `factsProhibited` and `factsOutsideService` differ only in `service_context`, and the verdict moves from `Holds` to `Negated`.
- `holds_requires_all_conditions` and `silent_requires_no_covering` as general lemmas.

`export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six fixtures: one `Holds`, three `Negated`, two `Silent`. Every single-element flip from the `Holds` vector is included (C2, C4, C5 and C6).

## Opposing seats

- `seats/dienstherr.json`: the employer (authority) asks about the four elements.
- `seats/beamter.json`: the civil servant answers the same four elements.

Both seats map exactly the four element ids. The `service_context` question in each seat covers both statutory alternatives ("bei der Ausübung des Dienstes" and "bei einer Tätigkeit mit unmittelbarem Dienstbezug"). The exception questions cover both "dienstliche" and "gesundheitliche" grounds.

## Scope limits

- Only Abs. 2 Satz 6 is modelled. Abs. 1 (duty to dedicate oneself and to act conscientiously) and Abs. 2 Satz 1 to Satz 5 (general restriction of appearance, the "Landesrecht" clause) are out of scope.
- The model does not decide whether a given restriction is proportionate, and it does not evaluate the "funktionsfähigkeit" or "Vertrauen" standards used elsewhere in the section.
- No dates, amounts or other numeric thresholds are used, because none are stated in the modelled sentence.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
