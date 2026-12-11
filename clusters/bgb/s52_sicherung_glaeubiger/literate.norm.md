# BGB § 52 — Sicherung für Gläubiger

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 52, 77665, 78097, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Meldet sich ein bekannter Gläubiger nicht, so ist der geschuldete Betrag, wenn die Berechtigung zur Hinterlegung vorhanden ist, für den Gläubiger zu hinterlegen.</P><P>(2) Ist die Berichtigung einer Verbindlichkeit zur Zeit nicht ausführbar oder ist eine Verbindlichkeit streitig, so darf das Vermögen den Anfallberechtigten nur ausgeantwortet werden, wenn dem Gläubiger Sicherheit geleistet ist.</P></Content>
```

## Modelled subsection

This cluster models **§ 52 Abs. 2** only: if settling a liability is currently not feasible or the liability is disputed, assets may be handed to the beneficiaries only if security is given to the creditor. Abs. 1 is left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("so darf das Vermögen den Anfallberechtigten nur ausgeantwortet werden, wenn dem Gläubiger Sicherheit geleistet ist") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `nicht_ausfuehrbar` (trigger) | BOOL | "Ist die Berichtigung einer Verbindlichkeit zur Zeit nicht ausführbar" | Settlement is not currently feasible. |
| `streitig` (trigger) | BOOL | "eine Verbindlichkeit streitig" | The liability is disputed. |
| `sicherheit_geleistet` | BOOL | "wenn dem Gläubiger Sicherheit geleistet ist" | Security has been given. |

## Verdict rule

- **`Silent`:** the trigger (`nicht_ausfuehrbar` or `streitig`) is false. The norm is not engaged.
- **`Holds`:** the trigger is true and `sicherheit_geleistet` is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/glaeubiger.json` (Creditor) and `seats/liquidatoren.json` (Liquidators) map the same 3 core fields.

## Scope limits

- Only Abs. 2 is modelled; Abs. 1 is out of scope.
- The verdict does not decide adequacy of the security.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
