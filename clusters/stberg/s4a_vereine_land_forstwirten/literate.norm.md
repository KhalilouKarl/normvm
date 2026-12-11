# StBerG § 4a — Vereine von Land- und Forstwirten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 4a, 73423, 74816, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Zur Berufsvertretung oder zu ähnlichen Zwecken gegründete Vereine von Land- und Forstwirten, zu deren satzungsmäßiger Aufgabe die Hilfeleistung in Steuersachen für land- und forstwirtschaftliche Betriebe im Sinne des Bewertungsgesetzes gehört, sind vorbehaltlich des Absatzes 2 zur geschäftsmäßigen Hilfeleistung in Steuersachen befugt, wenn die Hilfe geleistet wird <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">für ihre Mitglieder,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">im Rahmen ihres satzungsmäßigen Aufgabenbereichs und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">durch Personen, die nach § 44 Absatz 1 oder 3 über die Berechtigung zum Führen der Bezeichnung „Landwirtschaftliche Buchstelle“ verfügen.</LA></DD></DL>Mitarbeitende Angehörige des land- und forstwirtschaftlichen Betriebs und vorherige Betriebsinhaber stehen den Mitgliedern nach Satz 1 Nummer 1 gleich.</P><P>(2) Vereine im Sinne des Absatzes 1 sind nicht zur geschäftsmäßigen Hilfeleistung in Steuersachen befugt, soweit für die Mitglieder, die mitarbeitenden Angehörigen oder die vorherigen Betriebsinhaber Einkünfte aus Gewerbebetrieb oder aus selbständiger Arbeit zu ermitteln sind. Satz 1 gilt nicht, wenn es sich bei den Einkünften um übliche Nebeneinkünfte von Land- und Forstwirten handelt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 4a Abs. 1** (Befugnis der Vereine von Land- und Forstwirten zur geschäftsmäßigen Hilfeleistung in Steuersachen), together with the exception in **Abs. 2**, which the text of Abs. 1 incorporates by `vorbehaltlich des Absatzes 2`. Abs. 1 Satz 2 (gleichgestellte Personen) is folded into the element `help_for_members` and is not a separate element.

Out of scope: the content of § 44 Abs. 1 and Abs. 3 (referenced only; the element `provided_by_licensed_person` takes the result of that check as an input). The definition of Bewertungsgesetz (`im Sinne des Bewertungsgesetzes`) is a cross-reference and not modelled. The consequence `zur geschäftsmäßigen Hilfeleistung in Steuersachen befugt` is not an input.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `tax_help_is_statutory_task` (trigger) | BOOL | `zu deren satzungsmäßiger Aufgabe die Hilfeleistung in Steuersachen für land- und forstwirtschaftliche Betriebe gehört` | `taxHelpIsStatutoryTask` |
| `help_for_members` | BOOL | `wenn die Hilfe geleistet wird` + Nr. 1 `für ihre Mitglieder,` (Satz 2: `Mitarbeitende Angehörige … und vorherige Betriebsinhaber stehen den Mitgliedern … gleich`) | `helpForMembers` |
| `help_within_statutory_scope` | BOOL | Nr. 2 `im Rahmen ihres satzungsmäßigen Aufgabenbereichs` | `helpWithinStatutoryScope` |
| `provided_by_licensed_person` | BOOL | Nr. 3 `durch Personen, die nach § 44 Absatz 1 oder 3 über die Berechtigung zum Führen der Bezeichnung „Landwirtschaftliche Buchstelle“ verfügen` | `providedByLicensedPerson` |
| `excluded_business_or_freelance_income` | BOOL | Abs. 2 Satz 1 `soweit für die Mitglieder … Einkünfte aus Gewerbebetrieb oder aus selbständiger Arbeit zu ermitteln sind` and Satz 2 `Satz 1 gilt nicht, wenn es sich … um übliche Nebeneinkünfte … handelt` (the exception is folded into this element) | `excludedBusinessOrFreelanceIncome` |

No element is an integer: the slice states no amount, period or count for this subsection. The element `excluded_business_or_freelance_income` is one BOOL that is true only when income from trade or from self-employed work must be determined and the usual-side-income exception of Abs. 2 Satz 2 does not apply.

## Verdict rule

- **`Holds`:** the trigger holds, `help_for_members`, `help_within_statutory_scope` and `provided_by_licensed_person` hold, and `excluded_business_or_freelance_income` does not hold (`holds` = `all` of the four positive elements and `not` of the exclusion).
- **`Negated`:** the trigger holds but at least one Abs. 1 condition fails or the Abs. 2 exclusion applies. Example: `Negated` with the exclusion present (`factsExcluded`).
- **`Silent`:** the trigger fails. The association has no statutory tax-help task, so § 4a is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS4a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same association with all conditions met, `Holds`, versus the same association with the Abs. 2 exclusion present, `Negated`. Only `excluded_business_or_freelance_income` differs.
- `holds_requires_all_elements`: `Holds` forces every Abs. 1 condition and the absence of the exclusion.
- `silent_requires_no_task`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/party_a.json` (Verein von Land- und Forstwirten) and `seats/party_b.json` (Gegenseite, Berufskammer). Each seat question covers every alternative named in the slice for its element (both § 44 Abs. 1 and Abs. 3; both Gewerbebetrieb and selbständige Arbeit; members, contributing family members and former operators).

`tests/mirror_cases.json` holds eleven cases: six base cases (one `Holds`, three `Negated`, two `Silent`) and five isolated flips of the `Holds` vector C1 (trigger flip gives `Silent`, each other element flip gives `Negated`).

## Scope and limits

The verdict only states whether the Abs. 1 conditions and the Abs. 2 exclusion are met in the input facts. Abs. 2 applies `soweit` (to the extent that), so a partial exclusion for some members is not modelled: the element is a single truth value for the association. Abs. 3 and the other subsections of § 4a are not modelled. The verdict does not model how the facts are established, the content of the Satzung, or the consequences of a `Negated` verdict.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
