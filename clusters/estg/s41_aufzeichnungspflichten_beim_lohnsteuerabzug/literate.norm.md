# EStG § 41 — Aufzeichnungspflichten beim Lohnsteuerabzug

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 41, 905906, 909755, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Der Arbeitgeber hat am Ort der Betriebsstätte (Absatz 2) für jeden Arbeitnehmer und jedes Kalenderjahr ein Lohnkonto zu führen. <SUP class="Rec">2</SUP>In das Lohnkonto sind die nach § 39e Absatz 4 Satz 2 und Absatz 5 Satz 3 abgerufenen elektronischen Lohnsteuerabzugsmerkmale sowie die für den Lohnsteuerabzug erforderlichen Merkmale aus der vom Finanzamt ausgestellten Bescheinigung für den Lohnsteuerabzug (§ 39 Absatz 3 oder § 39e Absatz 7 oder Absatz 8) zu übernehmen. <SUP class="Rec">3</SUP>Bei jeder Lohnzahlung für das Kalenderjahr, für das das Lohnkonto gilt, sind im Lohnkonto die Art und Höhe des gezahlten Arbeitslohns einschließlich der steuerfreien Bezüge sowie die einbehaltene oder übernommene Lohnsteuer einzutragen; an die Stelle der Lohnzahlung tritt in den Fällen des § 39b Absatz 5 Satz 1 die Lohnabrechnung. <SUP class="Rec">4</SUP>Ferner sind das Kurzarbeitergeld, das Qualifizierungsgeld, der Zuschuss zum Mutterschaftsgeld nach dem Mutterschutzgesetz, der Zuschuss bei Beschäftigungsverboten für die Zeit vor oder nach einer Entbindung sowie für den Entbindungstag während einer Elternzeit nach beamtenrechtlichen Vorschriften, die Entschädigungen für Verdienstausfall nach dem Infektionsschutzgesetz, die nach § 3 Nummer 21 steuerfreien Einnahmen, die nach § 3 Nummer 28 steuerfreien Aufstockungsbeträge oder Zuschläge und die nach § 3 Nummer 28a steuerfreien Zuschüsse einzutragen. <SUP class="Rec">5</SUP>Ist während der Dauer des Dienstverhältnisses in anderen Fällen als in denen des Satzes 4 der Anspruch auf Arbeitslohn für mindestens fünf aufeinander folgende Arbeitstage im Wesentlichen weggefallen, so ist dies jeweils durch Eintragung des Großbuchstabens U zu vermerken. <SUP class="Rec">6</SUP>Hat der Arbeitgeber die Lohnsteuer von einem sonstigen Bezug im ersten Dienstverhältnis berechnet und ist dabei der Arbeitslohn aus früheren Dienstverhältnissen des Kalenderjahres außer Betracht geblieben, so ist dies durch Eintragung des Großbuchstabens S zu vermerken. <SUP class="Rec">7</SUP>Die Bundesregierung wird ermächtigt, durch Rechtsverordnung mit Zustimmung des Bundesrates vorzuschreiben, welche Einzelangaben im Lohnkonto aufzuzeichnen sind und Einzelheiten für eine elektronische Bereitstellung dieser Daten im Rahmen einer Lohnsteuer-Außenprüfung oder einer Lohnsteuer-Nachschau durch die Einrichtung einer einheitlichen digitalen Schnittstelle zu regeln. <SUP class="Rec">8</SUP>Dabei können für Arbeitnehmer mit geringem Arbeitslohn und für die Fälle der §§ 40 bis 40b Aufzeichnungserleichterungen sowie für steuerfreie Bezüge Aufzeichnungen außerhalb des Lohnkontos zugelassen werden. <SUP class="Rec">9</SUP>Die Lohnkonten sind bis zum Ablauf des sechsten Kalenderjahres, das auf die zuletzt eingetragene Lohnzahlung folgt, aufzubewahren. <SUP class="Rec">10</SUP>Die Aufbewahrungsfrist nach Satz 9 gilt abweichend von § 93c Absatz 1 Nummer 4 der Abgabenordnung auch für die dort genannten Aufzeichnungen und Unterlagen.</P><P>(2) <SUP class="Rec">1</SUP>Betriebsstätte ist der Betrieb oder Teil des Betriebs des Arbeitgebers, in dem der für die Durchführung des Lohnsteuerabzugs maßgebende Arbeitslohn ermittelt wird. <SUP class="Rec">2</SUP>Wird der maßgebende Arbeitslohn nicht in dem Betrieb oder einem Teil des Betriebs des Arbeitgebers oder nicht im Inland ermittelt, so gilt als Betriebsstätte der Mittelpunkt der geschäftlichen Leitung des Arbeitgebers im Inland; im Fall des § 38 Absatz 1 Satz 1 Nummer 2 gilt als Betriebsstätte der Ort im Inland, an dem die Arbeitsleistung ganz oder vorwiegend stattfindet. <SUP class="Rec">3</SUP>Als Betriebsstätte gilt auch der inländische Heimathafen deutscher Handelsschiffe, wenn die Reederei im Inland keine Niederlassung hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 41 Abs. 1 Satz 5** (Vermerk `U` im Lohnkonto bei Wegfall des Anspruchs auf Arbeitslohn). Sentence 5 carries the conditions of the rule (`Ist während der Dauer des Dienstverhältnisses in anderen Fällen als in denen des Satzes 4 der Anspruch auf Arbeitslohn für mindestens fünf aufeinander folgende Arbeitstage im Wesentlichen weggefallen, so ist dies jeweils durch Eintragung des Großbuchstabens U zu vermerken.`). The consequence (the Eintragung des Großbuchstabens U) is not an input element; `Holds` means that the conditions of Satz 5 are met.

