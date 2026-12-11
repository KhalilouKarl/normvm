# KSchG § 4 — Anrufung des Arbeitsgerichts

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(kschg, § 4, 9448, 10300, e4d9da79504ba8cda7ac849b01fd4e55232223ed2c5e40d982e670cfca3abdb5) -->
```xml-slice
<Content><P>Will ein Arbeitnehmer geltend machen, dass eine Kündigung sozial ungerechtfertigt oder aus anderen Gründen rechtsunwirksam ist, so muss er innerhalb von drei Wochen nach Zugang der schriftlichen Kündigung Klage beim Arbeitsgericht auf Feststellung erheben, dass das Arbeitsverhältnis durch die Kündigung nicht aufgelöst ist. Im Falle des § 2 ist die Klage auf Feststellung zu erheben, daß die Änderung der Arbeitsbedingungen sozial ungerechtfertigt oder aus anderen Gründen rechtsunwirksam ist. Hat der Arbeitnehmer Einspruch beim Betriebsrat eingelegt (§ 3), so soll er der Klage die Stellungnahme des Betriebsrats beifügen. Soweit die Kündigung der Zustimmung einer Behörde bedarf, läuft die Frist zur Anrufung des Arbeitsgerichts erst von der Bekanntgabe der Entscheidung der Behörde an den Arbeitnehmer ab.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 4 Satz 1** (the first sentence of the pinned slice: the employee's action against a dismissal). The sentences on § 2 (Änderungskündigung), § 3 (Einspruch beim Betriebsrat, Stellungnahme) and the Behörde clause (the period runs only from the Bekanntgabe of the authority's decision) are out of scope and not modelled.

| Element id | Kind | Words of the slice (Satz 1) |
|---|---|---|
| `geltend_gemacht` (trigger) | BOOL | "Will ein Arbeitnehmer geltend machen, dass eine Kündigung sozial ungerechtfertigt oder aus anderen Gründen rechtsunwirksam ist" |
| `schriftliche_kuendigung_zugegangen` | BOOL | "nach Zugang der schriftlichen Kündigung" |
| `klage_beim_arbeitsgericht` | BOOL | "Klage beim Arbeitsgericht auf Feststellung erheben, dass das Arbeitsverhältnis durch die Kündigung nicht aufgelöst ist" |
| `klage_innerhalb_drei_wochen` | BOOL | "innerhalb von drei Wochen nach Zugang der schriftlichen Kündigung" |

### Verdict rule

- **Silent:** `geltend_gemacht` is false. The employee asserts no defect of the dismissal, so § 4 Satz 1 is not engaged.
- **Holds:** `geltend_gemacht` is true and all of `schriftliche_kuendigung_zugegangen`, `klage_beim_arbeitsgericht` and `klage_innerhalb_drei_wochen` are true. The condition set of Satz 1 is met.
- **Negated:** `geltend_gemacht` is true and at least one of the other three conditions is false.

The legal consequence of a missed period is not stated in the pinned slice and is not modelled. `Holds` means only that the conditions of Satz 1 are met.

### Modelling note

The period "drei Wochen" is modelled as the BOOL element `klage_innerhalb_drei_wochen`, not as an integer. The unit kinds available to the kernel are DAYS, EUR_CENTS, BPS and ENUM, and the slice states weeks, so no integer conversion is taken from the text.

### Witnesses (`core.lean`)

- `silent_witness`: no assertion of a defect, Silent.
- `negated_witness`: assertion made, no action filed, Negated.
- `holds_witness`: all four conditions, Holds.
- `boundary_witness`: the Holds vector against the same vector with the period not met (`klage_innerhalb_drei_wochen` flipped). The two differ in one element and flip Holds to Negated.
- `holds_requires_all_elements`: structural lemma.

`export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

### Scope limits

- Only Satz 1 is modelled. Satz 2 to Satz 4 of the pinned slice are out of scope.
- Doctrine on the start of the period (Zugang, Bekanntgabe) is not decided here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
