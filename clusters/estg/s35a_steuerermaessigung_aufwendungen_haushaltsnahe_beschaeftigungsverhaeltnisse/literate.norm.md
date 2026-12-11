# EStG § 35a — Steuerermäßigung bei Aufwendungen für haushaltsnahe Beschäftigungsverhältnisse, haushaltsnahe Dienstleistungen und Handwerkerleistungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 35a, 778899, 782279, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) Für haushaltsnahe Beschäftigungsverhältnisse, bei denen es sich um eine geringfügige Beschäftigung im Sinne des § 8a des Vierten Buches Sozialgesetzbuch handelt, ermäßigt sich die tarifliche Einkommensteuer, vermindert um die sonstigen Steuerermäßigungen, auf Antrag um 20 Prozent, höchstens 510 Euro, der Aufwendungen des Steuerpflichtigen.</P><P>(2) <SUP class="Rec">1</SUP>Für andere als in Absatz 1 aufgeführte haushaltsnahe Beschäftigungsverhältnisse oder für die Inanspruchnahme von haushaltsnahen Dienstleistungen, die nicht Dienstleistungen nach Absatz 3 sind, ermäßigt sich die tarifliche Einkommensteuer, vermindert um die sonstigen Steuerermäßigungen, auf Antrag um 20 Prozent, höchstens 4 000 Euro, der Aufwendungen des Steuerpflichtigen. <SUP class="Rec">2</SUP>Die Steuerermäßigung kann auch in Anspruch genommen werden für die Inanspruchnahme von Pflege- und Betreuungsleistungen sowie für Aufwendungen, die einem Steuerpflichtigen wegen der Unterbringung in einem Heim oder zur dauernden Pflege erwachsen, soweit darin Kosten für Dienstleistungen enthalten sind, die mit denen einer Hilfe im Haushalt vergleichbar sind.</P><P>(3) <SUP class="Rec">1</SUP>Für die Inanspruchnahme von Handwerkerleistungen für Renovierungs-, Erhaltungs- und Modernisierungsmaßnahmen ermäßigt sich die tarifliche Einkommensteuer, vermindert um die sonstigen Steuerermäßigungen, auf Antrag um 20 Prozent der Aufwendungen des Steuerpflichtigen, höchstens jedoch um 1 200 Euro. <SUP class="Rec">2</SUP>Dies gilt nicht für öffentlich geförderte Maßnahmen, für die zinsverbilligte Darlehen oder steuerfreie Zuschüsse in Anspruch genommen werden.</P><P>(4) <SUP class="Rec">1</SUP>Die Steuerermäßigung nach den Absätzen 1 bis 3 kann nur in Anspruch genommen werden, wenn das Beschäftigungsverhältnis, die Dienstleistung oder die Handwerkerleistung in einem in der Europäischen Union oder dem Europäischen Wirtschaftsraum liegenden Haushalt des Steuerpflichtigen oder – bei Pflege- und Betreuungsleistungen – der gepflegten oder betreuten Person ausgeübt oder erbracht wird. <SUP class="Rec">2</SUP>In den Fällen des Absatzes 2 Satz 2 zweiter Halbsatz ist Voraussetzung, dass das Heim oder der Ort der dauernden Pflege in der Europäischen Union oder dem Europäischen Wirtschaftsraum liegt.</P><P>(5) <SUP class="Rec">1</SUP>Die Steuerermäßigungen nach den Absätzen 1 bis 3 können nur in Anspruch genommen werden, soweit die Aufwendungen nicht Betriebsausgaben oder Werbungskosten darstellen und soweit sie nicht als Sonderausgaben oder außergewöhnliche Belastungen berücksichtigt worden sind; für Aufwendungen, die dem Grunde nach unter § 10 Absatz 1 Nummer 5 fallen, ist eine Inanspruchnahme ebenfalls ausgeschlossen. <SUP class="Rec">2</SUP>Der Abzug von der tariflichen Einkommensteuer nach den Absätzen 2 und 3 gilt nur für Arbeitskosten. <SUP class="Rec">3</SUP>Voraussetzung für die Inanspruchnahme der Steuerermäßigungen nach den Absätzen 2 und 3 ist, dass der Steuerpflichtige für die Aufwendungen eine Rechnung erhalten hat und die Zahlung auf das Konto des Erbringers der Leistung erfolgt ist. <SUP class="Rec">4</SUP>Leben zwei Alleinstehende in einem Haushalt zusammen, können sie die Höchstbeträge nach den Absätzen 1 bis 3 insgesamt jeweils nur einmal in Anspruch nehmen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 35a Abs. 3 Satz 1** (Steuerermäßigung für Handwerkerleistungen für Renovierungs-, Erhaltungs- und Modernisierungsmaßnahmen) together with **Satz 2** (Ausnahme für öffentlich geförderte Maßnahmen). Three further conditions of the same norm apply to the Abs. 3 reduction by their own wording: Abs. 4 Satz 1 (`in einem in der Europäischen Union oder dem Europäischen Wirtschaftsraum liegenden Haushalt des Steuerpflichtigen`) and Abs. 5 Satz 3 (`Rechnung erhalten hat und die Zahlung auf das Konto des Erbringers der Leistung erfolgt ist`).

