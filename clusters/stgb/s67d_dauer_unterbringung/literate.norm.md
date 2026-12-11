# StGB § 67d — Dauer der Unterbringung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 67d, 208897, 212078, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>(1) Die Unterbringung in einer Entziehungsanstalt darf zwei Jahre nicht übersteigen. Die Frist läuft vom Beginn der Unterbringung an. Wird vor einer Freiheitsstrafe eine daneben angeordnete freiheitsentziehende Maßregel vollzogen, so verlängert sich die Höchstfrist um die Dauer der Freiheitsstrafe, soweit die Zeit des Vollzugs der Maßregel auf die Strafe angerechnet wird.</P><P>(2) Ist keine Höchstfrist vorgesehen oder ist die Frist noch nicht abgelaufen, so setzt das Gericht die weitere Vollstreckung der Unterbringung zur Bewährung aus, wenn zu erwarten ist, daß der Untergebrachte außerhalb des Maßregelvollzugs keine erheblichen rechtswidrigen Taten mehr begehen wird. Gleiches gilt, wenn das Gericht nach Beginn der Vollstreckung der Unterbringung in der Sicherungsverwahrung feststellt, dass die weitere Vollstreckung unverhältnismäßig wäre, weil dem Untergebrachten nicht spätestens bis zum Ablauf einer vom Gericht bestimmten Frist von höchstens sechs Monaten ausreichende Betreuung im Sinne des § 66c Absatz 1 Nummer 1 angeboten worden ist; eine solche Frist hat das Gericht, wenn keine ausreichende Betreuung angeboten wird, unter Angabe der anzubietenden Maßnahmen bei der Prüfung der Aussetzung der Vollstreckung festzusetzen. Mit der Aussetzung nach Satz 1 oder 2 tritt Führungsaufsicht ein.</P><P>(3) Sind zehn Jahre der Unterbringung in der Sicherungsverwahrung vollzogen worden, so erklärt das Gericht die Maßregel für erledigt, wenn nicht die Gefahr besteht, daß der Untergebrachte erhebliche Straftaten begehen wird, durch welche die Opfer seelisch oder körperlich schwer geschädigt werden. Mit der Entlassung aus dem Vollzug der Unterbringung tritt Führungsaufsicht ein.</P><P>(4) Ist die Höchstfrist abgelaufen, so wird der Untergebrachte entlassen. Die Maßregel ist damit erledigt. Mit der Entlassung aus dem Vollzug der Unterbringung tritt Führungsaufsicht ein.</P><P>(5) Das Gericht erklärt die Unterbringung in einer Entziehungsanstalt für erledigt, wenn die Voraussetzungen des § 64 Satz 2 nicht mehr vorliegen. Mit der Entlassung aus dem Vollzug der Unterbringung tritt Führungsaufsicht ein.</P><P>(6) Stellt das Gericht nach Beginn der Vollstreckung der Unterbringung in einem psychiatrischen Krankenhaus fest, dass die Voraussetzungen der Maßregel nicht mehr vorliegen oder die weitere Vollstreckung der Maßregel unverhältnismäßig wäre, so erklärt es sie für erledigt. Dauert die Unterbringung sechs Jahre, ist ihre Fortdauer in der Regel nicht mehr verhältnismäßig, wenn nicht die Gefahr besteht, dass der Untergebrachte infolge seines Zustandes erhebliche rechtswidrige Taten begehen wird, durch welche die Opfer seelisch oder körperlich schwer geschädigt werden oder in die Gefahr einer schweren körperlichen oder seelischen Schädigung gebracht werden. Sind zehn Jahre der Unterbringung vollzogen, gilt Absatz 3 Satz 1 entsprechend. Mit der Entlassung aus dem Vollzug der Unterbringung tritt Führungsaufsicht ein. Das Gericht ordnet den Nichteintritt der Führungsaufsicht an, wenn zu erwarten ist, dass der Betroffene auch ohne sie keine Straftaten mehr begehen wird.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 67d Abs. 6 Satz 1** (Unterbringung in einem psychiatrischen Krankenhaus; Erledigung, wenn die Voraussetzungen nicht mehr vorliegen oder die weitere Vollstreckung unverhältnismäßig wäre). The other subsections are out of scope: Abs. 1 (Höchstfrist), Abs. 2 (Aussetzung zur Bewährung), Abs. 3 (zehn Jahre Sicherungsverwahrung), Abs. 4 (Entlassung bei abgelaufener Höchstfrist), Abs. 5 (Entziehungsanstalt, § 64 Satz 2), Abs. 6 Satz 2 and 3 (Sechs-Jahres-Regel, Zehn-Jahres-Regel, Führungsaufsicht).

| Element (`tatbestand.elements[].id`) | Words of the slice | Lean field |
|---|---|---|
| `psych_vollstreckung_begonnen` (trigger) | „nach Beginn der Vollstreckung der Unterbringung in einem psychiatrischen Krankenhaus" | `psychBegun` |
| `gericht_stellt_fest` | „Stellt das Gericht … fest, dass" | `courtFinding` |
| `voraussetzungen_entfallen_oder_unverhaeltnismaessig` | „dass die Voraussetzungen der Maßregel nicht mehr vorliegen oder die weitere Vollstreckung der Maßregel unverhältnismäßig wäre" | `premisesGoneOrDisproportionate` |

The second and third element split the finding clause. The third element carries both statutory alternatives („nicht mehr vorliegen" and „unverhältnismäßig wäre") in one Boolean, and the seat questions in `seats/gericht.json` and `seats/untergebrachte_person.json` each ask about both alternatives.

All three elements are BOOL. The slice states no number in Abs. 6 Satz 1, so no integer kind is used.

## Verdict rule

- **`Holds`:** `psych_vollstreckung_begonnen`, `gericht_stellt_fest` and `voraussetzungen_entfallen_oder_unverhaeltnismaessig` all hold. The conditions of Abs. 6 Satz 1 are met.
- **`Negated`:** the trigger holds, but the court finding or the premise test fails.
- **`Silent`:** the trigger fails. The placement has not begun in a psychiatric hospital, so Abs. 6 Satz 1 is not engaged.

The legal consequence („so erklärt es sie für erledigt") is not an element. `Holds` already means that the consequence applies.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by `decide`).
- `boundary_witness`: the inputs `factsHolds` and `factsNoPremise` differ only in `voraussetzungen_entfallen_oder_unverhaeltnismaessig`; the verdict changes from `Holds` to `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_trigger` as general structural lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six fixtures. C1 is the Holds vector. C2, C3 and C4 each flip one element of it (C3 flips the trigger and yields Silent). C5 and C6 add further distinct vectors.

## Opposing Seats

Two seats map the same three core fields: `seats/gericht.json` (Vollstreckungsgericht) and `seats/untergebrachte_person.json` (untergebrachte Person).

## Scope Limits

Only the three elements of Abs. 6 Satz 1 are modelled. The sentence about the six-year presumption (Abs. 6 Satz 2) and the ten-year sentence (Abs. 6 Satz 3) are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
