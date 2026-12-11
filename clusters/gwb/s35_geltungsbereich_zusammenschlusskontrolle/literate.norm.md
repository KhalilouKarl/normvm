# GWB § 35 — Geltungsbereich der Zusammenschlusskontrolle

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(gwb, § 35, 168175, 170851, c197e700268b91dbe191816de80c48f706e419856015be92454aeae6f29fa4cb) -->
```xml-slice
<Content><P>(1) Die Vorschriften über die Zusammenschlusskontrolle finden Anwendung, wenn im letzten Geschäftsjahr vor dem Zusammenschluss <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>die beteiligten Unternehmen insgesamt weltweit Umsatzerlöse von mehr als 500 Millionen Euro und</LA></DD><DT>2.</DT><DD Font="normal"><LA>im Inland mindestens ein beteiligtes Unternehmen Umsatzerlöse von mehr als 50 Millionen Euro und ein anderes beteiligtes Unternehmen Umsatzerlöse von mehr als 17,5 Millionen Euro</LA></DD></DL>erzielt haben.</P><P>(1a) Die Vorschriften über die Zusammenschlusskontrolle finden auch Anwendung, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>die Voraussetzungen des Absatzes 1 Nummer 1 erfüllt sind,</LA></DD><DT>2.</DT><DD Font="normal"><LA>im Inland im letzten Geschäftsjahr vor dem Zusammenschluss <DL Type="alpha"><DT>a)</DT><DD Font="normal"><LA>ein beteiligtes Unternehmen Umsatzerlöse von mehr als 50 Millionen Euro erzielt hat und</LA></DD><DT>b)</DT><DD Font="normal"><LA>weder das zu erwerbende Unternehmen noch ein anderes beteiligtes Unternehmen Umsatzerlöse von jeweils mehr als 17,5 Millionen Euro erzielt haben,</LA></DD></DL></LA></DD><DT>3.</DT><DD Font="normal"><LA>der Wert der Gegenleistung für den Zusammenschluss mehr als 400 Millionen Euro beträgt und</LA></DD><DT>4.</DT><DD Font="normal"><LA>das zu erwerbende Unternehmen nach Nummer 2 in erheblichem Umfang im Inland tätig ist.</LA></DD></DL></P><P>(2) Absatz 1 gilt nicht für Zusammenschlüsse durch die Zusammenlegung öffentlicher Einrichtungen und Betriebe, die mit einer kommunalen Gebietsreform einhergehen. Die Absätze 1 und 1a gelten nicht, wenn alle am Zusammenschluss beteiligten Unternehmen <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Mitglied einer kreditwirtschaftlichen Verbundgruppe im Sinne des § 8b Absatz 4 Satz 8 des Körperschaftsteuergesetzes sind,</LA></DD><DT>2.</DT><DD Font="normal"><LA>im Wesentlichen für die Unternehmen der kreditwirtschaftlichen Verbundgruppe, deren Mitglied sie sind, Dienstleistungen erbringen und</LA></DD><DT>3.</DT><DD Font="normal"><LA>bei der Tätigkeit nach Nummer 2 keine eigenen vertraglichen Endkundenbeziehungen unterhalten.</LA></DD></DL>Satz 2 gilt nicht für Zusammenschlüsse von Zentralbanken und Girozentralen im Sinne des § 21 Absatz 2 Nummer 2 des Kreditwesengesetzes.</P><P>(3) Die Vorschriften dieses Gesetzes finden keine Anwendung, soweit die Europäische Kommission nach der Verordnung (EG) Nr. 139/2004 des Rates vom 20. Januar 2004 über die Kontrolle von Unternehmenszusammenschlüssen in ihrer jeweils geltenden Fassung ausschließlich zuständig ist.</P></Content>
```

## Modelled subsection

This cluster models **§ 35 Abs. 1** with the exclusions of **Abs. 2 and 3**: merger control applies if, in the last business year before the merger, the undertakings concerned reached more than EUR 500 million worldwide and, domestically, one of them more than EUR 50 million and another more than EUR 17.5 million, unless the concentration is part of a municipal territorial reform, falls under the banking network group exception, or the European Commission is exclusively competent. Abs. 1a is left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("Die Vorschriften über die Zusammenschlusskontrolle finden Anwendung") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `zusammenschluss` (trigger) | BOOL | "vor dem Zusammenschluss" | A merger of undertakings is concerned. If false the verdict is `Silent`. |
| `umsatz_weltweit_cent` | EUR_CENTS (0 to 1000000000000) | "die beteiligten Unternehmen insgesamt weltweit Umsatzerlöse von mehr als 500 Millionen Euro" | Combined worldwide turnover in cents. Threshold `gt 50000000000`. |
| `umsatz_inland_eines_cent` | EUR_CENTS (0 to 1000000000000) | "mindestens ein beteiligtes Unternehmen Umsatzerlöse von mehr als 50 Millionen Euro" | Domestic turnover of one undertaking in cents. Threshold `gt 5000000000`. Enter the highest domestic turnover of any undertaking concerned. |
| `umsatz_inland_anderes_cent` | EUR_CENTS (0 to 1000000000000) | "ein anderes beteiligtes Unternehmen Umsatzerlöse von mehr als 17,5 Millionen Euro" | Domestic turnover of another undertaking in cents. Threshold `gt 1750000000`. Enter the highest domestic turnover of a different undertaking concerned (the second-highest overall). |
| `kommunale_gebietsreform` | BOOL | "Absatz 1 gilt nicht für Zusammenschlüsse durch die Zusammenlegung öffentlicher Einrichtungen und Betriebe, die mit einer kommunalen Gebietsreform einhergehen" | Exclusion of Abs. 2 Satz 1. |
| `verbundgruppe_ausnahme` | BOOL | "Die Absätze 1 und 1a gelten nicht, wenn alle am Zusammenschluss beteiligten Unternehmen" | Exclusion of Abs. 2 Satz 2 (all participants meet Nr. 1 to 3) as limited by Satz 3; the details are folded into this input. |
| `eu_kommission_ausschliesslich` | BOOL | "ausschließlich zuständig ist" | Exclusion of Abs. 3. |

## Verdict rule

- **`Silent`:** the trigger `zusammenschluss` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`umsatz_weltweit_cent` > 50000000000 and `umsatz_inland_eines_cent` > 5000000000 and `umsatz_inland_anderes_cent` > 1750000000 and not `kommunale_gebietsreform` and not `verbundgruppe_ausnahme` and not `eu_kommission_ausschliesslich`) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `holds_requires_each_condition`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `boundary_witness` shows that moving `umsatz_weltweit_cent` from 50000000001 to 50000000000, with all other elements equal, turns `Holds` into `Negated`. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 40 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/bundeskartellamt.json` (Federal Cartel Office) and `seats/unternehmen.json` (Undertakings concerned) map the same 7 core fields.

## Scope limits

- Abs. 1, 2 and 3 are modelled; Abs. 1a (transaction-value threshold) is out of scope, so Negated means only that Abs. 1 does not apply.
- The figures are for the last business year before the merger.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
