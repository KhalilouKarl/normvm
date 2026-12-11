# EStG § 4c — Zuwendungen an Pensionskassen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 4c, 178815, 179760, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Zuwendungen an eine Pensionskasse dürfen von dem Unternehmen, das die Zuwendungen leistet (Trägerunternehmen), als Betriebsausgaben abgezogen werden, soweit sie auf einer in der Satzung oder im Geschäftsplan der Kasse festgelegten Verpflichtung oder auf einer Anordnung der Versicherungsaufsichtsbehörde beruhen oder der Abdeckung von Fehlbeträgen bei der Kasse dienen. <SUP class="Rec">2</SUP>Soweit die allgemeinen Versicherungsbedingungen und die fachlichen Geschäftsunterlagen im Sinne des § 219 Absatz 3 Nummer 1 Buchstabe b des Versicherungsaufsichtsgesetzes nicht zum Geschäftsplan gehören, gelten diese als Teil des Geschäftsplans.</P><P>(2) Zuwendungen im Sinne des Absatzes 1 dürfen als Betriebsausgaben nicht abgezogen werden, soweit die Leistungen der Kasse, wenn sie vom Trägerunternehmen unmittelbar erbracht würden, bei diesem nicht betrieblich veranlasst wären.</P></Content>
```

## Tatbestand → elements

Modelled rule: **§ 4c Abs. 1 Satz 1 together with the Abs. 2 limit** (Abzug als Betriebsausgaben). Abs. 1 Satz 1 says when the Trägerunternehmen's contribution may be deducted; Abs. 2 says the deduction is excluded to the extent the fund's benefits would not be operationally motivated if provided directly by the employer. Both are read as one deduction rule because Abs. 2 refers back to "Zuwendungen im Sinne des Absatzes 1".

Out of scope: Abs. 1 Satz 2 (the fiction that the general insurance conditions and technical business documents form part of the business plan, which refers to § 219 Abs. 3 Nr. 1 Buchst. b VAG as a cross-reference only). The apportionment word "soweit" is modelled as a whole-contribution Boolean, not as a share of an amount; the slice states no amount, rate or period, so no integer element is used.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `contribution_to_pensionskasse` (trigger) | BOOL | `Zuwendungen an eine Pensionskasse dürfen von dem Unternehmen, das die Zuwendungen leistet (Trägerunternehmen)` (Abs. 1 Satz 1) | `contributionToPensionskasse` |
| `contribution_qualifying_basis` | BOOL | `soweit sie auf einer in der Satzung oder im Geschäftsplan der Kasse festgelegten Verpflichtung oder auf einer Anordnung der Versicherungsaufsichtsbehörde beruhen oder der Abdeckung von Fehlbeträgen bei der Kasse dienen` (Abs. 1 Satz 1) | `contributionQualifyingBasis` |
| `benefits_not_business_motivated` | BOOL | `soweit die Leistungen der Kasse, wenn sie vom Trägerunternehmen unmittelbar erbracht würden, bei diesem nicht betrieblich veranlasst wären` (Abs. 2) | `benefitsNotBusinessMotivated` |

The three alternatives of `contribution_qualifying_basis` (Verpflichtung in Satzung oder Geschäftsplan; Anordnung der Versicherungsaufsichtsbehörde; Abdeckung von Fehlbeträgen) are kept in one element because they form one statutory condition joined by "oder". Both seats ask about all three.

The consequence (`als Betriebsausgaben abgezogen werden` / `nicht abgezogen werden`) is not an input element. `Holds` means that the deduction applies.

## Verdict rule

- **`Holds`:** `contribution_to_pensionskasse` holds, `contribution_qualifying_basis` holds, and `benefits_not_business_motivated` does not hold (`holds` = `all` of the two positive elements and `not` of the Abs. 2 element).
- **`Negated`:** the trigger holds but the qualifying basis is absent or the Abs. 2 condition applies.
- **`Silent`:** the trigger fails. No contribution to a Pensionskasse is made by the Trägerunternehmen, so § 4c is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS4c`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same contribution on a qualifying basis, `Holds`, versus the same contribution with the Abs. 2 condition present, `Negated`. Only `benefits_not_business_motivated` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the qualifying basis, and the absence of the Abs. 2 condition.
- `silent_requires_no_contribution`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/traegerunternehmen.json` (the employer) and `seats/finanzverwaltung.json` (the tax administration). `tests/mirror_cases.json` holds seven cases: `Holds`; `Negated` (no qualifying basis; Abs. 2 condition present; both failing); `Silent` (no contribution, with and without the other conditions); and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; each of the other two gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 4c Abs. 1 Satz 1 and Abs. 2 are met in the input facts. It does not model the amount deductible under "soweit", the contents of the fund's statutes or business plan, the supervisory order, the calculation of deficits, or any other tax provision that may limit Betriebsausgaben.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
