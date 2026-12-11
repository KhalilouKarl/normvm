# BGB § 280 — Schadensersatz wegen Pflichtverletzung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 280, 288591, 289141, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Verletzt der Schuldner eine Pflicht aus dem Schuldverhältnis, so kann der Gläubiger Ersatz des hierdurch entstehenden Schadens verlangen. Dies gilt nicht, wenn der Schuldner die Pflichtverletzung nicht zu vertreten hat.</P><P>(2) Schadensersatz wegen Verzögerung der Leistung kann der Gläubiger nur unter der zusätzlichen Voraussetzung des § 286 verlangen.</P><P>(3) Schadensersatz statt der Leistung kann der Gläubiger nur unter den zusätzlichen Voraussetzungen des § 281, des § 282 oder des § 283 verlangen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 280 Abs. 1** (Satz 1 and Satz 2). Abs. 2 (Verzögerung, § 286) and Abs. 3 (Schadensersatz statt der Leistung, §§ 281–283) are out of scope for this cluster.

| Element | Statutory words in the slice | Kind |
|---|---|---|
| `pflicht_verletzt` (trigger) | „Verletzt der Schuldner eine Pflicht aus dem Schuldverhältnis" | BOOL |
| `schaden_entstanden` | „Ersatz des hierdurch entstehenden Schadens" | BOOL |
| `nicht_zu_vertreten` | „Dies gilt nicht, wenn der Schuldner die Pflichtverletzung nicht zu vertreten hat." | BOOL |

The slice states no numbers in Abs. 1, so no integer elements are modelled.

## Verdict rule

- `trigger` = `pflicht_verletzt`. If false, the verdict is `Silent`.
- `holds` = `pflicht_verletzt` AND `schaden_entstanden` AND NOT `nicht_zu_vertreten`.
- `Holds`: breach and damage are present and the exception of Satz 2 does not apply.
- `Negated`: a breach is present but the damage element fails, or the exception of Satz 2 applies.
- `Silent`: no breach is present, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsClaim` and `factsExempt` differ only in `nicht_zu_vertreten`; the verdict flips from `Holds` to `Negated`.
- `holds_requires_each_element` and `silent_requires_no_breach` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

`seats/glaeubiger.json` (creditor) and `seats/schuldner.json` (debtor) map the same three core fields under their own terminology. `tests/mirror_cases.json` holds seven fixtures covering Holds, Negated, Silent and each single-element boundary.

## Scope limits

- Only Abs. 1 is modelled. Abs. 2 and Abs. 3 are not part of the verdict.
- The meaning of „zu vertreten" (§§ 276–278) and of „Schaden" is not defined in this cluster. Each is taken as a Boolean input.
- The scope of the Schuldverhältnis is not defined here. It is taken as a Boolean input in `pflicht_verletzt`.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