Out of scope: Abs. 1 Satz 1 to 3 (general Lohnkonto duties), Satz 4 (the listed categories, used only as the exclusion `in_satz4_case`), Satz 6 (Vermerk `S`), Satz 7 to 10 (Verordnungsermächtigung, Aufbewahrungsfrist), Abs. 2 (Betriebsstätte).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `during_employment` (trigger) | BOOL | `Ist während der Dauer des Dienstverhältnisses` | `duringEmployment` |
| `in_satz4_case` | BOOL | `in anderen Fällen als in denen des Satzes 4` (exclusion; `holds` uses `not`) | `inSatz4Case` |
| `lapsed_working_days` | DAYS | `für mindestens fünf aufeinander folgende Arbeitstage im Wesentlichen weggefallen` (count of consecutive working days; threshold `5` in `holds`) | `lapsedWorkingDays` |

The integer element is a count of consecutive working days, so its kind is `DAYS`. The domain bounds `min 0` and `max 366` in the manifest are technical limits of the kernel sweep, not statutory numbers. The only statutory threshold is the five days of the slice (`ge(lapsed_working_days, 5)`).

The alternatives of sentence 4 are not split into separate elements. They form one exclusion element, `in_satz4_case`, and the seat questions list each named category.

## Verdict rule

- **`Holds`:** `during_employment` holds, `in_satz4_case` does not hold, and `lapsed_working_days` is at least 5 (`holds` = `all` of the trigger, `not` of the exclusion, and `ge` of the day count against `5`).
- **`Negated`:** the trigger holds but the case is one of the sentence 4 cases, or fewer than five consecutive working days are reached.
- **`Silent`:** the trigger fails. The case does not arise during the employment relationship, so sentence 5 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS41`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same employment case with four consecutive working days (`Negated`) versus five (`Holds`). Only `lapsed_working_days` differs (x-1 versus x at the threshold).
- `holds_requires_all_elements`: `Holds` forces the trigger, the absence of the sentence 4 exclusion and the five-day threshold.
- `silent_requires_no_employment`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/arbeitgeber.json` (Arbeitgeber) and `seats/finanzamt.json` (Finanzamt, Lohnsteuer-Außenprüfung). `tests/mirror_cases.json` holds eight cases: `Holds` at five and at twelve days, `Negated` at four days (boundary), `Negated` for a sentence 4 case (isolated flip of the exclusion), `Silent` outside the employment (isolated flip of the trigger), and further `Negated` and `Silent` vectors with zero days.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 5 are met in the input facts. It does not model how the Lohnkonto is kept, how the Eintragung is made, which categories sentence 4 covers beyond the words quoted, or the retention rules of Satz 9 and 10.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
