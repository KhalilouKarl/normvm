# AktG § 71a — Umgehungsgeschäfte

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 71a, 141558, 143056, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Ein Rechtsgeschäft, das die Gewährung eines Vorschusses oder eines Darlehens oder die Leistung einer Sicherheit durch die Gesellschaft an einen anderen zum Zweck des Erwerbs von Aktien dieser Gesellschaft zum Gegenstand hat, ist nichtig. Dies gilt nicht für Rechtsgeschäfte im Rahmen der laufenden Geschäfte von Kreditinstituten, von Finanzdienstleistungsinstituten oder von Wertpapierinstituten sowie für die Gewährung eines Vorschusses oder eines Darlehens oder für die Leistung einer Sicherheit zum Zweck des Erwerbs von Aktien durch Arbeitnehmer der Gesellschaft oder eines mit ihr verbundenen Unternehmens; auch in diesen Fällen ist das Rechtsgeschäft jedoch nichtig, wenn die Gesellschaft im Zeitpunkt des Erwerbs eine Rücklage in Höhe der Aufwendungen für den Erwerb nicht bilden könnte, ohne das Grundkapital oder eine nach Gesetz oder Satzung zu bildende Rücklage zu mindern, die nicht zur Zahlung an die Aktionäre verwandt werden darf. Satz 1 gilt zudem nicht für Rechtsgeschäfte bei Bestehen eines Beherrschungs- oder Gewinnabführungsvertrags (§ 291).</P><P>(2) Nichtig ist ferner ein Rechtsgeschäft zwischen der Gesellschaft und einem anderen, nach dem dieser berechtigt oder verpflichtet sein soll, Aktien der Gesellschaft für Rechnung der Gesellschaft oder eines abhängigen oder eines in ihrem Mehrheitsbesitz stehenden Unternehmens zu erwerben, soweit der Erwerb durch die Gesellschaft gegen § 71 Abs. 1 oder 2 verstoßen würde.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 71a Abs. 1** (nichtiges Rechtsgeschäft über Vorschuss, Darlehen oder Sicherheit zum Erwerb von Aktien der Gesellschaft). Satz 1 carries the rule (`Ein Rechtsgeschäft, das die Gewährung eines Vorschusses oder eines Darlehens oder die Leistung einer Sicherheit durch die Gesellschaft an einen anderen zum Zweck des Erwerbs von Aktien dieser Gesellschaft zum Gegenstand hat`). Satz 2 (`Dies gilt nicht für Rechtsgeschäfte im Rahmen der laufenden Geschäfte von Kreditinstituten ...`, with the reserve proviso `auch in diesen Fällen ... wenn die Gesellschaft ... eine Rücklage ... nicht bilden könnte`) and Satz 3 (`Satz 1 gilt zudem nicht für Rechtsgeschäfte bei Bestehen eines Beherrschungs- oder Gewinnabführungsvertrags (§ 291).`) are modelled as the exception conditions. The consequence `ist nichtig` is not an input element; `Holds` means that the consequence applies.

