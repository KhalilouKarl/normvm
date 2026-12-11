# PBefG § 20 — Einstweilige Erlaubnis

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(pbefg, § 20, 78946, 80586, 636db1c2f81182fcb2b08ef55e5891b6c761dd021b7f1bd2f06d3841fef75a71) -->
```xml-slice
<Content><P>(1) Wenn eine sofortige Einrichtung, Erweiterung oder wesentliche Änderung eines Straßenbahn-, Obusverkehrs oder Linienverkehrs mit Kraftfahrzeugen im öffentlichen Verkehrsinteresse liegt, kann die Genehmigungsbehörde, in deren Bezirk der Verkehr betrieben werden soll, dem Antragsteller eine widerrufliche einstweilige Erlaubnis erteilen; die Voraussetzungen des § 13 Abs. 1 oder Absatz 1a müssen vorliegen. Die Erteilung ist auch den in § 14 Abs. 1 Nr. 1 genannten Unternehmern bekanntzugeben.</P><P>(2) Die einstweilige Erlaubnis muss enthalten <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">den Hinweis auf diese Vorschrift mit einem Zusatz, dass die einstweilige Erlaubnis einen Anspruch auf Erteilung einer Genehmigung nicht begründet,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Name, Wohn- und Betriebssitz des Unternehmers,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Geltungsdauer,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">etwaige Bedingungen und Auflagen,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Linienführung oder beim Linienbedarfsverkehr das Gebiet, in dem der Verkehr betrieben wird.</LA></DD></DL></P><P>(3) Die einstweilige Erlaubnis erlischt nach sechs Monaten, soweit sie nicht vorher widerrufen wird. In den Fällen des Artikels 5 Absatz 5 der Verordnung (EG) Nr. 1370/2007 kann die einstweilige Erlaubnis auf bis zu zwei Jahre befristet werden. Sie begründet keinen Anspruch auf Erteilung einer Genehmigung. § 15 Abs. 3 und 5 gilt entsprechend.</P><P>(4) § 17 Abs. 3, 4 und 5 gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 20 Abs. 1 Satz 1** (widerrufliche einstweilige Erlaubnis durch die Genehmigungsbehörde). The other parts are out of scope: § 20 Abs. 1 Satz 2 (Bekanntgabe an die Unternehmer nach § 14 Abs. 1 Nr. 1), Abs. 2 (Mindestinhalt der Erlaubnis), Abs. 3 (Erlöschen nach sechs Monaten, Befristung, fehlender Anspruch auf Genehmigung) and Abs. 4 (Verweis auf § 17 Abs. 3 bis 5). The legal consequence of Satz 1 (die Genehmigungsbehörde „kann … erteilen“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1 Satz 1) | Kind | Role |
|---|---|---|---|
| `verkehrsinteresse_sofortig` | „Wenn eine sofortige Einrichtung, Erweiterung oder wesentliche Änderung eines Straßenbahn-, Obusverkehrs oder Linienverkehrs mit Kraftfahrzeugen im öffentlichen Verkehrsinteresse liegt“ | BOOL | `trigger` |
| `genehmigungsbehoerde_im_bezirk` | „die Genehmigungsbehörde, in deren Bezirk der Verkehr betrieben werden soll“ | BOOL | condition in `holds` |
| `voraussetzungen_13_erfuellt` | „die Voraussetzungen des § 13 Abs. 1 oder Absatz 1a müssen vorliegen“ | BOOL | condition in `holds` |

The slice states no number in Abs. 1 Satz 1, so no integer element is used. The alternatives „Abs. 1 oder Absatz 1a“ of § 13 are modelled as one Boolean element (`voraussetzungen_13_erfuellt`), which is true when the requirements of either alternative are met. The alternatives of the trigger (Einrichtung, Erweiterung, wesentliche Änderung; Straßenbahn-, Obusverkehr, Linienverkehr mit Kraftfahrzeugen) are kept inside the single trigger element as one statutory fact.

## Verdict rule

- **`Silent`:** `verkehrsinteresse_sofortig` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `genehmigungsbehoerde_im_bezirk` and `voraussetzungen_13_erfuellt` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Negated, two Silent (one with the trigger absent and the others false), and one isolated flip per element from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `voraussetzungen_13_erfuellt` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/genehmigungsbehoerde.json` (Genehmigungsbehörde, erteilende Stelle) and `seats/antragsteller.json` (Antragsteller, Unternehmer) map the same three core fields. The trigger question on each seat names every alternative of the trigger: Einrichtung, Erweiterung and wesentliche Änderung, Straßenbahn-, Obusverkehr and Linienverkehr mit Kraftfahrzeugen, and the „sofortig“ and „öffentliches Verkehrsinteresse“ conditions. The § 13 question names both „Abs. 1“ and „Abs. 1a“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
