# EStG § 4b — Direktversicherung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 4b, 177770, 178557, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P> <SUP class="Rec">1</SUP>Der Versicherungsanspruch aus einer Direktversicherung, die von einem Steuerpflichtigen aus betrieblichem Anlass abgeschlossen wird, ist dem Betriebsvermögen des Steuerpflichtigen nicht zuzurechnen, soweit am Schluss des Wirtschaftsjahres hinsichtlich der Leistungen des Versicherers die Person, auf deren Leben die Lebensversicherung abgeschlossen ist, oder ihre Hinterbliebenen bezugsberechtigt sind. <SUP class="Rec">2</SUP>Das gilt auch, wenn der Steuerpflichtige die Ansprüche aus dem Versicherungsvertrag abgetreten oder beliehen hat, sofern er sich der bezugsberechtigten Person gegenüber schriftlich verpflichtet, sie bei Eintritt des Versicherungsfalls so zu stellen, als ob die Abtretung oder Beleihung nicht erfolgt wäre.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 4b Abs. 1** (Versicherungsanspruch aus einer Direktversicherung ist dem Betriebsvermögen nicht zuzurechnen). Satz 1 carries the conditions of the rule. Satz 2 (`Das gilt auch, wenn …`) extends the rule to the case of an assignment or pledge, under a written commitment. Abs. 2 and later subsections are out of scope and not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `direct_insurance_business_occasion` (trigger) | BOOL | `Der Versicherungsanspruch aus einer Direktversicherung, die von einem Steuerpflichtigen aus betrieblichem Anlass abgeschlossen wird` (Satz 1) | `directInsuranceBusinessOccasion` |
| `beneficiary_at_year_end` | BOOL | `soweit am Schluss des Wirtschaftsjahres hinsichtlich der Leistungen des Versicherers die Person, auf deren Leben die Lebensversicherung abgeschlossen ist, oder ihre Hinterbliebenen bezugsberechtigt sind` (Satz 1) | `beneficiaryAtYearEnd` |
| `assigned_or_pledged` | BOOL | `wenn der Steuerpflichtige die Ansprüche aus dem Versicherungsvertrag abgetreten oder beliehen hat` (Satz 2) | `assignedOrPledged` |
| `written_commitment_to_beneficiary` | BOOL | `sofern er sich der bezugsberechtigten Person gegenüber schriftlich verpflichtet, sie bei Eintritt des Versicherungsfalls so zu stellen, als ob die Abtretung oder Beleihung nicht erfolgt wäre` (Satz 2) | `writtenCommitmentToBeneficiary` |

No element is an integer: the slice states no amount, period or count. The consequence (`ist dem Betriebsvermögen … nicht zuzurechnen`) is not an input element. `Holds` means that the consequence of Satz 1 applies. The Satz 1 phrase `die Person, auf deren Leben die Lebensversicherung abgeschlossen ist, oder ihre Hinterbliebenen` is one element with two alternatives, the insured person and the survivors.

**Reading of Satz 2 used here (flagged as an interpretation):** Satz 2 is modelled as an extension. The beneficiary condition of Satz 1 stays required. An assignment or pledge does not by itself defeat the rule, but the rule is only confirmed for that case if the written commitment is given. The text does not say what follows where an assignment or pledge exists and the commitment is absent. The model reads this as no longer falling under Satz 2, and therefore `Negated`.

## Verdict rule

- **`Holds`:** `direct_insurance_business_occasion` and `beneficiary_at_year_end` hold, and either `assigned_or_pledged` does not hold or `written_commitment_to_beneficiary` holds (`holds` = `all` of the trigger, the beneficiary condition, and `any` of `not assigned_or_pledged` and `written_commitment_to_beneficiary`).
- **`Negated`:** the trigger holds but the beneficiary condition fails, or an assignment or pledge exists without the written commitment.
- **`Silent`:** the trigger fails. The contract was not concluded on business grounds, so Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS4b`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the business-occasion contract with the beneficiary condition met, `Holds`, versus the same contract with the beneficiary condition absent, `Negated`. Only `beneficiary_at_year_end` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the beneficiary condition, and the Satz 2 disjunction.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/steuerpflichtiger.json` (Steuerpflichtiger) and `seats/finanzamt.json` (Finanzamt). Each seat question for `beneficiary_at_year_end` and `assigned_or_pledged` names both statutory alternatives. `tests/mirror_cases.json` holds seven cases: two `Holds` vectors, `Negated` (missing beneficiary; assignment without commitment; missing beneficiary with commitment), `Silent` (trigger absent, and all false). The isolated flip of `written_commitment_to_beneficiary` from the second `Holds` vector gives the same input as the assignment-without-commitment case (`ESTG4B-C5`), which is therefore listed once.

## Scope and limits

The verdict only states whether the conditions of Satz 1 and Satz 2 are met in the input facts. It does not model the computation of Wirtschaftsjahr end dates, the content of the insurance contract, the attribution of the claim in the balance sheet, or the tax consequences of such attribution. Abs. 2 and later are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
