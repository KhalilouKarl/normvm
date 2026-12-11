# BGB § 249 — Art und Umfang des Schadensersatzes (Formal Specification)

Formal specification of `BGB § 249 Abs. 2 Satz 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides two elements of the subsection: whether damages are owed, and whether they rest on injury to a person or damage to a thing. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition on the second element.

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 249, 262209, 262761, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Wer zum Schadensersatz verpflichtet ist, hat den Zustand herzustellen, der bestehen würde, wenn der zum Ersatz verpflichtende Umstand nicht eingetreten wäre.</P><P>(2) Ist wegen Verletzung einer Person oder wegen Beschädigung einer Sache Schadensersatz zu leisten, so kann der Gläubiger statt der Herstellung den dazu erforderlichen Geldbetrag verlangen. Bei der Beschädigung einer Sache schließt der nach Satz 1 erforderliche Geldbetrag die Umsatzsteuer nur mit ein, wenn und soweit sie tatsächlich angefallen ist.</P></Content>
```

## Modelled subsection and scope

Modelled: § 249 Abs. 2 Satz 1, the option to demand the monetary amount required for restoration instead of restoration itself, where damages are owed because of injury to a person or damage to a thing.

Out of scope: § 249 Abs. 1 (the restoration obligation as such), § 249 Abs. 2 Satz 2 (the treatment of Umsatzsteuer on damage to a thing), and the creditor's act of making the demand. The subsection states no numeric threshold, so the cluster uses only BOOL elements.

## Tatbestand → elements

| Element id | Kind | Words of the slice | Meaning |
|---|---|---|---|
| `damages_owed` (trigger) | BOOL | "Schadensersatz zu leisten" | Damages are owed. Without this condition the subsection is not engaged. |
| `injury_or_property_damage` | BOOL | "wegen Verletzung einer Person oder wegen Beschädigung einer Sache" | The damages result from injury to a person or from damage to a thing. |

## Verdict rule

- **`Holds`:** `damages_owed` and `injury_or_property_damage` both hold. The monetary option of Abs. 2 Satz 1 applies.
- **`Negated`:** `damages_owed` holds but `injury_or_property_damage` does not.
- **`Silent`:** `damages_owed` does not hold. § 249 Abs. 2 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the two inputs differ only in `injury_or_property_damage`, and the verdict moves from `Negated` to `Holds`.
- `holds_requires_all_elements`: a general lemma that `Holds` forces both elements.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six fixtures covering Holds, Negated and Silent, including the boundary on the second element.

## Opposing seats

`seats/glaeubiger.json` (injured party as creditor) and `seats/schuldner.json` (party obliged to pay damages) project onto the same two core fields, `damages_owed` and `injury_or_property_damage`.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
