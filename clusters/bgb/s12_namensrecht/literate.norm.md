# BGB § 12 — Namensrecht

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 12, 50781, 51175, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>Wird das Recht zum Gebrauch eines Namens dem Berechtigten von einem anderen bestritten oder wird das Interesse des Berechtigten dadurch verletzt, dass ein anderer unbefugt den gleichen Namen gebraucht, so kann der Berechtigte von dem anderen Beseitigung der Beeinträchtigung verlangen. Sind weitere Beeinträchtigungen zu besorgen, so kann er auf Unterlassung klagen.</P></Content>
```

## Modelled subsection

This cluster models **§ 12 Satz 1**: the entitled person may demand removal if the right to the name is disputed, or if their interest is violated by unauthorised use of the same name. Satz 2 (injunction) is left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("Beseitigung der Beeinträchtigung verlangen") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `recht_bestritten` (trigger) | BOOL | "Wird das Recht zum Gebrauch eines Namens dem Berechtigten von einem anderen bestritten" | Another person disputes the right to the name. |
| `gleicher_name_gebraucht` (trigger) | BOOL | "dass ein anderer unbefugt den gleichen Namen gebraucht" | Another person uses the same name (trigger) |
| `unbefugt` | BOOL | "unbefugt" | The use is unauthorised |
| `interesse_verletzt` | BOOL | "wird das Interesse des Berechtigten dadurch verletzt" | The interest of the entitled person is violated by the unauthorised use. |

## Verdict rule

- **`Silent`:** the trigger (`recht_bestritten` or `gleicher_name_gebraucht`) is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`recht_bestritten` or (`gleicher_name_gebraucht` and `unbefugt` and `interesse_verletzt`)) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 7 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/berechtigter.json` (Name holder) and `seats/anderer.json` (Other person) map the same 4 core fields.

## Scope limits

- Only Satz 1 is modelled.
- Who is entitled to the name is presupposed and not decided.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
