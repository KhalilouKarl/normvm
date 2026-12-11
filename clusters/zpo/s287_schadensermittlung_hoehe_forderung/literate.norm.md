# ZPO § 287 — Schadensermittlung; Höhe der Forderung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 287, 424510, 425507, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Ist unter den Parteien streitig, ob ein Schaden entstanden sei und wie hoch sich der Schaden oder ein zu ersetzendes Interesse belaufe, so entscheidet hierüber das Gericht unter Würdigung aller Umstände nach freier Überzeugung. Ob und inwieweit eine beantragte Beweisaufnahme oder von Amts wegen die Begutachtung durch Sachverständige anzuordnen sei, bleibt dem Ermessen des Gerichts überlassen. Das Gericht kann den Beweisführer über den Schaden oder das Interesse vernehmen; die Vorschriften des § 452 Abs. 1 Satz 1, Abs. 2 bis 4 gelten entsprechend.</P><P>(2) Die Vorschriften des Absatzes 1 Satz 1, 2 sind bei vermögensrechtlichen Streitigkeiten auch in anderen Fällen entsprechend anzuwenden, soweit unter den Parteien die Höhe einer Forderung streitig ist und die vollständige Aufklärung aller hierfür maßgebenden Umstände mit Schwierigkeiten verbunden ist, die zu der Bedeutung des streitigen Teiles der Forderung in keinem Verhältnis stehen.</P></Content>
```

## Modelled subsection

This cluster models **§ 287 Abs. 2 Satz 1** of the slice above. Its legal consequence is that the rules of § 287 Abs. 1 Satz 1 and 2 apply *entsprechend*. The consequence is not an input element: `Holds` means that the consequence applies.

Out of scope: § 287 Abs. 1 (the court's free conviction on the existence and amount of a damage and the court's discretion on evidence) is not modelled. The reference to § 452 Abs. 1 Satz 1 and Abs. 2 to 4 is not modelled. The words *„auch in anderen Fällen"* are read as the Abs. 2 scope and are not separately modelled.

## Tatbestand → elements

The Abs. 2 conditions are cumulative. Each element below is one condition from the slice. The slice contains no numeric threshold, so all elements are BOOL.

| Element id | Kind | Words of the slice | Lean argument |
|---|---|---|---|
| `vermoegensrechtlich` (E1, gate) | BOOL | „bei vermögensrechtlichen Streitigkeiten" | `vermoegensrechtlich` |
| `forderung_streitig` (E2) | BOOL | „soweit unter den Parteien die Höhe einer Forderung streitig ist" | `forderungStreitig` |
| `aufklaerung_schwierig` (E3) | BOOL | „die vollständige Aufklärung aller hierfür maßgebenden Umstände mit Schwierigkeiten verbunden ist" | `aufklaerungSchwierig` |
| `ausser_verhaeltnis` (E4) | BOOL | „die zu der Bedeutung des streitigen Teiles der Forderung in keinem Verhältnis stehen" | `ausserVerhaeltnis` |

E1 is the `trigger`. If E1 is false, the norm is not engaged (Silent). E2 to E4 are the `holds.all` conjunction together with E1.

## Verdict rule

- **`Holds`:** E1, E2, E3 and E4 all hold. The consequence of Abs. 2 (entsprechende Anwendung von Abs. 1 Satz 1, 2) applies.
- **`Negated`:** E1 holds and at least one of E2 to E4 fails.
- **`Silent`:** E1 fails. The norm is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS287`) proves:
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsHolds` and `factsNegated` differ only in E4 (`ausser_verhaeltnis`). The verdict changes from `Holds` to `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_gate` as general lemmas.

`export.lean` restates the verdict function as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` contains seven cases: Holds (C1), Negated at the E4 boundary (C2), Silent (C3, C6), Negated for each of E2 and E3 (C4, C5), and Negated with only the gate met (C7).

## Opposing seats

`seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter) each map the four elements to a seat field. Both seats use the same core fields and the same unit kinds.

## Scope limits

- Only Abs. 2 Satz 1 is modelled. Abs. 1 is out of scope.
- The disproportion test (E4) is a qualitative BOOL. The slice gives no measure of proportion, so the model does not compare amounts.
- The `soweit` clause limits the extent of the consequence to the disputed part of the claim. The model records only whether the conditions hold, not the extent.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
