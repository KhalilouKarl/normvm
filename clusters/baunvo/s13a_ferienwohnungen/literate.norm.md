# BauNVO § 13a — Ferienwohnungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 13a, 42841, 43941, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>Räume oder Gebäude, die einem ständig wechselnden Kreis von Gästen gegen Entgelt vorübergehend zur Unterkunft zur Verfügung gestellt werden und die zur Begründung einer eigenen Häuslichkeit geeignet und bestimmt sind (Ferienwohnungen), gehören unbeschadet des § 10 in der Regel zu den nicht störenden Gewerbebetrieben nach § 2 Absatz 3 Nummer 4 und § 4 Absatz 3 Nummer 2 oder zu den Gewerbebetrieben nach § 4a Absatz 2 Nummer 3, § 5 Absatz 2 Nummer 6, § 5a Absatz 2 Nummer 7, § 6 Absatz 2 Nummer 4, § 6a Absatz 2 Nummer 4 und § 7 Absatz 2 Nummer 3. Abweichend von Satz 1 können Räume nach Satz 1 in den übrigen Fällen insbesondere bei einer baulich untergeordneten Bedeutung gegenüber der in dem Gebäude vorherrschenden Hauptnutzung zu den Betrieben des Beherbergungsgewerbes nach § 4 Absatz 3 Nummer 1, § 4a Absatz 2 Nummer 2, § 5 Absatz 2 Nummer 5, § 5a Absatz 2 Nummer 6, § 6 Absatz 2 Nummer 3, § 6a Absatz 2 Nummer 3 und § 7 Absatz 2 Nummer 2 oder zu den kleinen Betrieben des Beherbergungsgewerbes nach § 3 Absatz 3 Nummer 1 gehören.</P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 13a Satz 1** (the first sentence of the pinned unnumbered paragraph, which defines Ferienwohnungen and states their presumptive classification). Out of scope: § 13a Satz 2 (the Abweichung for „übrigen Fälle“ and the Beherbergungsgewerbe classification with „baulich untergeordneter Bedeutung“), the list of Gewerbebetriebe cross-references, and the reference to § 10. The legal consequence of Satz 1 (Räume gehören in der Regel zu den nicht störenden Gewerbebetrieben nach den genannten Vorschriften) is not an element; `Holds` means that the consequence applies, as a presumption („in der Regel“).

| Element id | Words of the slice (Satz 1) | Kind | Role |
|---|---|---|---|
| `wechselnder_gaestekreis` | „Räume oder Gebäude, die einem ständig wechselnden Kreis von Gästen … zur Unterkunft zur Verfügung gestellt werden“ | BOOL | `trigger` and condition in `holds` |
| `entgeltlich_voruebergehend` | „gegen Entgelt vorübergehend zur Unterkunft zur Verfügung gestellt werden“ | BOOL | condition in `holds` |
| `eigene_haeuslichkeit` | „die zur Begründung einer eigenen Häuslichkeit geeignet und bestimmt sind“ | BOOL | condition in `holds` |

The slice states no number in Satz 1, so no integer element is used. The three elements are the three separately stated conditions of the definition. The statutory phrase „zur Unterkunft zur Verfügung gestellt werden“ is part of the first two elements and is not repeated as its own element. The parenthetical „(Ferienwohnungen)“ is the defined term and is not an element.

## Verdict rule

- **`Silent`:** `wechselnder_gaestekreis` is false. The definition is not engaged.
- **`Holds`:** the trigger is true, and `entgeltlich_voruebergehend` and `eigene_haeuslichkeit` are both true.
- **`Negated`:** the trigger is true, but at least one of the two further conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six distinct input vectors: one Holds, three Negated or Silent cases covering each element's isolated flip from the Holds vector (trigger → Silent, the two others → Negated), and two further Negated and Silent cases.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `entgeltlich_voruebergehend` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/bauaufsicht.json` (Bauaufsichtsbehörde, prüfende Stelle) and `seats/betreiber.json` (Person, die die Räume zur Verfügung stellt) map the same three core fields. The guest-circle question names „ständig wechselnden Kreis von Gästen“. The payment and temporariness question names both „gegen Entgelt“ and „vorübergehend“. The household question names both „geeignet“ and „bestimmt“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
