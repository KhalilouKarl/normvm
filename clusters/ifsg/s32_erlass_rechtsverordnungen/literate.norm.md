# IfSG § 32 — Erlass von Rechtsverordnungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 32, 266551, 267407, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>Die Landesregierungen werden ermächtigt, unter den Voraussetzungen, die für Maßnahmen nach den §§ 28 bis 28b und 29 bis 31 maßgebend sind, auch durch Rechtsverordnungen entsprechende Gebote und Verbote zur Bekämpfung übertragbarer Krankheiten zu erlassen. Die Landesregierungen können die Ermächtigung durch Rechtsverordnung auf andere Stellen übertragen. Die Grundrechte der körperlichen Unversehrtheit (Artikel 2 Absatz 2 Satz 1 des Grundgesetzes), der Freiheit der Person (Artikel 2 Absatz 2 Satz 2 des Grundgesetzes), der Freizügigkeit (Artikel 11 Absatz 1 des Grundgesetzes), der Versammlungsfreiheit (Artikel 8 des Grundgesetzes), der Unverletzlichkeit der Wohnung (Artikel 13 Absatz 1 des Grundgesetzes) und des Brief- und Postgeheimnisses (Artikel 10 des Grundgesetzes) können insoweit eingeschränkt werden.</P></Content>
```

## Modelled subsection

The pinned slice has no Absatz marker. The modelled rule is the first sentence of the slice: the authorization of the Landesregierungen to issue Rechtsverordnungen with Gebote und Verbote zur Bekämpfung übertragbarer Krankheiten. The second sentence (Übertragung der Ermächtigung auf andere Stellen) and the third sentence (Einschränkbarkeit der genannten Grundrechte) are out of scope and are not modelled.

## Tatbestand → elements

| Element id | Kind | Words of the slice |
|---|---|---|
| `gebote_verbote` (trigger) | BOOL | "entsprechende Gebote und Verbote zur Bekämpfung übertragbarer Krankheiten" |
| `landesregierung_erlaesst` | BOOL | "Die Landesregierungen werden ermächtigt … zu erlassen" |
| `voraussetzungen_28_bis_31` | BOOL | "unter den Voraussetzungen, die für Maßnahmen nach den §§ 28 bis 28b und 29 bis 31 maßgebend sind" |

The slice states no numeric threshold for this sentence, so all elements are BOOL. No integer element is used.

## Verdict rule

- **Silent:** `gebote_verbote` is false. The authorization is not engaged.
- **Holds:** `gebote_verbote`, `landesregierung_erlaesst` and `voraussetzungen_28_bis_31` are all true.
- **Negated:** `gebote_verbote` is true and at least one of the other two elements is false.

The kernel and `export.lean` implement the same rule. `holds` is the combination the sentence requires (all three conditions), and `trigger` is `gebote_verbote`.

## Witnesses

`core.lean`:
- `silent_witness`, `negated_witness`, `holds_witness`.
- `boundary_witness`: the Negated input and the Holds input differ only in `voraussetzungen_28_bis_31`, and that one flip changes the verdict from Negated to Holds.
- `holds_requires_all_elements` and `silent_requires_no_gebot` as structural theorems.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Scope limits and open points

- Only the first sentence of the slice is modelled. Delegation under sentence 2 is not modelled, so an ordinance issued by another body is not covered by `landesregierung_erlaesst`.
- Which measures are "maßgebend" under §§ 28 bis 28b and 29 bis 31 is not decided here. `voraussetzungen_28_bis_31` takes it as a Boolean input.
- The reading of "entsprechende Gebote und Verbote" as the trigger is an interpretive choice of this cluster.
- Streitstand entries were not recorded in `registers/forks.json`, since none was checked for this sentence.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
