# EStG § 79 — Zulageberechtigte

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 79, 1357186, 1358602, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P><SUP class="Rec">1</SUP>Die in § 10a Absatz 1 genannten Personen haben Anspruch auf eine Altersvorsorgezulage (Zulage). <SUP class="Rec">2</SUP>Ist nur ein Ehegatte nach Satz 1 begünstigt, so ist auch der andere Ehegatte zulageberechtigt, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">beide Ehegatten nicht dauernd getrennt leben (§ 26 Absatz 1),</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">beide Ehegatten ihren Wohnsitz oder gewöhnlichen Aufenthalt in einem Mitgliedstaat der Europäischen Union oder einem Staat haben, auf den das Abkommen über den Europäischen Wirtschaftsraum anwendbar ist,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">ein auf den Namen des anderen Ehegatten lautender Altersvorsorgevertrag besteht,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">der andere Ehegatte zugunsten des Altersvorsorgevertrags nach Nummer 3 im jeweiligen Beitragsjahr mindestens 60 Euro geleistet hat und</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">die Auszahlungsphase des Altersvorsorgevertrags nach Nummer 3 noch nicht begonnen hat.</LA></DD></DL><SUP class="Rec">3</SUP>Satz 1 gilt entsprechend für die in § 10a Absatz 6 Satz 1 und 2 genannten Personen, sofern sie unbeschränkt steuerpflichtig sind oder für das Beitragsjahr nach § 1 Absatz 3 als unbeschränkt steuerpflichtig behandelt werden.</P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 79 Satz 2** (Zulageberechtigung des anderen Ehegatten, wenn nur ein Ehegatte nach Satz 1 begünstigt ist). Satz 1 (Anspruch der in § 10a Absatz 1 genannten Personen) is the basis of the spouse condition and is not modelled as an element. Satz 3 (Erstreckung auf die in § 10a Absatz 6 genannten Personen) is out of scope.

| Element id | Kind | Words of the slice | Lean argument |
|---|---|---|---|
| `only_one_spouse_beneficiary` (trigger) | BOOL | `Ist nur ein Ehegatte nach Satz 1 begünstigt` | 1 |
| `not_permanently_separated` | BOOL | `beide Ehegatten nicht dauernd getrennt leben (§ 26 Absatz 1)` (Nr. 1) | 2 |
| `both_eu_ewr_residence` | BOOL | `beide Ehegatten ihren Wohnsitz oder gewöhnlichen Aufenthalt in einem Mitgliedstaat der Europäischen Union oder einem Staat … Abkommen über den Europäischen Wirtschaftsraum …` (Nr. 2) | 3 |
| `other_spouse_contract_exists` | BOOL | `ein auf den Namen des anderen Ehegatten lautender Altersvorsorgevertrag besteht` (Nr. 3) | 4 |
| `other_spouse_contribution_cents` | EUR_CENTS | `der andere Ehegatte zugunsten des Altersvorsorgevertrags nach Nummer 3 im jeweiligen Beitragsjahr mindestens 60 Euro geleistet hat` (Nr. 4) | 5 (Int) |
| `payout_phase_not_begun` | BOOL | `die Auszahlungsphase des Altersvorsorgevertrags nach Nummer 3 noch nicht begonnen hat` (Nr. 5) | 6 |

The threshold `mindestens 60 Euro` is stated in the slice and is modelled as `ge(other_spouse_contribution_cents, 6000)`. The consequence `ist auch der andere Ehegatte zulageberechtigt` is not an input element: `Holds` means that the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds, Nr. 1 to Nr. 3 and Nr. 5 hold, and the contribution is at least 6000 EUR cents (`holds` = `all` of the five Boolean elements and `ge(contribution, 6000)`).
- **`Negated`:** the trigger holds but at least one condition fails, including a contribution below 6000 EUR cents.
- **`Silent`:** the trigger fails (`Satz 2` is not engaged, because both spouses or neither is the beneficiary under Satz 1).

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS79`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with contribution 6000 EUR cents (`Holds`) versus 5999 EUR cents (`Negated`). Only `other_spouse_contribution_cents` differs.
- `holds_requires_trigger`: `Holds` forces the trigger element.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same six core fields: `seats/antragsteller.json` (the spouse claiming the allowance for the other spouse) and `seats/zulagestelle.json` (the allowance office). The residence question covers both statutory alternatives (Mitgliedstaat der EU and Staat des EWR-Abkommens). `tests/mirror_cases.json` holds nine cases: `Holds` (C1), `Negated` with several failures (C2), `Silent` by trigger flip (C3) and an all-false `Silent` (C9), and one isolated flip per element from the `Holds` vector (C4 to C8, including the 5999 cent boundary in C7).

## Scope and limits

The verdict only states whether the conditions of § 79 Satz 2 are met in the input facts. It does not model the amount of the Zulage, the Beitragsjahr arithmetic, the status under § 10a Absatz 6, or the separate entitlement under Satz 1 and Satz 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
