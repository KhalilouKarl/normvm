# BGB § 33 — Satzungsänderung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 33, 64237, 64725, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Zu einem Beschluss, der eine Änderung der Satzung enthält, ist eine Mehrheit von drei Vierteln der abgegebenen Stimmen erforderlich. Zur Änderung des Zweckes des Vereins ist die Zustimmung aller Mitglieder erforderlich; die Zustimmung der nicht erschienenen Mitglieder muss in Textform erfolgen.</P><P>(2) Beruht die Rechtsfähigkeit des Vereins auf Verleihung, so ist zu jeder Änderung der Satzung die Genehmigung der zuständigen Behörde erforderlich.</P></Content>
```

## Modelled subsection

This cluster models **§ 33 Abs. 1 Satz 1** only: a resolution amending the statutes needs three quarters of the votes cast. Change of purpose (Satz 2) and approval (Abs. 2) are left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("ist eine Mehrheit von drei Vierteln der abgegebenen Stimmen erforderlich") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `aendert_satzung` (trigger) | BOOL | "Zu einem Beschluss, der eine Änderung der Satzung enthält" | The resolution amends the statutes. If false the verdict is `Silent`. |
| `ja_anteil_bps` | BPS (0 to 10000) | "drei Vierteln der abgegebenen Stimmen" | Yes votes as share of votes cast, in basis points. Threshold `ge 7500`. |

## Verdict rule

- **`Silent`:** the trigger `aendert_satzung` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and `ja_anteil_bps` ≥ 7500 is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `boundary_witness` shows that moving `ja_anteil_bps` from 7500 to 7499, with all other elements equal, turns `Holds` into `Negated`. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/verein.json` (Association) and `seats/mitglieder.json` (Members) map the same 2 core fields.

## Scope limits

- Only Satz 1 is modelled; Satz 2 (purpose change) and Abs. 2 (approval) are out of scope.
- The verdict does not decide on other validity requirements.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
