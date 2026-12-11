# BGB § 53 — Schadensersatzpflicht der Liquidatoren

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 53, 78364, 78746, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>Liquidatoren, welche die ihnen nach dem § 42 Abs. 2 und den §§ 50, 51 und 52 obliegenden Verpflichtungen verletzen oder vor der Befriedigung der Gläubiger Vermögen den Anfallberechtigten ausantworten, sind, wenn ihnen ein Verschulden zur Last fällt, den Gläubigern für den daraus entstehenden Schaden verantwortlich; sie haften als Gesamtschuldner.</P></Content>
```

## Modelled subsection

This cluster models **§ 53** only: liquidators who breach the duties under § 42 Abs. 2 and §§ 50, 51, 52 or hand over assets to the beneficiaries before the creditors are satisfied are liable to the creditors for the resulting damage if they are at fault. The joint-and-several liability and the amount of damage are left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("den Gläubigern für den daraus entstehenden Schaden verantwortlich") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `pflichtverletzung` (trigger) | BOOL | "welche die ihnen nach dem § 42 Abs. 2 und den §§ 50, 51 und 52 obliegenden Verpflichtungen verletzen" | First alternative of the trigger. If both alternatives are false the verdict is `Silent`. |
| `ausantwortung_vor_befriedigung` (trigger) | BOOL | "vor der Befriedigung der Gläubiger Vermögen den Anfallberechtigten ausantworten" | Second alternative of the trigger. |
| `verschulden` | BOOL | "wenn ihnen ein Verschulden zur Last fällt" | Fault condition. If false (with a trigger) the verdict is `Negated`. |

## Verdict rule

- **`Silent`:** the trigger (`pflichtverletzung` or `ausantwortung_vor_befriedigung`) is false. The norm is not engaged.
- **`Holds`:** the trigger is true and `verschulden` is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/glaeubiger.json` (Creditor) and `seats/liquidator.json` (Liquidator) map the same 3 core fields.

## Scope limits

- Only the liability to creditors is modelled; joint-and-several liability is out of scope.
- The verdict does not quantify the damage.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
