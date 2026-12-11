# ArbGG § 69 — Urteil

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(arbgg, § 69, 126851, 128304, 50e6cb2e74891b81469a2c2cb370d1ac5eda662313436f10939fba74425c21a8) -->
```xml-slice
<Content><P>(1) Das Urteil nebst Tatbestand und Entscheidungsgründen ist von sämtlichen Mitgliedern der Kammer zu unterschreiben. § 60 Abs. 1 bis 3 und Abs. 4 Satz 2 bis 4 ist entsprechend mit der Maßgabe anzuwenden, dass die Frist nach Absatz 4 Satz 3 vier Wochen beträgt und im Falle des Absatzes 4 Satz 4 Tatbestand und Entscheidungsgründe von sämtlichen Mitgliedern der Kammer zu unterschreiben sind.</P><P>(2) Im Urteil kann von der Darstellung des Tatbestandes und, soweit das Berufungsgericht den Gründen der angefochtenen Entscheidung folgt und dies in seinem Urteil feststellt, auch von der Darstellung der Entscheidungsgründe abgesehen werden.</P><P>(3) Ist gegen das Urteil die Revision statthaft, so soll der Tatbestand eine gedrängte Darstellung des Sach- und Streitstandes auf der Grundlage der mündlichen Vorträge der Parteien enthalten. Eine Bezugnahme auf das angefochtene Urteil sowie auf Schriftsätze, Protokolle und andere Unterlagen ist zulässig, soweit hierdurch die Beurteilung des Parteivorbringens durch das Revisionsgericht nicht wesentlich erschwert wird.</P><P>(4) § 540 Abs. 1 der Zivilprozessordnung findet keine Anwendung. § 313a Abs. 1 Satz 2 der Zivilprozessordnung findet mit der Maßgabe entsprechende Anwendung, dass es keiner Entscheidungsgründe bedarf, wenn die Parteien auf sie verzichtet haben; im Übrigen sind die §§ 313a und 313b der Zivilprozessordnung entsprechend anwendbar.</P></Content>
```

## Modelled subsection

This cluster models **§ 69 Abs. 2 Satz 1, second half** (the clause on omitting the Entscheidungsgründe), i.e. the words "soweit das Berufungsgericht den Gründen der angefochtenen Entscheidung folgt und dies in seinem Urteil feststellt, auch von der Darstellung der Entscheidungsgründe abgesehen werden". Out of scope: § 69 Abs. 1 (signing by the chamber), the unconditional first half of Abs. 2 (omitting the Tatbestand), Abs. 3 (Tatbestand in case of Revision) and Abs. 4 (§ 540 ZPO, § 313a ZPO, waiver by the parties).

## Tatbestand → elements

| Element id | Kind | Statutory words (verbatim fragment of the slice) | Role |
|---|---|---|---|
| `appellate_court_judgment` | BOOL | "das Berufungsgericht" / "in seinem Urteil" | trigger (E1) |
| `follows_appealed_reasons` | BOOL | "den Gründen der angefochtenen Entscheidung folgt" | condition (E2) |
| `stated_in_judgment` | BOOL | "dies in seinem Urteil feststellt" | condition (E3) |

- `appellate_court_judgment` (E1) is the judgment of the court named in the clause ("das Berufungsgericht"). If false, the clause is not engaged: verdict **Silent**.
- `follows_appealed_reasons` (E2) is the condition "soweit das Berufungsgericht den Gründen der angefochtenen Entscheidung folgt".
- `stated_in_judgment` (E3) is the condition "und dies in seinem Urteil feststellt".

The model has no integer elements: the subsection states no number.

## Verdict rule

- **`Silent`:** E1 fails. The clause is not engaged.
- **`Holds`:** E1, E2 and E3 all hold. The omission of the Entscheidungsgründe is permitted under the clause.
- **`Negated`:** E1 holds and at least one of E2, E3 fails.

Implemented as `trigger = appellate_court_judgment` and `holds = all[appellate_court_judgment, follows_appealed_reasons, stated_in_judgment]`. The `Holds` verdict states the clause's condition is met; it is not a statement about any particular judgment.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: not an appellate judgment (`Silent`).
- `negated_witness`: appellate judgment, reasons followed, not stated in the judgment (`Negated`).
- `holds_witness`: all three elements (`Holds`).
- `boundary_witness`: flipping only E3 between the Negated and the Holds vector.
- `holds_requires_all_elements` and `silent_requires_not_appellate` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json`: seven fixtures, covering Holds, Negated, Silent, and an isolated flip of each element from the Holds vector (E1 flip gives Silent, E2 and E3 flips give Negated).

## Scope limits

- The model covers only the second clause of Abs. 2 Satz 1. The first clause (omitting the Tatbestand) is not modelled; "im Urteil" in that clause is not tested here.
- "soweit" (partial following of the appealed reasons) is reduced to a single Boolean E2. The model does not measure how far the following extends.
- E1 reads "das Berufungsgericht" as the court whose judgment is under review. The slice names that court but does not define the procedural step that makes a judgment an appellate judgment; that reading comes from the surrounding ArbGG structure, which is not part of this slice.
- Seat questions map each element to one statutory alternative; no alternatives are dropped.

## Streitstand

No recognized split was recorded for this subsection. `registers/forks.json` was not edited.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
