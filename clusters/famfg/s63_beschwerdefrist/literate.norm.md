# FamFG § 63 Abs. 1 — Beschwerdefrist (einem Monat) (Formal Specification)

Formal specification of `FamFG § 63 Abs. 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides whether a Beschwerde was filed within the one-month period of § 63 Abs. 1 that the slice states. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition between the last day of the period and the day after it.

## Official Statutory Text (`§ 5 UrhG`)

### FamFG § 63 Abs. 1 — Beschwerdefrist
<!-- @ref(famfg, § 63 Abs. 1, 192890, 193018, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<P>(1) Die Beschwerde ist, soweit gesetzlich keine andere Frist bestimmt ist, binnen einer Frist von einem Monat einzulegen.</P>
```

## Inputs and Their Roles

The CLI tool `eval_famfg_2026` takes fifteen fields. Only the period end and the filing day feed the § 63 Abs. 1 verdict. The remaining fields are context for neighbouring provisions (§§ 17, 26, 61, 113 FamFG) and do not change the verdict.

| Field (CLI) | Role in this cluster | Lean field |
|---|---|---|
| `is_expedited_2w_63_2` | Scope gate: another period is set by law (`soweit gesetzlich keine andere Frist bestimmt ist`), so the one-month rule is not engaged | `isExpedited2w` |
| `notice_year`, `notice_month`, `notice_day` | Notice date (context; the period end is derived from it by the CLI calendar) | `noticeDay` (day count) |
| `filing_year`, `filing_month`, `filing_day` | Day of filing | `filingDay` (day count) |
| period end (CLI output `deadline_ymd`) | Last day of the one-month period | `periodEndDay` (day count) |
| `holiday_mask` | Calendar shift of the period end (context) | `holidayMask` |
| `is_family_dispute_113`, `is_pecuniary_matter_61`, `grievance_cents`, `leave_granted_61_2`, `remedy_instruction_valid_17_2` | Context for §§ 17, 61, 113 FamFG | context |
| `horty_pro_mask`, `horty_con_mask` | Precedent-query context (not part of § 63) | context |

## Three-Valued Verdict

- **`Holds`:** the one-month period applies (no other period is set by law) and the filing day is on or before the last day of the period.
- **`Negated`:** the one-month period applies and the filing day is after the last day of the period.
- **`Silent`:** the slice states the one-month period only where no other period is set by law. If `is_expedited_2w_63_2` is true, § 63 Abs. 1 is not engaged for that filing and the verdict is Silent. The other period is not stated in this slice and is not verified by this cluster.

## Calendar Scope

The slice does not state how the period end is computed from the notice date (month-end roll-over, weekend or holiday shift). The Lean model takes the period end as an input day count. The CLI computes it, and fixtures that depend on a calendar shift are labelled in `tests/mirror_cases.json`.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: filing on the last day of the period (`Holds`) versus filing one day later (`Negated`), with the filing day count rising by exactly one.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing Seats and Mirror Invariance

Two seats project onto the same `eval_famfg_2026` record: `seats/beschwerdefuehrer.json` (the party filing the Beschwerde) and `seats/beschwerdegegner.json` (the opposing party). Both map the same fifteen core fields under distinct terminology. `tests/mirror_cases.json` holds nine fixtures. `scripts/verify_mirror_seats.py` checks that both seats return identical CLI results.

## Contested Doctrine (*Streitstand*)

The slice does not settle how the one-month period is computed when the notice date falls at a month end or on a non-working day. This cluster takes the period end as a supplied input and does not decide that question. Recording any split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
