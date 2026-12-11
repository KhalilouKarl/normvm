# EStG § 117 — Auszahlung an Arbeitnehmer

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 117, 1464257, 1466767, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Arbeitnehmer erhalten die Energiepreispauschale vom Arbeitgeber, wenn sie am 1. September 2022 <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">in einem gegenwärtigen ersten Dienstverhältnis stehen und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">in eine der Steuerklassen 1 bis 5 eingereiht sind oder nach § 40a Absatz 2 pauschal besteuerten Arbeitslohn beziehen.</LA></DD></DL><SUP class="Rec">2</SUP>Satz 1 gilt nicht, wenn der Arbeitgeber keine Lohnsteuer-Anmeldung abgibt. <SUP class="Rec">3</SUP>Satz 1 gilt in den Fällen der Pauschalbesteuerung nach § 40a Absatz 2 nur, wenn der Arbeitnehmer dem Arbeitgeber schriftlich bestätigt hat, dass es sich um das erste Dienstverhältnis handelt.</P><P>(2) <SUP class="Rec">1</SUP>Arbeitgeber im Sinne des § 38 Absatz 1 haben an Arbeitnehmer im Sinne des Absatzes 1 Satz 1 die Energiepreispauschale im September 2022 auszuzahlen. <SUP class="Rec">2</SUP>Die Arbeitgeber haben hierbei die Energiepreispauschale gesondert vom Gesamtbetrag der einzubehaltenden Lohnsteuer zu entnehmen, die <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">in den Fällen des § 41a Absatz 2 Satz 1 bis zum 10. September 2022,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">in den Fällen des § 41a Absatz 2 Satz 2 Halbsatz 1 bis zum 10. Oktober 2022 und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">in den Fällen des § 41a Absatz 2 Satz 2 Halbsatz 2 bis zum 10. Januar 2023</LA></DD></DL>anzumelden und abzuführen ist. <SUP class="Rec">3</SUP>Übersteigt die insgesamt zu gewährende Energiepreispauschale den Betrag, der insgesamt an Lohnsteuer abzuführen ist, wird der übersteigende Betrag dem Arbeitgeber von dem Finanzamt, an das die Lohnsteuer abzuführen ist, aus den Einnahmen der Lohnsteuer ersetzt.</P><P>(3) <SUP class="Rec">1</SUP>Der Arbeitgeber kann in den Fällen des § 41a Absatz 2 Satz 2 Halbsatz 1 die Energiepreispauschale an den Arbeitnehmer abweichend von Absatz 2 Satz 1 im Oktober 2022 auszahlen. <SUP class="Rec">2</SUP>Absatz 2 Satz 2 und 3 bleibt hiervon unberührt. <SUP class="Rec">3</SUP>Der Arbeitgeber kann in den Fällen des § 41a Absatz 2 Satz 2 Halbsatz 2 auf die Auszahlung an den Arbeitnehmer verzichten.</P><P>(4) Eine vom Arbeitgeber ausgezahlte Energiepreispauschale ist in der elektronischen Lohnsteuerbescheinigung (§ 41b Absatz 1 Satz 2) mit dem Großbuchstaben E anzugeben.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 117 Abs. 1** (Anspruch des Arbeitnehmers auf die Energiepreispauschale vom Arbeitgeber). Sentence 1 carries the trigger and the two conditions (Nr. 1 and Nr. 2). Sentence 2 (Lohnsteuer-Anmeldung) and sentence 3 (schriftliche Bestätigung in Pauschalbesteuerungsfällen) are modelled as conditions of the same rule. Sentence 3 is folded into `qualifying_wage_tax_status` because it qualifies only the flat-rate alternative.

Out of scope: Abs. 2 (Auszahlungspflicht, Zeitpunkte, Erstattung), Abs. 3 (abweichende Auszahlung im Oktober 2022, Verzicht) and Abs. 4 (Kennzeichnung in der Lohnsteuerbescheinigung). These are obligations or procedural rules whose conditions are not modelled here.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `first_employment_on_reference_date` (trigger) | BOOL | `wenn sie am 1. September 2022 … in einem gegenwärtigen ersten Dienstverhältnis stehen` (Nr. 1) | `firstEmploymentOnReferenceDate` |
| `qualifying_wage_tax_status` | BOOL | `in eine der Steuerklassen 1 bis 5 eingereiht sind oder nach § 40a Absatz 2 pauschal besteuerten Arbeitslohn beziehen` (Nr. 2); `Satz 1 gilt in den Fällen der Pauschalbesteuerung nach § 40a Absatz 2 nur, wenn … schriftlich bestätigt hat` (Satz 3) | `qualifyingWageTaxStatus` |
| `lohnsteuer_anmeldung_filed` | BOOL | `Satz 1 gilt nicht, wenn der Arbeitgeber keine Lohnsteuer-Anmeldung abgibt` (Satz 2, positive form) | `lohnsteuerAnmeldungFiled` |

No element is an integer: the slice states no amount, count or period that enters this subsection. The consequence (`erhalten die Energiepreispauschale`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `qualifying_wage_tax_status` holds and `lohnsteuer_anmeldung_filed` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the wage-tax status does not qualify or no Lohnsteuer-Anmeldung is filed.
- **`Silent`:** the trigger fails, so no first employment on 1 September 2022 exists and Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS117`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same employee with all conditions met, `Holds`, versus the same employee with a non-qualifying wage-tax status, `Negated`. Only `qualifying_wage_tax_status` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the wage-tax status and the Lohnsteuer-Anmeldung.
- `silent_requires_no_first_employment`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/arbeitnehmer.json` (Arbeitnehmer) and `seats/arbeitgeber.json` (Arbeitgeber). The seat questions for `qualifying_wage_tax_status` cover both statutory alternatives (Steuerklasse 1 bis 5, and flat-rate taxed wages with written confirmation). `tests/mirror_cases.json` holds seven cases: `Holds`, `Silent` (trigger absent, two variants), `Negated` (wage-tax status absent, Lohnsteuer-Anmeldung absent, and both), and one isolated flip per element from the `Holds` vector. A trigger flip gives `Silent`; the two conditions give `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not establish the facts, does not model the amount of the Energiepreispauschale, the payment timing of Abs. 2 or 3, or the Lohnsteuer-Erstattung in Abs. 2 Satz 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
