# BGB § 31a — Haftung von Organmitgliedern und besonderen Vertretern

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 31a, 60360, 61329, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Sind Organmitglieder oder besondere Vertreter unentgeltlich tätig oder erhalten sie für ihre Tätigkeit eine Vergütung, die 3 300 Euro jährlich nicht übersteigt, haften sie dem Verein für einen bei der Wahrnehmung ihrer Pflichten verursachten Schaden nur bei Vorliegen von Vorsatz oder grober Fahrlässigkeit. Satz 1 gilt auch für die Haftung gegenüber den Mitgliedern des Vereins. Ist streitig, ob ein Organmitglied oder ein besonderer Vertreter einen Schaden vorsätzlich oder grob fahrlässig verursacht hat, trägt der Verein oder das Vereinsmitglied die Beweislast.</P><P>(2) Sind Organmitglieder oder besondere Vertreter nach Absatz 1 Satz 1 einem anderen zum Ersatz eines Schadens verpflichtet, den sie bei der Wahrnehmung ihrer Pflichten verursacht haben, so können sie von dem Verein die Befreiung von der Verbindlichkeit verlangen. Satz 1 gilt nicht, wenn der Schaden vorsätzlich oder grob fahrlässig verursacht wurde.</P></Content>
```

## Modelled subsection

This cluster models **§ 31a Abs. 2**: unpaid or low-paid organ members or special representatives may demand release from liability to others, except for intentional or grossly negligent damage. Abs. 1 is left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("können sie von dem Verein die Befreiung von der Verbindlichkeit verlangen") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `organ_oder_vertreter` (trigger) | BOOL | "Sind Organmitglieder oder besondere Vertreter" | Person is a board member or special representative (trigger) |
| `ersatzpflicht` (trigger) | BOOL | "einem anderen zum Ersatz eines Schadens verpflichtet" | Liable to a third party for damages (trigger) |
| `bei_pflichtwahrnehmung` | BOOL | "den sie bei der Wahrnehmung ihrer Pflichten verursacht haben" | Damage caused while performing their duties |
| `verguetung_cent` | EUR_CENTS (0 to 100000000) | "unentgeltlich tätig oder erhalten sie für ihre Tätigkeit eine Vergütung, die 3 300 Euro jährlich nicht übersteigt" | Annual remuneration in cents (0 = unpaid). Threshold `le 330000` (Abs. 1 Satz 1, referenced by Abs. 2: "nach Absatz 1 Satz 1"). |
| `vorsatz_grob` | BOOL | "Satz 1 gilt nicht, wenn der Schaden vorsätzlich oder grob fahrlässig verursacht wurde" | Exception: the damage was caused intentionally or by gross negligence. |

## Verdict rule

- **`Silent`:** the trigger (`organ_oder_vertreter` and `ersatzpflicht`) is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`bei_pflichtwahrnehmung` and `verguetung_cent` ≤ 330000 and not `vorsatz_grob`) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `holds_requires_each_condition`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `boundary_witness` shows that moving `verguetung_cent` from 330000 to 330001, with all other elements equal, turns `Holds` into `Negated`. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 9 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/person.json` (Organ member or special representative) and `seats/verein.json` (Association) map the same 5 core fields.

## Scope limits

- Only Abs. 2 is modelled; Abs. 1 is out of scope.
- Unpaid activity is modelled as remuneration 0.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
