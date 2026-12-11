# SGB 3 § 95 — Anspruch

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgb_3, § 95, 279994, 280762, d2b9c815c462ea1ef24326b859d502a39e916b0f76fe6072a680720c68043a1a) -->
```xml-slice
<Content><P>Arbeitnehmerinnen und Arbeitnehmer haben Anspruch auf Kurzarbeitergeld, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">ein erheblicher Arbeitsausfall mit Entgeltausfall vorliegt,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die betrieblichen Voraussetzungen erfüllt sind,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die persönlichen Voraussetzungen erfüllt sind und</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">der Arbeitsausfall der Agentur für Arbeit angezeigt worden ist.</LA></DD></DL>Arbeitnehmerinnen und Arbeitnehmer in Betrieben nach § 101 Absatz 1 Nummer 1 haben in der Schlechtwetterzeit Anspruch auf Kurzarbeitergeld in Form des Saison-Kurzarbeitergeldes.</P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 95 Satz 1** (erster Satz des Absatzes ohne Nummerierung: Anspruch auf Kurzarbeitergeld, wenn die vier Voraussetzungen der Nummern 1 bis 4 vorliegen). The second sentence of § 95 (Saison-Kurzarbeitergeld in der Schlechtwetterzeit für Betriebe nach § 101 Absatz 1 Nummer 1) is out of scope and not modelled.

| Element id | Words of the slice (Satz 1) | Kind | Role |
|---|---|---|---|
| `erheblicher_arbeitsausfall` | „ein erheblicher Arbeitsausfall mit Entgeltausfall vorliegt,“ (Nr. 1) | BOOL | `trigger` |
| `betriebliche_voraussetzungen` | „die betrieblichen Voraussetzungen erfüllt sind,“ (Nr. 2) | BOOL | condition in `holds` |
| `persoenliche_voraussetzungen` | „die persönlichen Voraussetzungen erfüllt sind und“ (Nr. 3) | BOOL | condition in `holds` |
| `arbeitsausfall_angezeigt` | „der Arbeitsausfall der Agentur für Arbeit angezeigt worden ist.“ (Nr. 4) | BOOL | condition in `holds` |

The consequence („haben Anspruch auf Kurzarbeitergeld“) is not an element; `Holds` means that the consequence applies. The subject („Arbeitnehmerinnen und Arbeitnehmer“) is a presupposition and is not an element. The slice states no number in Satz 1, so no integer element is used. The conditions of Nr. 2 and Nr. 3 refer to requirements that the slice does not spell out; they are modelled as Boolean facts only and are not defined here.

## Verdict rule

- **`Silent`:** `erheblicher_arbeitsausfall` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `betriebliche_voraussetzungen`, `persoenliche_voraussetzungen` and `arbeitsausfall_angezeigt` are all true.
- **`Negated`:** the trigger is true, but at least one of the three conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: one Holds, two Negated base cases, one Silent base case, and one isolated flip per element from the Holds vector (the trigger flip gives Silent, the three condition flips give Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `arbeitsausfall_angezeigt` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/arbeitnehmer.json` (Antragsteller) and `seats/agentur_fuer_arbeit.json` (entscheidende Stelle) map the same four core fields. The slice names no alternatives within any of the four elements, so each seat question asks about the element as written.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
