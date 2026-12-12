# ArbZG § 3 — Arbeitszeit der Arbeitnehmer

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(arbzg, § 3, 4256, 4566, 1bb557bc762742bbbdcd897feccb2db1b1d162ec81ea79902eaeedb5a000695e) -->
```xml-slice
<Content><P>Die werktägliche Arbeitszeit der Arbeitnehmer darf acht Stunden nicht überschreiten. Sie kann auf bis zu zehn Stunden nur verlängert werden, wenn innerhalb von sechs Kalendermonaten oder innerhalb von 24 Wochen im Durchschnitt acht Stunden werktäglich nicht überschritten werden.</P></Content>
```

## Modelled subsection

This cluster models **§ 3 Satz 2**: where the daily working time exceeds eight hours, it may be extended to at most ten hours only if the average of eight hours is not exceeded within six calendar months or within 24 weeks. Satz 1 is the plain limit and is left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("kann auf bis zu zehn Stunden nur verlängert werden") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `arbeitszeit_hundertstel` (trigger) | BPS (0 to 2400) | "Sie kann auf bis zu zehn Stunden nur verlängert werden" | Daily working time, hours x 100. Trigger is `gt 800`; holds requires `le 1000`. The BPS kind is used as a hundredths-of-an-hour scale (workaround), not as a percentage. |
| `ausgleich_sechs_monate` | BOOL | "innerhalb von sechs Kalendermonaten" | The average daily working time within six calendar months does not exceed eight hours. |
| `ausgleich_24_wochen` | BOOL | "innerhalb von 24 Wochen" | The average daily working time within 24 weeks does not exceed eight hours. |

## Verdict rule

- **`Silent`:** the trigger `arbeitszeit_hundertstel` > 800 is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`arbeitszeit_hundertstel` ≤ 1000 and (`ausgleich_sechs_monate` or `ausgleich_24_wochen`)) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `holds_requires_each_condition`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `boundary_witness` shows that moving `arbeitszeit_hundertstel` from 1000 to 1001, with all other elements equal, turns `Holds` into `Negated`. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 11 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/arbeitgeber.json` (Employer) and `seats/arbeitnehmer.json` (Employee) map the same 3 core fields.

## Scope limits

- Only Satz 2 is modelled; Satz 1 is the base limit.
- Collective-agreement and other derogations are out of scope.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
