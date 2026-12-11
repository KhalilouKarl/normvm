# SGB 3 § 56 — Berufsausbildungsbeihilfe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgb_3, § 56, 192081, 193195, d2b9c815c462ea1ef24326b859d502a39e916b0f76fe6072a680720c68043a1a) -->
```xml-slice
<Content><P>(1) Auszubildende haben Anspruch auf Berufsausbildungsbeihilfe während einer Berufsausbildung, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Berufsausbildung förderungsfähig ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">sie zum förderungsberechtigten Personenkreis gehören und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">ihnen die erforderlichen Mittel zur Deckung des Bedarfs für den Lebensunterhalt, die Fahrkosten und die sonstigen Aufwendungen (Gesamtbedarf) nicht anderweitig zur Verfügung stehen.</LA></DD></DL></P><P>(2) Auszubildende haben Anspruch auf Berufsausbildungsbeihilfe während einer berufsvorbereitenden Bildungsmaßnahme nach § 51. Teilnehmende an einer Vorphase nach § 74 Absatz 1 Satz 2 haben Anspruch auf Berufsausbildungsbeihilfe wie Auszubildende in einer berufsvorbereitenden Bildungsmaßnahme. Ausländerinnen und Ausländer, die eine Aufenthaltsgestattung nach dem Asylgesetz besitzen, sind in den Fällen der Sätze 1 und 2 nicht zum Bezug von Berufsausbildungsbeihilfe berechtigt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 56 Abs. 1** (Anspruch der Auszubildenden auf Berufsausbildungsbeihilfe während einer Berufsausbildung, wenn die drei Nummern erfüllt sind). Out of scope: **§ 56 Abs. 2** (berufsvorbereitende Bildungsmaßnahme nach § 51, Teilnehmende an einer Vorphase nach § 74 Absatz 1 Satz 2, Ausländerinnen und Ausländer mit Aufenthaltsgestattung). The legal consequence („Anspruch … auf Berufsausbildungsbeihilfe“) is not an element; `Holds` means that the consequence applies. The subject „Auszubildende“ is a presupposition and is not an element.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `waehrend_berufsausbildung` | „während einer Berufsausbildung“ | BOOL | `trigger` |
| `berufsausbildung_foerderungsfaehig` | „die Berufsausbildung förderungsfähig ist“ (Nr. 1) | BOOL | condition in `holds` |
| `foerderungsberechtigter_personenkreis` | „sie zum förderungsberechtigten Personenkreis gehören“ (Nr. 2) | BOOL | condition in `holds` |
| `bedarf_nicht_anderweitig_gedeckt` | „ihnen die erforderlichen Mittel zur Deckung des Bedarfs für den Lebensunterhalt, die Fahrkosten und die sonstigen Aufwendungen (Gesamtbedarf) nicht anderweitig zur Verfügung stehen“ (Nr. 3) | BOOL | condition in `holds` |

The slice states no number in Abs. 1, so no integer element is used. The Boolean `bedarf_nicht_anderweitig_gedeckt` is true when the means are not otherwise available, as the Nr. 3 wording requires. The list of cost types (Lebensunterhalt, Fahrkosten, sonstige Aufwendungen) is part of that one fact and is not split into separate elements.

## Verdict rule

- **`Silent`:** `waehrend_berufsausbildung` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and all three Nummern (`berufsausbildung_foerderungsfaehig`, `foerderungsberechtigter_personenkreis`, `bedarf_nicht_anderweitig_gedeckt`) are true.
- **`Negated`:** the trigger is true, but at least one of the three Nummern is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: one Holds, one Silent with all elements false, one Negated with several failures, one Silent by trigger flip, and one isolated flip for each of the three Nummern from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `berufsausbildung_foerderungsfaehig` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/behoerde.json` (bewilligende Stelle) and `seats/auszubildende.json` (Auszubildende Person) map the same four core fields. The trigger question on each seat names the statutory words „während einer Berufsausbildung“. The Nr. 3 question names every cost alternative of the statute: Lebensunterhalt, Fahrkosten and sonstige Aufwendungen.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
