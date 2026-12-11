# UStG 1980 § 19 — Besteuerung der Kleinunternehmer

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ustg_1980, § 19, 343518, 347187, e22524d9026a5b284b214a524b4b7604ce482a631682e207db0826c0f99f46d0) -->
```xml-slice
<Content><P>(1) Ein von einem im Inland oder in den in § 1 Absatz 3 bezeichneten Gebieten ansässigen Unternehmer bewirkter Umsatz im Sinne des § 1 Absatz 1 Nummer 1 ist steuerfrei, wenn der Gesamtumsatz nach Absatz 2 im vorangegangenen Kalenderjahr 25 000 Euro nicht überschritten hat und im laufenden Kalenderjahr 100 000 Euro nicht überschreitet. In den Fällen des Satzes 1 finden die Vorschriften über die Steuerbefreiung innergemeinschaftlicher Lieferungen (§ 4 Nummer 1 Buchstabe b, § 6a), über den Verzicht auf Steuerbefreiungen (§ 9), über die Angabe der Umsatzsteuer-Identifikationsnummern in einer Rechnung (§ 14a Absatz 1 Satz 3, Absatz 3 Satz 2 und Absatz 7 Satz 2) und über die Erklärungspflichten (§ 18 Absatz 1 bis 4) keine Anwendung; § 149 Absatz 1 Satz 2 der Abgabenordnung und § 18 Absatz 4a dieses Gesetzes bleiben unberührt.</P><P>(2) Gesamtumsatz ist die nach vereinnahmten Entgelten berechnete Summe der vom Unternehmer ausgeführten steuerbaren Umsätze im Sinne des § 1 Absatz 1 Nummer 1 abzüglich folgender Umsätze: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Umsätze, die nach § 4 Nummer 8 Buchstabe i, Nummer 9 Buchstabe b und Nummer 11 bis 29 steuerfrei sind;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Umsätze, die nach § 4 Nummer 8 Buchstabe a bis h, Nummer 9 Buchstabe a und Nummer 10 steuerfrei sind, wenn sie Hilfsumsätze sind.</LA></DD></DL>Die Umsätze mit Wirtschaftsgütern des Anlagevermögens eines Unternehmers bleiben bei der Ermittlung des Gesamtumsatzes nach Satz 1 außer Ansatz.</P><P>(3) Ein Unternehmer nach Absatz 1 Satz 1 kann bis zum letzten Tag des Monats Februar des zweiten auf den Besteuerungszeitraum folgenden Kalenderjahres gegenüber dem Finanzamt unwiderruflich erklären, dass er auf die Anwendung des Absatzes 1 verzichtet. Der Verzicht wird von Beginn des Besteuerungszeitraums an, für den er gelten soll, wirksam. Der Verzicht bindet den Unternehmer mindestens für fünf Kalenderjahre. Der Unternehmer kann den Verzicht mit Wirkung von Beginn eines darauffolgenden Kalenderjahres an widerrufen.</P><P>(4) Für im übrigen Gemeinschaftsgebiet ansässige Unternehmer gilt Absatz 1 entsprechend, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der nach Artikel 288 der Richtlinie 2006/112/EG in der jeweils geltenden Fassung ermittelte Jahresumsatz im Gemeinschaftsgebiet im vorangegangenen Kalenderjahr 100 000 Euro nicht überschritten hat und im laufenden Kalenderjahr nicht überschreitet, und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">dem Unternehmer für die Steuerbefreiung nach Absatz 1 Satz 1 durch den Mitgliedstaat der Ansässigkeit die insoweit gültige Kleinunternehmer-Identifikationsnummer erteilt wurde.</LA></DD></DL></P><P>(5) Ein im übrigen Gemeinschaftsgebiet ansässiger Unternehmer kann gegenüber der zuständigen Finanzbehörde im Mitgliedstaat der Ansässigkeit erklären, dass er auf die Anwendung des Absatzes 4 verzichtet. Der Verzicht wird von Beginn des auf den Eingang der Verzichtserklärung folgenden Kalendervierteljahres an wirksam. Geht die Verzichtserklärung im letzten Monat eines Kalendervierteljahres ein, wird der Verzicht von Beginn des zweiten Monats des folgenden Kalendervierteljahres an wirksam. Der Verzicht bindet den Unternehmer mindestens für fünf Kalenderjahre. Der Unternehmer kann den Verzicht mit Wirkung von Beginn eines darauffolgenden Kalenderjahres an widerrufen.</P><P>(6) Absatz 1 gilt nicht für die innergemeinschaftlichen Lieferungen neuer Fahrzeuge. § 15 Absatz 4a ist entsprechend anzuwenden.</P></Content>
```

## Modelled subsection

This cluster models **§ 19 Abs. 1 Satz 1** with the waiver of **Abs. 3 Satz 1** and the exclusion of **Abs. 6 Satz 1**: a turnover of a resident entrepreneur is exempt if the total turnover stayed within EUR 25 000 in the previous year and stays within EUR 100 000 in the current year, unless it is an intra-Community supply of new vehicles or the entrepreneur has waived Abs. 1 under Abs. 3. The computation of the Gesamtumsatz (Abs. 2), the consequences in Satz 2, the timing and binding period of the Abs. 3 waiver, and Abs. 4 and 5 are left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("ist steuerfrei") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `ansaessig` (trigger) | BOOL | "im Inland oder in den in § 1 Absatz 3 bezeichneten Gebieten ansässigen Unternehmer" | The entrepreneur is resident domestically or in the named territories. If false the verdict is `Silent`. |
| `vorjahr_cents` | EUR_CENTS (0 to 100000000000) | "im vorangegangenen Kalenderjahr 25 000 Euro nicht überschritten hat" | Gesamtumsatz of the previous year in cents. Threshold `le 2500000`. |
| `laufend_cents` | EUR_CENTS (0 to 100000000000) | "im laufenden Kalenderjahr 100 000 Euro nicht überschreitet" | Gesamtumsatz of the current year in cents. Threshold `le 10000000`. |
| `neue_fahrzeuge` | BOOL | "Absatz 1 gilt nicht für die innergemeinschaftlichen Lieferungen neuer Fahrzeuge" | The turnover is an intra-Community supply of new vehicles; then Abs. 1 does not apply. |
| `verzicht_abs3` | BOOL | "dass er auf die Anwendung des Absatzes 1 verzichtet" | The entrepreneur has declared a waiver under Abs. 3 that covers the current period; Abs. 1 then does not apply. |

## Verdict rule

- **`Silent`:** the trigger `ansaessig` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`vorjahr_cents` ≤ 2500000 and `laufend_cents` ≤ 10000000 and not `neue_fahrzeuge` and not `verzicht_abs3`) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `holds_requires_each_condition`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `boundary_witness` shows that moving `vorjahr_cents` from 2500000 to 2500001, with all other elements equal, turns `Holds` into `Negated`. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 20 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/unternehmer.json` (Entrepreneur) and `seats/finanzamt.json` (Tax office) map the same 5 core fields.

## Scope limits

- Only Abs. 1 Satz 1, the waiver under Abs. 3 Satz 1 and the exclusion in Abs. 6 Satz 1 are modelled.
- The waiver under Abs. 3 is a yes/no input; its timing and binding period are out of scope.
- The Gesamtumsatz is taken as input; its computation under Abs. 2 is out of scope.
- The turnover is assumed to be a turnover under § 1 Abs. 1 Nr. 1.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
