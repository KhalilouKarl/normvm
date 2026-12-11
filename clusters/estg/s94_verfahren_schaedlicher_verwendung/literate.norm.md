# EStG § 94 — Verfahren bei schädlicher Verwendung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 94, 1431370, 1434254, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>In den Fällen des § 93 Absatz 1 hat der Anbieter der zentralen Stelle vor der Auszahlung des geförderten Altersvorsorgevermögens die schädliche Verwendung nach amtlich vorgeschriebenem Datensatz durch amtlich bestimmte Datenfernübertragung anzuzeigen. <SUP class="Rec">2</SUP>Die zentrale Stelle ermittelt den Rückzahlungsbetrag und teilt diesen dem Anbieter durch Datensatz mit. <SUP class="Rec">3</SUP>Der Anbieter hat den Rückzahlungsbetrag einzubehalten, mit der nächsten Anmeldung nach § 90 Absatz 3 anzumelden und an die zentrale Stelle abzuführen. <SUP class="Rec">4</SUP>Der Anbieter hat die einbehaltenen und abgeführten Beträge der zentralen Stelle nach amtlich vorgeschriebenem Datensatz durch amtlich bestimmte Datenfernübertragung mitzuteilen und diese Beträge dem Zulageberechtigten zu bescheinigen; mit Einverständnis des Zulageberechtigten kann die Bescheinigung elektronisch bereitgestellt werden. <SUP class="Rec">5</SUP>In den Fällen des § 93 Absatz 3 gilt Satz 1 entsprechend.</P><P>(2) <SUP class="Rec">1</SUP>Eine Festsetzung des Rückzahlungsbetrags erfolgt durch die zentrale Stelle auf besonderen Antrag des Zulageberechtigten oder sofern die Rückzahlung nach Absatz 1 ganz oder teilweise nicht möglich oder nicht erfolgt ist. <SUP class="Rec">2</SUP>§ 90 Absatz 4 Satz 2 bis 6 gilt entsprechend; § 90 Absatz 4 Satz 5 gilt nicht, wenn die Geschäftsbeziehung im Hinblick auf den jeweiligen Altersvorsorgevertrag zwischen dem Zulageberechtigten und dem Anbieter beendet wurde. <SUP class="Rec">3</SUP>Im Rückforderungsbescheid sind auf den Rückzahlungsbetrag die vom Anbieter bereits einbehaltenen und abgeführten Beträge nach Maßgabe der Bescheinigung nach Absatz 1 Satz 4 anzurechnen. <SUP class="Rec">4</SUP>Der Zulageberechtigte hat den verbleibenden Rückzahlungsbetrag innerhalb eines Monats nach Bekanntgabe des Rückforderungsbescheids an die zuständige Kasse zu entrichten. <SUP class="Rec">5</SUP>Die Frist für die Festsetzung des Rückzahlungsbetrags beträgt vier Jahre und beginnt mit Ablauf des Kalenderjahres, in dem die Auszahlung im Sinne des § 93 Absatz 1 erfolgt ist.</P><P>(3) <SUP class="Rec">1</SUP>Sofern der zentralen Stelle für den Zulageberechtigten im Zeitpunkt der schädlichen Verwendung eine Meldung nach § 118 Absatz 1a des Zwölften Buches Sozialgesetzbuch zum erstmaligen Bezug von Hilfe zum Lebensunterhalt und von Grundsicherung im Alter und bei Erwerbsminderung vorliegt, teilt die zentrale Stelle zum Zeitpunkt der Mitteilung nach Absatz 1 Satz 2 der Datenstelle der Rentenversicherungsträger als Vermittlungsstelle die schädliche Verwendung durch Datenfernübertragung mit. <SUP class="Rec">2</SUP>Dies gilt nicht, wenn das Ausscheiden aus diesem Hilfebezug nach § 118 Absatz 1a des Zwölften Buches Sozialgesetzbuch angezeigt wurde.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 94 Abs. 3** (Mitteilung der schädlichen Verwendung an die Datenstelle der Rentenversicherungsträger als Vermittlungsstelle). Satz 1 carries the conditions of the rule (`Sofern der zentralen Stelle ... eine Meldung nach § 118 Absatz 1a ... vorliegt, teilt die zentrale Stelle zum Zeitpunkt der Mitteilung nach Absatz 1 Satz 2 ... die schädliche Verwendung durch Datenfernübertragung mit.`). Satz 2 (`Dies gilt nicht, wenn das Ausscheiden aus diesem Hilfebezug nach § 118 Absatz 1a ... angezeigt wurde.`) is the exception.

Out of scope: Abs. 1 (Anzeige, Ermittlung und Einbehalt des Rückzahlungsbetrags, Bescheinigung), Abs. 2 (Festsetzung des Rückzahlungsbetrags, Anrechnung, Zahlungsfrist, Festsetzungsfrist). The content of § 118 Abs. 1a SGB XII and of § 93 Abs. 1 and 3 appears only as a cross-reference and enters only through the Boolean elements below.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `mitteilung_nach_abs1_satz2` (trigger) | BOOL | `zum Zeitpunkt der Mitteilung nach Absatz 1 Satz 2` | `mitteilungNachAbs1Satz2` |
| `meldung_118_abs1a_vorliegt` | BOOL | `Sofern der zentralen Stelle für den Zulageberechtigten im Zeitpunkt der schädlichen Verwendung eine Meldung nach § 118 Absatz 1a ... vorliegt` | `meldung118Vorliegt` |
| `ausscheiden_aus_hilfebezug_angezeigt` | BOOL | `Dies gilt nicht, wenn das Ausscheiden aus diesem Hilfebezug nach § 118 Absatz 1a ... angezeigt wurde.` (Satz 2) | `ausscheidenAusHilfebezugAngezeigt` |

No element is an integer: the modelled sentences state no amount, period or count. The consequence (the Mitteilung to the Datenstelle by Datenfernübertragung) is not an input element. `Holds` means that the conditions of Abs. 3 are met and the notification applies.

## Verdict rule

- **`Holds`:** the trigger holds, `meldung_118_abs1a_vorliegt` holds and `ausscheiden_aus_hilfebezug_angezeigt` does not hold (`holds` = `all` of the trigger, the Meldung and `not` of the exception).
- **`Negated`:** the trigger holds but the Meldung is absent or the exception applies.
- **`Silent`:** the trigger fails. No Mitteilung nach Absatz 1 Satz 2 takes place at that time, so Abs. 3 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS94`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with the Meldung present (`Holds`) versus absent (`Negated`). Only `meldung_118_abs1a_vorliegt` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the Meldung and the absence of the exception.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/zentrale_stelle.json` (Zentrale Stelle) and `seats/zulageberechtigter.json` (Zulageberechtigter). `tests/mirror_cases.json` holds six cases: `Holds`; `Negated` for the exception (isolated flip of the exception element); `Negated` for an absent Meldung (isolated flip of the Meldung element); `Silent` for an absent trigger (isolated flip of the trigger element); `Negated` with Meldung absent and exception present; and `Silent` with all elements false.

## Scope and limits

The verdict only states whether the conditions of Abs. 3 are met in the input facts. It does not model how the facts are established, how the Meldung reaches the central office, or the consequences of the Mitteilung for the Zulageberechtigten under Abs. 1 and Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
