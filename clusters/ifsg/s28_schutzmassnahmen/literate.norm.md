# IfSG § 28 — Schutzmaßnahmen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 28, 227481, 229529, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>(1) Werden Kranke, Krankheitsverdächtige, Ansteckungsverdächtige oder Ausscheider festgestellt oder ergibt sich, dass ein Verstorbener krank, krankheitsverdächtig oder Ausscheider war, so trifft die zuständige Behörde die notwendigen Schutzmaßnahmen, insbesondere die in den §§ 28a, 28b und 29 bis 31 genannten, soweit und solange es zur Verhinderung der Verbreitung übertragbarer Krankheiten erforderlich ist; sie kann insbesondere Personen verpflichten, den Ort, an dem sie sich befinden, nicht oder nur unter bestimmten Bedingungen zu verlassen oder von ihr bestimmte Orte oder öffentliche Orte nicht oder nur unter bestimmten Bedingungen zu betreten. Unter den Voraussetzungen von Satz 1 kann die zuständige Behörde Veranstaltungen oder sonstige Ansammlungen von Menschen beschränken oder verbieten und Badeanstalten oder in § 33 genannte Gemeinschaftseinrichtungen oder Teile davon schließen. Eine Heilbehandlung darf nicht angeordnet werden. Die Grundrechte der körperlichen Unversehrtheit (Artikel 2 Absatz 2 Satz 1 des Grundgesetzes), der Freiheit der Person (Artikel 2 Absatz 2 Satz 2 des Grundgesetzes), der Versammlungsfreiheit (Artikel 8 des Grundgesetzes), der Freizügigkeit (Artikel 11 Absatz 1 des Grundgesetzes) und der Unverletzlichkeit der Wohnung (Artikel 13 Absatz 1 des Grundgesetzes) werden insoweit eingeschränkt.</P><P>(2) Wird festgestellt, dass eine Person in einer Gemeinschaftseinrichtung an Masern erkrankt, dessen verdächtig oder ansteckungsverdächtig ist, kann die zuständige Behörde Personen, die weder einen Impfschutz, der den Empfehlungen der Ständigen Impfkommission entspricht, noch eine Immunität gegen Masern durch ärztliches Zeugnis nachweisen können, die in § 34 Absatz 1 Satz 1 und 2 genannten Verbote erteilen, bis eine Weiterverbreitung der Krankheit in der Gemeinschaftseinrichtung nicht mehr zu befürchten ist.</P><P>(3) Für Maßnahmen nach den Absätzen 1 und 2 gilt § 16 Abs. 5 bis 8, für ihre Überwachung außerdem § 16 Abs. 2 entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 28 Abs. 1 Satz 1** (Feststellung von Kranken, Krankheitsverdächtigen, Ansteckungsverdächtigen oder Ausscheidern und die Pflicht der zuständigen Behörde, die notwendigen Schutzmaßnahmen zu treffen). The other parts are out of scope: § 28 Abs. 1 Satz 2 (Beschränkung oder Verbot von Veranstaltungen, Schließung von Einrichtungen), the Grundrechte sentence at the end of Abs. 1, § 28 Abs. 2 (Masern in Gemeinschaftseinrichtungen) and § 28 Abs. 3 (Verweis auf § 16). The legal consequence of Satz 1 (die Behörde trifft die Schutzmaßnahmen, insbesondere die Verpflichtung, einen Ort nicht zu verlassen oder zu betreten) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1 Satz 1) | Kind | Role |
|---|---|---|---|
| `krankheitsfall_festgestellt` | „Werden Kranke, Krankheitsverdächtige, Ansteckungsverdächtige oder Ausscheider festgestellt oder ergibt sich, dass ein Verstorbener krank, krankheitsverdächtig oder Ausscheider war“ | BOOL | `trigger` |
| `zustaendige_behoerde` | „so trifft die zuständige Behörde“ | BOOL | condition in `holds` |
| `verhinderung_erforderlich` | „soweit und solange es zur Verhinderung der Verbreitung übertragbarer Krankheiten erforderlich ist“ | BOOL | condition in `holds` |

The slice states no number in Abs. 1 Satz 1, so no integer element is used. The period and extent limit „soweit und solange“ is modelled as one Boolean element (`verhinderung_erforderlich`), not as an integer.

## Verdict rule

- **`Silent`:** `krankheitsfall_festgestellt` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `zustaendige_behoerde` and `verhinderung_erforderlich` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Negated, two Silent, and one isolated flip per element from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `zustaendige_behoerde` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/behoerde.json` (zuständige Behörde, erlassende Stelle) and `seats/betroffene_person.json` (betroffene Person) map the same three core fields. The trigger question on each seat names every alternative of the trigger: Kranke, Krankheitsverdächtige, Ansteckungsverdächtige, Ausscheider, and the deceased-person alternatives (krank, krankheitsverdächtig, Ausscheider). The necessity question names both „soweit“ and „solange“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