Out of scope: **Abs. 2** (Rechtsgeschäft über den Erwerb von Aktien für Rechnung der Gesellschaft, Verstoß gegen § 71 Abs. 1 oder 2). The content of § 71 Abs. 1 and 2 appears only as a cross-reference and is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `loan_or_security_by_company` (trigger) | BOOL | `ein Rechtsgeschäft, das die Gewährung eines Vorschusses oder eines Darlehens oder die Leistung einer Sicherheit durch die Gesellschaft an einen anderen ... zum Gegenstand hat` | `loanOrSecurityByCompany` |
| `purpose_acquire_company_shares` | BOOL | `zum Zweck des Erwerbs von Aktien dieser Gesellschaft` | `purposeAcquireCompanyShares` |
| `control_or_profit_transfer_agreement` | BOOL | `Satz 1 gilt zudem nicht für Rechtsgeschäfte bei Bestehen eines Beherrschungs- oder Gewinnabführungsvertrags (§ 291)` | `controlOrProfitTransferAgreement` |
| `exception_privileged_business_or_employee` | BOOL | `Dies gilt nicht für Rechtsgeschäfte im Rahmen der laufenden Geschäfte von Kreditinstituten, von Finanzdienstleistungsinstituten oder von Wertpapierinstituten sowie für ... Erwerb von Aktien durch Arbeitnehmer der Gesellschaft oder eines mit ihr verbundenen Unternehmens` | `exceptionPrivilegedBusinessOrEmployee` |
| `reserve_not_formable_without_capital_reduction` | BOOL | `wenn die Gesellschaft im Zeitpunkt des Erwerbs eine Rücklage in Höhe der Aufwendungen für den Erwerb nicht bilden könnte, ohne das Grundkapital oder eine nach Gesetz oder Satzung zu bildende Rücklage zu mindern, die nicht zur Zahlung an die Aktionäre verwandt werden darf` | `reserveNotFormableWithoutCapitalReduction` |

No element is an integer: the slice states no amount, period or count. The `Rücklage` in the reserve condition is a balance-sheet concept described only qualitatively, so it is a Boolean fact.

The `exception_privileged_business_or_employee` element combines the two alternatives of Satz 2 Halbsatz 1 (credit and financial services ordinary business, and employee share purchase) into one Boolean, because both alternatives have the same legal effect: they lift the Satz 1 prohibition, subject to the reserve proviso.

## Verdict rule

Let `T` = trigger, `P` = `purpose_acquire_company_shares`, `C` = `control_or_profit_transfer_agreement`, `E` = `exception_privileged_business_or_employee`, `R` = `reserve_not_formable_without_capital_reduction`.

- **`Holds`:** `T` and `P` hold, `C` does not hold, and either `E` does not hold or `R` holds (`holds` = `all` of `T`, `P`, `not C`, and `any` of `not E`, `R`).
- **`Negated`:** the trigger holds but `P` fails, or `C` holds, or `E` holds and `R` does not hold.
- **`Silent`:** the trigger fails. No loan, advance or security is granted by the company to another, so § 71a Abs. 1 is not engaged.

Reading note (interpretation, flagged): the text of Satz 3 excludes Satz 1 for contracts with a control or profit transfer agreement. The model therefore treats `C` as removing the prohibition completely, and the Satz 2 reserve proviso (`auch in diesen Fällen`) is read as applying only to the Satz 2 exception cases, not to control-agreement cases. A different reading would change the verdict for an input with `C` true, `E` true and `R` false.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS71a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same transaction with the Satz 2 exception present and the reserve condition present gives `Holds`; with the reserve condition absent it gives `Negated`. Only `reserve_not_formable_without_capital_reduction` differs.
- `holds_requires_all_elements`: `Holds` forces `T`, `P`, the absence of `C`, and `not E or R`.
- `silent_requires_no_loan`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/gesellschaft.json` (leistende Gesellschaft) and `seats/vertragspartner.json` (Empfänger der Leistung). Each element's seat question covers every alternative named in the slice for that element (three grant types, both control and profit transfer agreements, both Satz 2 alternatives, and the reserve condition with both kinds of reserve).

`tests/mirror_cases.json` holds nine cases: two `Holds`, two `Silent` base cases, `Negated` with a single purpose failure, `Negated` with multiple failures, and one isolated flip per element from a `Holds` vector. The loan flip gives `Silent`. The purpose and control flips give `Negated`. The exception flip and the reserve flip both start from a different `Holds` vector but produce the same input vector, so one case covers both.

## Scope and limits

The verdict only states whether the conditions of § 71a Abs. 1 are met in the input facts. It does not model how the facts are established, whether a transaction is a Rechtsgeschäft in the sense of civil law, the consequences of nullity (for example, restitution), the amount of any reserve, or the content of § 71 Abs. 1 and 2 and Abs. 2 of § 71a.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
