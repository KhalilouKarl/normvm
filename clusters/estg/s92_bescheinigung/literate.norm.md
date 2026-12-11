# EStG § 92 — Bescheinigung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 92, 1394279, 1396914, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P> <SUP class="Rec">1</SUP>Der Anbieter hat dem Zulageberechtigten jährlich bis zum Ablauf des auf das Beitragsjahr folgenden Jahres eine Bescheinigung nach amtlich vorgeschriebenem Muster zu erteilen über <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Höhe der im abgelaufenen Beitragsjahr geleisteten Altersvorsorgebeiträge (Beiträge und Tilgungsleistungen),</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Ermittlungsergebnisse (§ 90) im abgelaufenen Beitragsjahr,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Summe der bis zum Ende des abgelaufenen Beitragsjahres dem Vertrag gutgeschriebenen Zulagen,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die Summe der bis zum Ende des abgelaufenen Beitragsjahres geleisteten Altersvorsorgebeiträge (Beiträge und Tilgungsleistungen),</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">den Stand des Altersvorsorgevermögens,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">den Stand des Wohnförderkontos (§ 92a Absatz 2 Satz 1), sofern er diesen von der zentralen Stelle mitgeteilt bekommen hat, und</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">die Bestätigung der durch den Anbieter erfolgten Datenübermittlung an die zentrale Stelle im Fall des § 10a Absatz 5 Satz 1.</LA></DD></DL><SUP class="Rec">2</SUP>Einer jährlichen Bescheinigung bedarf es nicht, wenn zu Satz 1 Nummer 1, 2, 6 und 7 keine Angaben erforderlich sind und sich zu Satz 1 Nummer 3 bis 5 keine Änderungen gegenüber der zuletzt erteilten Bescheinigung ergeben. <SUP class="Rec">3</SUP>Liegen die Voraussetzungen des Satzes 2 nur hinsichtlich der Angabe nach Satz 1 Nummer 6 nicht vor und wurde die Geschäftsbeziehung im Hinblick auf den jeweiligen Altersvorsorgevertrag zwischen Zulageberechtigtem und Anbieter beendet, weil<DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">das angesparte Kapital vollständig aus dem Altersvorsorgevertrag entnommen wurde oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">das gewährte Darlehen vollständig getilgt wurde,</LA></DD></DL>bedarf es keiner jährlichen Bescheinigung, wenn der Anbieter dem Zulageberechtigten in einer Bescheinigung im Sinne dieser Vorschrift Folgendes mitteilt: „Das Wohnförderkonto erhöht sich bis zum Beginn der Auszahlungsphase jährlich um 2 Prozent, solange Sie keine Zahlungen zur Minderung des Wohnförderkontos leisten.“ <SUP class="Rec">4</SUP>Der Anbieter kann dem Zulageberechtigten mit dessen Einverständnis die Bescheinigung auch elektronisch bereitstellen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 92 Abs. 2** (Entfall der jährlichen Bescheinigung). Satz 2 carries the conditions of the rule (`Einer jährlichen Bescheinigung bedarf es nicht, wenn zu Satz 1 Nummer 1, 2, 6 und 7 keine Angaben erforderlich sind und sich zu Satz 1 Nummer 3 bis 5 keine Änderungen gegenüber der zuletzt erteilten Bescheinigung ergeben.`). The consequence (no annual certificate required) is not an input element.

Out of scope: Satz 1 (the content list and the deadline of the annual certificate), Satz 3 (the variant for the Wohnförderkonto under Nummer 6 when the business relationship ended), and Satz 4 (electronic provision). Satz 3 modifies only the Nummer 6 condition of Satz 2 and is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `previous_certificate_issued` (trigger) | BOOL | `gegenüber der zuletzt erteilten Bescheinigung` (Satz 2, presupposes an earlier certificate as comparison basis) | `previousCertificateIssued` |
| `no_info_required_nr_1_2_6_7` | BOOL | `zu Satz 1 Nummer 1, 2, 6 und 7 keine Angaben erforderlich sind` | `noInfoRequiredNr1267` |
| `no_change_nr_3_to_5` | BOOL | `sich zu Satz 1 Nummer 3 bis 5 keine Änderungen gegenüber der zuletzt erteilten Bescheinigung ergeben` | `noChangeNr345` |

No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** `previous_certificate_issued`, `no_info_required_nr_1_2_6_7` and `no_change_nr_3_to_5` all hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two Satz 2 conditions fails.
- **`Silent`:** the trigger fails. No earlier certificate exists, so the comparison in Satz 2 has no basis and Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS92`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same certificate history with all conditions met, `Holds`, versus the same history with `no_change_nr_3_to_5` absent, `Negated`. Only that element differs.
- `holds_requires_all_elements`: `Holds` forces every element.
- `silent_requires_no_previous`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/anbieter.json` (Anbieter) and `seats/zulageberechtigter.json` (Zulageberechtigter). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (both conditions fail), `Silent` (no earlier certificate, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the two condition flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 2 are met in the input facts. It does not model the content of the certificate, the deadline under Satz 1, the Satz 3 variant for the Wohnförderkonto, or the electronic provision under Satz 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
