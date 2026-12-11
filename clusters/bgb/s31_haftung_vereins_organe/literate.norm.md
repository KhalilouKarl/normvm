# BGB § 31 — Haftung des Vereins für Organe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 31, 59766, 60077, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>Der Verein ist für den Schaden verantwortlich, den der Vorstand, ein Mitglied des Vorstands oder ein anderer verfassungsmäßig berufener Vertreter durch eine in Ausführung der ihm zustehenden Verrichtungen begangene, zum Schadensersatz verpflichtende Handlung einem Dritten zufügt.</P></Content>
```

## Modelled subsection

This cluster models **§ 31**: the association is responsible for damage caused to a third party by its board or another constitutionally appointed representative through an act obliging to compensation committed in carrying out their functions.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("Der Verein ist für den Schaden verantwortlich") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `organ_handelt` (trigger) | BOOL | "der Vorstand, ein Mitglied des Vorstands oder ein anderer verfassungsmäßig berufener Vertreter" | The acting person is the board, a board member or another constitutionally appointed representative. If false the verdict is `Silent`. |
| `in_ausfuehrung` | BOOL | "in Ausführung der ihm zustehenden Verrichtungen" | The act was committed in carrying out the representative's functions. |
| `ersatzpflichtige_handlung` | BOOL | "zum Schadensersatz verpflichtende Handlung" | The act obliges to pay damages. |
| `dritter_geschaedigt` | BOOL | "einem Dritten zufügt" | The damage is inflicted on a third party. |

## Verdict rule

- **`Silent`:** the trigger `organ_handelt` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`in_ausfuehrung` and `ersatzpflichtige_handlung` and `dritter_geschaedigt`) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `holds_requires_each_condition`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/dritter.json` (Third party) and `seats/verein.json` (Association) map the same 4 core fields.

## Scope limits

- Only § 31 is modelled.
- Whether the act actually obliges to compensation is taken as a stated fact.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
