# EStG § 9a — Pauschbeträge für Werbungskosten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 9a, 368201, 369758, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P><SUP class="Rec">1</SUP>Für Werbungskosten sind bei der Ermittlung der Einkünfte die folgenden Pauschbeträge abzuziehen, wenn nicht höhere Werbungskosten nachgewiesen werden: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal"><DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">von den Einnahmen aus nichtselbständiger Arbeit vorbehaltlich Buchstabe b:</LA><LA Size="normal">ein Arbeitnehmer-Pauschbetrag von 1 230 Euro;</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">von den Einnahmen aus nichtselbständiger Arbeit, soweit es sich um Versorgungsbezüge im Sinne des § 19 Absatz 2 handelt:</LA><LA Size="normal">ein Pauschbetrag von 102 Euro;</LA></DD></DL></LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">(weggefallen)</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">von den Einnahmen im Sinne des § 22 Nummer 1, 1a und 5:</LA><LA Size="normal">ein Pauschbetrag von insgesamt 102 Euro.</LA></DD></DL><SUP class="Rec">2</SUP>Der Pauschbetrag nach Satz 1 Nummer 1 Buchstabe b darf nur bis zur Höhe der um den Versorgungsfreibetrag einschließlich des Zuschlags zum Versorgungsfreibetrag (§ 19 Absatz 2) geminderten Einnahmen, die Pauschbeträge nach Satz 1 Nummer 1 Buchstabe a und Nummer 3 dürfen nur bis zur Höhe der Einnahmen abgezogen werden. <SUP class="Rec">3</SUP>Beitragszahlungen an Gewerkschaften als Werbungskosten im Sinne des § 9 Absatz 1 Satz 3 Nummer 3 werden neben den Pauschbeträgen im Sinne des Satzes 1 berücksichtigt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 9a Satz 1 Nr. 1 Buchstabe a** (Arbeitnehmer-Pauschbetrag von den Einnahmen aus nichtselbständiger Arbeit, vorbehaltlich Buchstabe b). The rule states that the listed lump sums are deducted for Werbungskosten in the determination of income, unless higher Werbungskosten are proven.

Out of scope: the amount of 1 230 Euro (the consequence, not an input), Buchstabe b (Versorgungsbezüge, 102 Euro), Nummer 2 (weggefallen), Nummer 3 (§ 22 Nummer 1, 1a und 5), the caps in Satz 2 (deduction only up to the amount of the income, and the Versorgungsfreibetrag computation) and Satz 3 (Gewerkschaftsbeiträge). No income amount is an element, because Satz 2 caps the deduction at the income and does not state a condition on it; the boundary of the caps is therefore not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `employment_income` (trigger) | BOOL | `von den Einnahmen aus nichtselbständiger Arbeit` (Nr. 1 Buchstabe a) | `employmentIncome` |
| `versorgungsbezuege_19_abs2` | BOOL | `soweit es sich um Versorgungsbezüge im Sinne des § 19 Absatz 2 handelt` (Buchstabe b, excluded from Buchstabe a by `vorbehaltlich Buchstabe b`) | `versorgungsbezuege` |
| `higher_costs_proven` | BOOL | `wenn nicht höhere Werbungskosten nachgewiesen werden` | `higherCostsProven` |

No element is an integer: the amount of the lump sum is the consequence and the slice gives no numeric condition for Buchstabe a. The deduction itself (`abzuziehen`) is not an input element.

## Verdict rule

- **`Holds`:** the trigger holds, `versorgungsbezuege_19_abs2` does not hold and `higher_costs_proven` does not hold (`holds` = `all` of the trigger and `not` of the two other elements).
- **`Negated`:** the income is employment income but Buchstabe b applies (Versorgungsbezüge), or higher Werbungskosten are proven, or both.
- **`Silent`:** the trigger fails, so Nr. 1 Buchstabe a is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS9a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same employment income with no higher costs proven, `Holds`, versus the same income with higher Werbungskosten proven, `Negated`. Only `higher_costs_proven` differs.
- `holds_requires_all_elements`: `Holds` forces employment income, the absence of Versorgungsbezug and the absence of proven higher costs.
- `silent_requires_no_employment`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzamt.json` (Finanzamt). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (both failure elements), `Silent` (income not from employment, with other elements set), the isolated trigger flip from the `Holds` vector (`Silent`), and one isolated flip per remaining element from the `Holds` vector (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Nr. 1 Buchstabe a are met in the input facts. It does not compute the amount of the lump sum, the caps of Satz 2, or the other subsections and numbers of § 9a. The question which expenses are Werbungskosten under § 9 is not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