Out of scope: Abs. 1 (haushaltsnahe Beschäftigungsverhältnisse), Abs. 2 (haushaltsnahe Dienstleistungen), the Abs. 4 Satz 2 rule for Heim and Pflege cases, Abs. 5 Satz 1, Satz 2 and Satz 4 (Betriebsausgaben, Sonderausgaben, Arbeitskosten, Haushaltsgemeinschaft), the amount and cap (20 Prozent, höchstens 1 200 Euro), and the procedural words `auf Antrag`. The amount and the cap are the measure of the consequence and are not input elements.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `handwerker_renovation_service` (trigger) | BOOL | `Für die Inanspruchnahme von Handwerkerleistungen für Renovierungs-, Erhaltungs- und Modernisierungsmaßnahmen` (Abs. 3 Satz 1) | `handwerkerRenovationService` |
| `publicly_subsidized_measure` | BOOL | `Dies gilt nicht für öffentlich geförderte Maßnahmen, für die zinsverbilligte Darlehen oder steuerfreie Zuschüsse in Anspruch genommen werden` (Abs. 3 Satz 2, exception) | `publiclySubsidizedMeasure` |
| `service_in_eu_eea_household` | BOOL | `in einem in der Europäischen Union oder dem Europäischen Wirtschaftsraum liegenden Haushalt des Steuerpflichtigen` (Abs. 4 Satz 1) | `serviceInEuEeaHousehold` |
| `invoice_paid_to_provider` | BOOL | `Rechnung erhalten hat und die Zahlung auf das Konto des Erbringers der Leistung erfolgt ist` (Abs. 5 Satz 3) | `invoicePaidToProvider` |

No element is an integer. The slice states an amount (`1 200 Euro`) only as the measure of the consequence, which this model does not take as an input, so no threshold appears in `manifest.json`. The consequence (`ermäßigt sich ... um 20 Prozent`) is not an input element. `Holds` means that the conditions of Abs. 3 are met.

The Abs. 3 Satz 2 exception is modelled as the element `publicly_subsidized_measure` and enters `holds` through `not`, because the sentence removes the reduction when the exception applies.

## Verdict rule

- **`Holds`:** the trigger holds, `publicly_subsidized_measure` does not hold, and `service_in_eu_eea_household` and `invoice_paid_to_provider` both hold (`holds` = `all` of the trigger, `not` of the exception, and the two positive conditions).
- **`Negated`:** the trigger holds but the exception applies or at least one of the two positive conditions fails. Example: `Negated` with the exception present (`factsSubsidized`).
- **`Silent`:** the trigger fails. No craftsman service for renovation, maintenance or modernisation is used, so Abs. 3 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS35a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same service with all conditions met, `Holds`, versus the same service with the Abs. 3 Satz 2 exception present, `Negated`. Only `publicly_subsidized_measure` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the absence of the exception and the two positive conditions.
- `silent_requires_no_service`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzamt.json` (Finanzamt). Each element has one statutory alternative, and each seat question covers it. `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no service, all false), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, the three others give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 3 (with the Abs. 4 Satz 1 and Abs. 5 Satz 3 conditions) are met in the input facts. It does not decide whether an expense was incurred, whether a service was actually performed, whether the taxpayer has applied for the reduction, or the amount of the reduction.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
