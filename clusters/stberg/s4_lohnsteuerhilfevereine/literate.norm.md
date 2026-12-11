# StBerG § 4 — Lohnsteuerhilfevereine

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 4, 70703, 73159, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Lohnsteuerhilfevereine sind vorbehaltlich des Absatzes 3 befugt, ihren Mitgliedern geschäftsmäßig Hilfe in Steuersachen zu leisten, wenn die Mitglieder Einkünfte erzielen aus <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">nichtselbständiger Arbeit,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">wiederkehrenden Bezügen nach § 22 Nummer 1 des Einkommensteuergesetzes,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Unterhaltsleistungen nach § 22 Nummer 1a des Einkommensteuergesetzes oder</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Leistungen nach § 22 Nummer 5 des Einkommensteuergesetzes.</LA></DD></DL></P><P>(2) Lohnsteuerhilfevereine sind zudem vorbehaltlich des Absatzes 3 zur geschäftsmäßigen Hilfeleistung in Steuersachen befugt, wenn das Mitglied neben den in Absatz 1 genannten Einkunftsarten weitere Einkünfte erzielt und diese im Veranlagungsverfahren zu erklären sind oder auf Grund eines Antrags der steuerpflichtigen Person erklärt werden.</P><P>(3) Lohnsteuerhilfevereine sind nicht zur geschäftsmäßigen Hilfeleistung in Steuersachen befugt, wenn das Mitglied Einkünfte aus Land- und Forstwirtschaft, aus Gewerbebetrieb oder aus selbständiger Arbeit erzielt oder umsatzsteuerpflichtige Umsätze ausführt. Satz 1 gilt nicht, wenn die den Einkünften zugrundeliegenden Einnahmen nach § 3 Nummer 12, 26, 26a, 26b oder 72 des Einkommensteuergesetzes in voller Höhe steuerfrei sind.</P><P>(4) Die Befugnis von Lohnsteuerhilfevereinen ist auf die Hilfeleistung bei der Einkommensteuer und ihren Zuschlagsteuern beschränkt. Abweichend davon besteht in den Fällen des Absatzes 1 auch die Befugnis zur Hilfeleistung <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei Arbeitgeberaufgaben, die mit Kinderbetreuungskosten im Sinne des § 10 Absatz 1 Nummer 5 des Einkommensteuergesetzes zusammenhängen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">bei Arbeitgeberaufgaben, die mit haushaltsnahen Beschäftigungsverhältnissen im Sinne des § 35a des Einkommensteuergesetzes zusammenhängen,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">beim Familienleistungsausgleich im Sinne des Einkommensteuergesetzes und</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">bei sonstigen Zulagen und Prämien, auf die die Vorschriften der Abgabenordnung anzuwenden sind.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 4 Abs. 1** (Befugnis der Lohnsteuerhilfevereine zur geschäftsmäßigen Hilfeleistung in Steuersachen für Mitglieder), read together with **Abs. 3 Satz 1 und 2**, which Abs. 1 expressly makes subject to (`vorbehaltlich des Absatzes 3`). Abs. 2 (weitere Einkünfte) and Abs. 4 (Beschränkung auf die Einkommensteuer und ihre Zuschlagsteuer sowie die Ausnahmen Nr. 1 bis 4) are out of scope. The cross-references to § 22 EStG, § 3 EStG and § 10 EStG are used only as the names of the listed categories in the element labels.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `help_in_tax_matters_to_member` (trigger) | BOOL | `Lohnsteuerhilfevereine sind ... befugt, ihren Mitgliedern geschäftsmäßig Hilfe in Steuersachen zu leisten` | `helpInTaxMatters` |
| `member_income_from_listed_type` | BOOL | `wenn die Mitglieder Einkünfte erzielen aus` with the list nos. 1 to 4 (`nichtselbständiger Arbeit`, `wiederkehrenden Bezügen nach § 22 Nummer 1`, `Unterhaltsleistungen nach § 22 Nummer 1a`, `Leistungen nach § 22 Nummer 5`) | `memberIncomeListed` |
| `member_excluded_business_income` | BOOL | `nicht zur geschäftsmäßigen Hilfeleistung in Steuersachen befugt, wenn das Mitglied Einkünfte aus Land- und Forstwirtschaft, aus Gewerbebetrieb oder aus selbständiger Arbeit erzielt oder umsatzsteuerpflichtige Umsätze ausführt` (Abs. 3 Satz 1) | `memberExcludedIncome` |
| `excluded_income_fully_tax_exempt` | BOOL | `Satz 1 gilt nicht, wenn die den Einkünften zugrundeliegenden Einnahmen nach § 3 Nummer 12, 26, 26a, 26b oder 72 des Einkommensteuergesetzes in voller Höhe steuerfrei sind` (Abs. 3 Satz 2) | `excludedIncomeExempt` |

No element is an integer: the slice states no amount, period or count. The consequence (`befugt`, `nicht ... befugt`) is not an input element. `Holds` means that the conditions of Abs. 1 are met, with the Abs. 3 qualification applied.

Abs. 3 is modelled as one exclusion and one exemption, because Abs. 3 Satz 2 switches off the Satz 1 exclusion only in the fully tax-exempt case. The list in Abs. 1 Nr. 1 to 4 is one element, not four, because the statute states it as one condition (`Einkünfte erzielen aus`) and the four alternatives are enumerated in its seat questions.

## Verdict rule

- **`Holds`:** the trigger holds, `member_income_from_listed_type` holds, and the Abs. 3 qualification does not bar the help, i.e. `member_excluded_business_income` does not hold or `excluded_income_fully_tax_exempt` holds. In the Tatbestand: `all` of the trigger, the listed income, and `any` of `not member_excluded_business_income` and `excluded_income_fully_tax_exempt`.
- **`Negated`:** the trigger holds but the listed income is absent, or the Abs. 3 exclusion applies without the Satz 2 exemption.
- **`Silent`:** the trigger fails. No geschäftsmäßige Hilfe in Steuersachen for a member is at issue, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS4`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same member with listed income and the Abs. 3 Satz 1 exclusion but without the Satz 2 exemption, `Negated`, versus the same member with the exclusion and the exemption, `Holds`. Only `excluded_income_fully_tax_exempt` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the listed income, and the Abs. 3 qualification.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/lohnsteuerhilfeverein.json` and `seats/mitglied.json`. `tests/mirror_cases.json` holds seven cases with distinct input vectors. Each element has an isolated flip case from a `Holds` vector: the trigger flip gives `Silent`, the listed-income flip gives `Negated`. The exclusion flip (from the `Holds` vector with no exclusion) and the exemption flip (from the `Holds` vector with both exclusion and exemption) produce the same input vector, so one case (`STBERG4-C5`) covers both.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 (with Abs. 3) are met in the input facts. It does not model whether a person is a member, the amount of any income, how the income is classified under the Einkommensteuergesetz, what help is actually given, or the scope of Abs. 2 and Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
