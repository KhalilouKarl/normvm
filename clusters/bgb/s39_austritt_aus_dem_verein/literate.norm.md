# BGB § 39 — Austritt aus dem Verein

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 39, 67682, 67998, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Die Mitglieder sind zum Austritt aus dem Verein berechtigt.</P><P>(2) Durch die Satzung kann bestimmt werden, dass der Austritt nur am Schluss eines Geschäftsjahrs oder erst nach dem Ablauf einer Kündigungsfrist zulässig ist; die Kündigungsfrist kann höchstens zwei Jahre betragen.</P></Content>
```

## Modelled subsection

This cluster models **§ 39 Abs. 2** only: where the statutes set a notice period for leaving, it may be at most two years. The year-end option and the right to leave in Abs. 1 are left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("die Kündigungsfrist kann höchstens zwei Jahre betragen") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `kuendigungsfrist_bestimmt` (trigger) | BOOL | "erst nach dem Ablauf einer Kündigungsfrist" | The statutes make leaving permissible only after a notice period. If false the verdict is `Silent`. |
| `frist_monate` | ENUM (0 to 240) | "zwei Jahre" | Notice period in whole months. Threshold `le 24`. |

## Verdict rule

- **`Silent`:** the trigger `kuendigungsfrist_bestimmt` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and `frist_monate` ≤ 24 is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `boundary_witness` shows that moving `frist_monate` from 24 to 25, with all other elements equal, turns `Holds` into `Negated`. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/verein.json` (Association) and `seats/mitglied.json` (Leaving member) map the same 2 core fields.

## Scope limits

- Only the notice-period cap is modelled.
- The verdict does not decide whether the leaving itself is effective.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
