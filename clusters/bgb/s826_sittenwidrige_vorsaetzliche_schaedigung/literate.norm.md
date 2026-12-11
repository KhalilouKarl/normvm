# BGB § 826 — Sittenwidrige vorsätzliche Schädigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 826, 1318740, 1318919, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>Wer in einer gegen die guten Sitten verstoßenden Weise einem anderen vorsätzlich Schaden zufügt, ist dem anderen zum Ersatz des Schadens verpflichtet.</P></Content>
```

## Tatbestand → elements

The provision is a single unnumbered sentence, so the whole of § 826 is modelled. No subsection exists that is out of scope.

| Element | Words of the slice | Kind | Lean argument |
|---|---|---|---|
| E1 `contrary_good_morals` | "in einer gegen die guten Sitten verstoßenden Weise" | BOOL | `contraryGoodMorals` |
| E2 `intentional` | "vorsätzlich" | BOOL | `intentional` |
| E3 `damage_to_other` | "einem anderen Schaden zufügt" | BOOL | `damageToOther` |

The consequence "ist dem anderen zum Ersatz des Schadens verpflichtet" is not an input. The `Holds` verdict already means that the consequence applies.

The elements are conditions only. No integer element is used, because the slice states no number.

## Verdict rule

- **trigger:** `damage_to_other` (E3). If it is false, the verdict is `Silent`.
- **holds:** `all` of E1, E2 and E3.
- **`Holds`:** E3 is true and E1 and E2 are true.
- **`Negated`:** E3 is true and at least one of E1 or E2 is false.
- **`Silent`:** E3 is false.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: two cases that differ only in E2 (`intentional`). With E2 false the verdict is `Negated`; with E2 true it is `Holds`.
- `holds_requires_all_elements` and `silent_requires_no_damage` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures, covering `Holds`, `Negated` and `Silent`, and a flip of each element.

## Opposing seats

Two seats project onto the same record: `seats/klaeger.json` (injured person, claimant) and `seats/beklagter.json` (acting person, defendant). Both map exactly the three core fields `contrary_good_morals`, `intentional` and `damage_to_other`.

## Scope limits

- Only the three conditions of the sentence are modelled. The content of "gute Sitten", the meaning of "Schaden" and causation are not decided. Each is taken as a Boolean input.
- The amount of damage and any further consequence are not part of this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
