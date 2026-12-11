# JGG § 27 — Voraussetzungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(jgg, § 27, 94758, 95196, 5049ffa276569e6e739d22458f55635219f467c2c1d84c2f1c70d6ed332eac85) -->
```xml-slice
<Content><P>Kann nach Erschöpfung der Ermittlungsmöglichkeiten nicht mit Sicherheit beurteilt werden, ob in der Straftat eines Jugendlichen schädliche Neigungen von einem Umfang hervorgetreten sind, daß eine Jugendstrafe erforderlich ist, so kann der Richter die Schuld des Jugendlichen feststellen, die Entscheidung über die Verhängung der Jugendstrafe aber für eine von ihm zu bestimmende Bewährungszeit aussetzen.</P></Content>
```

## Tatbestand → elements

Modelled: the pinned slice of § 27 JGG (one sentence, no Absatz number in the slice). Nothing outside the pinned slice is modelled. The legal consequence in the slice („so kann der Richter die Schuld des Jugendlichen feststellen, die Entscheidung über die Verhängung der Jugendstrafe aber für eine von ihm zu bestimmende Bewährungszeit aussetzen“) is not an element; `Holds` means that the conditions of the slice are met and the consequence may apply. The Richter's discretion under „kann“ is not modelled.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `jugendlicher_straftat` | „in der Straftat eines Jugendlichen“ | BOOL | `trigger` |
| `ermittlungen_erschoepft` | „Kann nach Erschöpfung der Ermittlungsmöglichkeiten“ | BOOL | condition in `holds` |
| `schaedliche_neigungen_unsicher` | „nicht mit Sicherheit beurteilt werden, ob in der Straftat eines Jugendlichen schädliche Neigungen von einem Umfang hervorgetreten sind, daß eine Jugendstrafe erforderlich ist“ | BOOL | condition in `holds` |

The slice states no number, so no integer element is used. The Bewährungszeit („für eine von ihm zu bestimmende Bewährungszeit“) is part of the consequence and is not modelled.

## Verdict rule

- **`Silent`:** `jugendlicher_straftat` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `ermittlungen_erschoepft` is true and `schaedliche_neigungen_unsicher` is true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, three Negated (one with both conditions false, and one isolated flip of each condition from the Holds vector), and two Silent (no juvenile offence, with the conditions all false or all true).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `ermittlungen_erschoepft` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/gericht.json` (Richter, Entscheidung über die Jugendstrafe) and `seats/beschuldigter_jugendlicher.json` (beschuldigter Jugendlicher) map the same three core fields. The trigger question names the one alternative of the slice („Straftat eines Jugendlichen“). The uncertainty question names both parts of the element: „schädliche Neigungen“ and the degree „von einem Umfang … daß eine Jugendstrafe erforderlich ist“.

## Scope limits

- The verdict is a condition test over the slice only. It does not decide whether a Jugendstrafe is in fact required, nor which Bewährungszeit applies.
- The Richter's discretion („kann“) and the consequence are not modelled.
- Other provisions of JGG, including the procedural rules on Ermittlungen, are out of scope.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
