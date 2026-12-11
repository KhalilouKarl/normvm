# FamFG § 117 — Rechtsmittel in Ehe- und Familienstreitsachen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 117, 265542, 266921, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) In Ehesachen und Familienstreitsachen hat der Beschwerdeführer zur Begründung der Beschwerde einen bestimmten Sachantrag zu stellen und diesen zu begründen. Die Begründung ist beim Beschwerdegericht einzureichen. Die Frist zur Begründung der Beschwerde beträgt zwei Monate und beginnt mit der schriftlichen Bekanntgabe des Beschlusses, spätestens mit Ablauf von fünf Monaten nach Erlass des Beschlusses. § 520 Abs. 2 Satz 2 und 3 sowie § 522 Abs. 1 Satz 1, 2 und 4 der Zivilprozessordnung gelten entsprechend.</P><P>(2) Die §§ 514, 516 Abs. 3, § 521 Abs. 2, § 524 Abs. 2 Satz 2 und 3, die §§ 527, 528, 538 Abs. 2 und § 539 der Zivilprozessordnung gelten im Beschwerdeverfahren entsprechend. Einer Güteverhandlung bedarf es im Beschwerde- und Rechtsbeschwerdeverfahren nicht.</P><P>(3) Beabsichtigt das Beschwerdegericht von einzelnen Verfahrensschritten nach § 68 Abs. 3 Satz 2 abzusehen, hat das Gericht die Beteiligten zuvor darauf hinzuweisen.</P><P>(4) Wird die Endentscheidung in dem Termin, in dem die mündliche Verhandlung geschlossen wurde, verkündet, kann die Begründung auch in die Niederschrift aufgenommen werden.</P><P>(5) Für die Wiedereinsetzung gegen die Versäumung der Fristen zur Begründung der Beschwerde und Rechtsbeschwerde gelten die §§ 233 und 234 Abs. 1 Satz 2 der Zivilprozessordnung entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 117 Abs. 1** (Begründung der Beschwerde in Ehe- und Familienstreitsachen). Sentence 1 states that the appellant must state a particular Sachantrag and justify it (`bestimmter Sachantrag`). Sentence 2 states the filing place (`Die Begründung ist beim Beschwerdegericht einzureichen`). Sentence 3 states the period (`zwei Monate`, running from the written notice of the decision, and at the latest five months after its issue). The reference to § 520 Abs. 2 and § 522 Abs. 1 ZPO in sentence 4 is a cross-reference and is not modelled.

Out of scope: Abs. 2 (procedural references to the ZPO), Abs. 3 (notice of intended omission of procedural steps), Abs. 4 (oral record of the reasons), Abs. 5 (restoration of the period, which is a cross-reference to §§ 233, 234 ZPO). The content of the cross-referenced ZPO provisions is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `ehe_or_familienstreit` (trigger) | BOOL | `In Ehesachen und Familienstreitsachen` | `eheOrFamilienstreit` |
| `bestimmter_sachantrag` | BOOL | `einen bestimmten Sachantrag zu stellen und diesen zu begründen` | `bestimmterSachantrag` |
| `begruendung_beim_beschwerdegericht` | BOOL | `Die Begründung ist beim Beschwerdegericht einzureichen.` | `begruendungBeimBeschwerdegericht` |
| `begruendung_innerhalb_frist` | BOOL | `Die Frist zur Begründung der Beschwerde beträgt zwei Monate und beginnt mit der schriftlichen Bekanntgabe des Beschlusses, spätestens mit Ablauf von fünf Monaten nach Erlass des Beschlusses.` | `begruendungInnerhalbFrist` |

No element is an integer. The period is stated in months, so it is modelled as the Boolean `begruendung_innerhalb_frist` (within the period) and not as a day count. The duty to state the Sachantrag and the consequence of the rule are not input elements: `Holds` means that the requirements of Abs. 1 are met by the reasoning in the input facts.

## Verdict rule

- **`Holds`:** the trigger holds, and `bestimmter_sachantrag`, `begruendung_beim_beschwerdegericht` and `begruendung_innerhalb_frist` all hold (`holds` = `all` of the four elements).
- **`Negated`:** the trigger holds but at least one of the three requirements fails. Example: `Negated` with the period missed (`factsLate`).
- **`Silent`:** the trigger fails. The proceeding is neither an Ehesache nor a Familienstreitsache, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS117`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same appeal with all requirements met, `Holds`, versus the same appeal with the period missed, `Negated`. Only `begruendung_innerhalb_frist` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and every requirement.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/beschwerdefuehrer.json` (Beschwerdeführer) and `seats/beschwerdegegner.json` (Beschwerdegegner). The seat questions for the period name both alternatives (two months from written notice, at the latest five months after issue), and the trigger question names both proceeding types. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (neither proceeding type, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the three requirement flips give `Negated`).

## Scope and limits

The verdict only states whether the requirements of Abs. 1 are met by the input facts. It does not decide whether a period was validly started, whether a restoration of the period under Abs. 5 applies, or the procedural consequences of a missed period. It does not model the content of a Sachantrag or the sufficiency of the reasons given.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
