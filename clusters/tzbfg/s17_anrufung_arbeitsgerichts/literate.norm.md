# TzBfG § 17 — Anrufung des Arbeitsgerichts

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tzbfg, § 17, 31893, 32538, 3bea4321d31330fba7a0dea7ee4d70c85c7ce8b70d881c22fa0def8461b35800) -->
```xml-slice
<Content><P>Will der Arbeitnehmer geltend machen, dass die Befristung eines Arbeitsvertrages rechtsunwirksam ist, so muss er innerhalb von drei Wochen nach dem vereinbarten Ende des befristeten Arbeitsvertrages Klage beim Arbeitsgericht auf Feststellung erheben, dass das Arbeitsverhältnis auf Grund der Befristung nicht beendet ist. Die §§ 5 bis 7 des Kündigungsschutzgesetzes gelten entsprechend. Wird das Arbeitsverhältnis nach dem vereinbarten Ende fortgesetzt, so beginnt die Frist nach Satz 1 mit dem Zugang der schriftlichen Erklärung des Arbeitgebers, dass das Arbeitsverhältnis auf Grund der Befristung beendet sei.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 17 Satz 1** (the only paragraph of § 17 in the pinned slice). Satz 2 (entsprechende Anwendung der §§ 5 bis 7 KSchG) and Satz 4 (Fristbeginn bei Fortsetzung des Arbeitsverhältnisses nach dem vereinbarten Ende) are **out of scope** for this cluster. Satz 2 is a cross-reference to other statutes and Satz 4 changes the start of the period; neither is modelled here.

Elements are conditions only. The legal consequence of the period is not an input.

| Element id | Kind | Slice words it maps to |
|---|---|---|
| `geltend_machen_unwirksamkeit` (trigger, E1) | BOOL | "Will der Arbeitnehmer geltend machen, dass die Befristung eines Arbeitsvertrages rechtsunwirksam ist" |
| `feststellungsklage_erhoben` (E2) | BOOL | "Klage beim Arbeitsgericht auf Feststellung erheben, dass das Arbeitsverhältnis auf Grund der Befristung nicht beendet ist" |
| `klage_innerhalb_drei_wochen` (E3) | BOOL | "innerhalb von drei Wochen nach dem vereinbarten Ende des befristeten Arbeitsvertrages" |

Notes on the mapping:
- The period "drei Wochen" is a period stated in weeks, not in days, so it is modelled as a BOOL ("innerhalb der Frist") and not as a DAYS integer. No day count is derived or invented.
- The integer-free model means the boundary witness flips the timing element itself (E3) rather than comparing a count against a threshold.

## Verdict rule

- `trigger` = E1 `geltend_machen_unwirksamkeit`. When false the verdict is **Silent**: § 17 Satz 1 is not engaged.
- `holds` = E1 and E2 and E3 (all three conditions).
- When E1 is true and `holds` is false the verdict is **Negated**.

The Lean function `NormVM.Clusters.TzbfgS17.Export.evalVerdict` takes the three elements in manifest order and returns the same three-valued verdict as the Rust kernel (`eval_tatbestand_v1`).

## Witnesses

`core.lean` proves `silent_witness`, `negated_witness` and `holds_witness`, plus `boundary_witness` (E3 flipped alone, 2 of 3 versus 3 of 3 conditions, Negated versus Holds). It also proves `holds_requires_all_elements` and `silent_requires_no_assertion` as general lemmas.

`export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six fixtures. C1 is the Holds vector. C2, C3 and C4 each flip exactly one element of C1 (E3 gives Negated, E2 gives Negated, E1 gives Silent). C5 is the all-false Silent vector and C6 is the Negated vector with both E2 and E3 false.

## Opposing seats

Two seats project onto the same three core fields: `seats/arbeitnehmer.json` (Kläger) and `seats/arbeitgeber.json` (Beklagter). Each seat maps every core field and uses its own question wording.

## Scope limits

- Only § 17 Satz 1 is modelled. Satz 2 and Satz 4 are out of scope.
- Whether a particular assertion is "rechtsunwirksam" under the Befristungsrecht is not decided here. E1 is taken as an input.
- The date on which the fixed term ended and the date of receipt of the action are not modelled. E3 is taken as an input.
- The reference to §§ 5 bis 7 KSchG is not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
