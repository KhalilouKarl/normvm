# EnWG 2005 § 18 — Allgemeine Anschlusspflicht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(enwg_2005, § 18, 512703, 516379, 4131a44c8c841975adf5da6695f3b32e43ebb327c55b78a71d55916c71695612) -->
```xml-slice
<Content><P>(1) Abweichend von § 17 haben Betreiber von Energieversorgungsnetzen für Gemeindegebiete, in denen sie Energieversorgungsnetze der allgemeinen Versorgung von Letztverbrauchern betreiben, allgemeine Bedingungen für den Netzanschluss von Letztverbrauchern in Niederspannung oder Niederdruck und für die Anschlussnutzung durch Letztverbraucher zu veröffentlichen sowie zu diesen Bedingungen jedermann an ihr Energieversorgungsnetz anzuschließen und die Nutzung des Anschlusses zur Entnahme von Energie zu gestatten. Diese Pflichten bestehen nicht, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>der Anschluss oder die Anschlussnutzung für den Betreiber des Energieversorgungsnetzes aus wirtschaftlichen Gründen nicht zumutbar ist oder</LA></DD><DT>2.</DT><DD Font="normal"><LA>ab dem 21. Dezember 2018 der Anschluss an ein L-Gasversorgungsnetz beantragt wird und der Betreiber des L-Gasversorgungsnetzes nachweist, dass der beantragenden Partei auch der Anschluss an ein H-Gasversorgungsnetz technisch möglich und wirtschaftlich zumutbar ist.</LA></DD></DL>In der Regel sind die Kosten für die Herstellung eines Anschlusses an ein H-Gasversorgungsnetz wirtschaftlich zumutbar im Sinne von Satz 2 Nummer 2, wenn sie die Kosten für die Herstellung eines Anschlusses an ein L-Gasversorgungsnetz nicht wesentlich übersteigen. Satz 2 Nummer 2 und Satz 3 sind nicht anzuwenden, wenn der technische Umstellungstermin gemäß § 19a Absatz 1 Satz 5 im Gebiet des beantragten Anschlusses bereits zu veröffentlichen ist und der Gesamtbedarf an L-Gas in dem betreffenden L-Gasversorgungsnetz durch den Anschluss nur unwesentlich erhöht wird.</P><P>(2) Wer zur Deckung des Eigenbedarfs eine Anlage zur Erzeugung von Elektrizität auch in Verbindung mit einer Anlage zur Speicherung elektrischer Energie betreibt oder sich von einem Dritten an das Energieversorgungsnetz anschließen lässt, kann sich nicht auf die allgemeine Anschlusspflicht nach Absatz 1 Satz 1 berufen. Er kann aber einen Netzanschluss unter den Voraussetzungen des § 17 verlangen. Satz 1 gilt nicht für die Deckung des Eigenbedarfs von Letztverbrauchern aus Anlagen der Kraft-Wärme-Kopplung bis 150 Kilowatt elektrischer Leistung und aus erneuerbaren Energien.</P><P>(3) Die Bundesregierung kann durch Rechtsverordnung mit Zustimmung des Bundesrates die Allgemeinen Bedingungen für den Netzanschluss und dessen Nutzung bei den an das Niederspannungs- oder Niederdrucknetz angeschlossenen Letztverbrauchern angemessen festsetzen und hierbei unter Berücksichtigung der Interessen der Betreiber von Energieversorgungsnetzen und der Anschlussnehmer <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Bestimmungen über die Herstellung und Vorhaltung des Netzanschlusses sowie die Voraussetzungen der Anschlussnutzung einheitlich festsetzen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Regelungen über den Vertragsabschluss und die Begründung des Rechtsverhältnisses der Anschlussnutzung, den Übergang des Netzanschlussvertrages im Falle des Überganges des Eigentums an der angeschlossenen Kundenanlage, den Gegenstand und die Beendigung der Verträge oder der Rechtsverhältnisse der Anschlussnutzung treffen und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Rechte und Pflichten der Beteiligten einheitlich festlegen.</LA></DD></DL>Das Interesse des Anschlussnehmers an kostengünstigen Lösungen ist dabei besonders zu berücksichtigen. Die Sätze 1 und 2 gelten entsprechend für Bedingungen öffentlich-rechtlich gestalteter Versorgungsverhältnisse mit Ausnahme der Regelung des Verwaltungsverfahrens.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 18 Abs. 1 Satz 1** (Pflicht der Betreiber von Energieversorgungsnetzen, allgemeine Bedingungen für den Netzanschluss zu veröffentlichen und jedermann anzuschließen), together with the two exceptions in Satz 2 (Nr. 1 and Nr. 2). The other parts are out of scope: § 18 Abs. 1 Satz 3 and Satz 4 (H-Gas cost comparison and the § 19a Umstellungstermin rule), § 18 Abs. 2 (Eigenbedarf exception), and § 18 Abs. 3 (Verordnungsermächtigung). The legal consequence of Satz 1 (die Pflicht, Bedingungen zu veröffentlichen und anzuschließen) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `allgemeine_versorgung_gemeindegebiet` | „Betreiber von Energieversorgungsnetzen für Gemeindegebiete, in denen sie Energieversorgungsnetze der allgemeinen Versorgung von Letztverbrauchern betreiben“ | BOOL | `trigger` |
| `niederspannung_oder_niederdruck` | „Netzanschluss von Letztverbrauchern in Niederspannung oder Niederdruck“ | BOOL | condition in `holds` |
| `anschluss_wirtschaftlich_unzumutbar` | „Diese Pflichten bestehen nicht, wenn … 1. der Anschluss oder die Anschlussnutzung für den Betreiber des Energieversorgungsnetzes aus wirtschaftlichen Gründen nicht zumutbar ist“ | BOOL | exception (Nr. 1), negated in `holds` |
| `ausnahme_nr2_l_gas` | „2. ab dem 21. Dezember 2018 der Anschluss an ein L-Gasversorgungsnetz beantragt wird und der Betreiber des L-Gasversorgungsnetzes nachweist, dass … auch der Anschluss an ein H-Gasversorgungsnetz technisch möglich und wirtschaftlich zumutbar ist“ | BOOL | exception (Nr. 2), negated in `holds` |

Element 4 combines the three conditions of Nr. 2 (L-gas request, the date from 21 December 2018, and the operator's proof) into one exception element, because the statute states them as one exception clause and the Nr. 2 conditions cannot be flipped one at a time to test a boundary. The date threshold is therefore not an integer element in this cluster.

The words „Abweichend von § 17“, „jedermann“ and „zu gestatten“ are not modelled as elements: they are a presupposition, a trivial qualifier and a consequence respectively.

## Verdict rule

- **`Silent`:** `allgemeine_versorgung_gemeindegebiet` is false. The duty is not engaged.
- **`Holds`:** the trigger is true, `niederspannung_oder_niederdruck` is true, and neither exception applies (`anschluss_wirtschaftlich_unzumutbar` and `ausnahme_nr2_l_gas` are both false).
- **`Negated`:** the trigger is true, but the connection is not in low voltage or low pressure, or one of the two exceptions applies.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: one Holds, three Negated (one per condition or exception flip, plus both exceptions), two Silent (trigger flip and all-false), and one isolated flip per element from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `anschluss_wirtschaftlich_unzumutbar` set to true, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/netzbetreiber.json` (Betreiber, obligated party) and `seats/anschlussnehmer.json` (Letztverbraucher requesting connection) map the same four core fields. The trigger question on each seat names the operating of general-supply networks in the municipality. The low-voltage/low-pressure question names both alternatives („Niederspannung“ and „Niederdruck“). The Nr. 1 question names both „Anschluss“ and „Anschlussnutzung“. The Nr. 2 question names the L-gas request from 21 December 2018, and the proof that the H-gas connection is technically possible and economically reasonable.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
