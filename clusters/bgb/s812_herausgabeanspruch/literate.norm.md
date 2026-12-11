# BGB § 812 — Herausgabeanspruch

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 812, 1307996, 1308498, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Wer durch die Leistung eines anderen oder in sonstiger Weise auf dessen Kosten etwas ohne rechtlichen Grund erlangt, ist ihm zur Herausgabe verpflichtet. Diese Verpflichtung besteht auch dann, wenn der rechtliche Grund später wegfällt oder der mit einer Leistung nach dem Inhalt des Rechtsgeschäfts bezweckte Erfolg nicht eintritt.</P><P>(2) Als Leistung gilt auch die durch Vertrag erfolgte Anerkennung des Bestehens oder des Nichtbestehens eines Schuldverhältnisses.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 812 Abs. 1 Satz 1** (Wer ... ohne rechtlichen Grund erlangt, ist ihm zur Herausgabe verpflichtet). Out of scope: § 812 Abs. 1 Satz 2 (Fortfall des rechtlichen Grundes, Nichteintritt des bezweckten Erfolgs) and § 812 Abs. 2 (Anerkennung als Leistung). The Rechtsfolge ("ist ihm zur Herausgabe verpflichtet") is not an input; `Holds` means that it applies.

| Element | Slice words (Abs. 1 Satz 1) | Kind | Role |
|---|---|---|---|
| `etwas_erlangt` (E1) | "Wer ... etwas ... erlangt" | BOOL | trigger |
| `auf_kosten_des_anderen` (E2) | "durch die Leistung eines anderen oder in sonstiger Weise auf dessen Kosten" | BOOL | holds |
| `ohne_rechtlichen_grund` (E3) | "ohne rechtlichen Grund" | BOOL | holds |

The slice states no number in Abs. 1 Satz 1, so no integer element is used. E2 covers both statutory alternatives ("durch die Leistung eines anderen" and "in sonstiger Weise"), and the seat questions cover both.

## Verdict rule

- **`Silent`:** E1 fails (nothing is obtained). `trigger` is false.
- **`Holds`:** E1, E2 and E3 all hold.
- **`Negated`:** E1 holds and at least one of E2 or E3 fails.

## Witnesses

`core.lean`: `silent_witness`, `negated_witness` and `holds_witness` (decided). `boundary_witness` flips only E3 (`ohne_rechtlichen_grund`) from true to false, moving the verdict from `Holds` to `Negated`. `holds_requires_all_elements` and `silent_requires_no_trigger` are the structural theorems.

`export.lean`: `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (Kläger, Anspruchsteller) and `seats/beklagter.json` (Beklagter, Anspruchsgegner). Both map the same three core fields.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
