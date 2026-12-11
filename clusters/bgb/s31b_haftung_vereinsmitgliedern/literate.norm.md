# BGB § 31b — Haftung von Vereinsmitgliedern

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 31b, 61588, 62431, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Sind Vereinsmitglieder unentgeltlich für den Verein tätig oder erhalten sie für ihre Tätigkeit eine Vergütung, die 3 300 Euro jährlich nicht übersteigt, haften sie dem Verein für einen Schaden, den sie bei der Wahrnehmung der ihnen übertragenen satzungsgemäßen Vereinsaufgaben verursachen, nur bei Vorliegen von Vorsatz oder grober Fahrlässigkeit. § 31a Absatz 1 Satz 3 ist entsprechend anzuwenden.</P><P>(2) Sind Vereinsmitglieder nach Absatz 1 Satz 1 einem anderen zum Ersatz eines Schadens verpflichtet, den sie bei der Wahrnehmung der ihnen übertragenen satzungsgemäßen Vereinsaufgaben verursacht haben, so können sie von dem Verein die Befreiung von der Verbindlichkeit verlangen. Satz 1 gilt nicht, wenn die Vereinsmitglieder den Schaden vorsätzlich oder grob fahrlässig verursacht haben.</P></Content>
```

## Modelled subsection

This cluster models **§ 31b Abs. 2**: unpaid or low-paid members may demand release from liability to others, except for intentional or grossly negligent damage. Abs. 1 is left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("können sie von dem Verein die Befreiung von der Verbindlichkeit verlangen") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `vereinsmitglied` (trigger) | BOOL | "Sind Vereinsmitglieder" | Person is a member of the association (trigger) |
| `ersatzpflicht` (trigger) | BOOL | "einem anderen zum Ersatz eines Schadens verpflichtet" | Liable to a third party for damages (trigger) |
| `satzungsgemaesse_aufgabe` | BOOL | "bei der Wahrnehmung der ihnen übertragenen satzungsgemäßen Vereinsaufgaben verursacht haben" | Damage caused while performing delegated statutory association tasks |
| `verguetung_cent` | EUR_CENTS (0 to 100000000) | "unentgeltlich für den Verein tätig oder erhalten sie für ihre Tätigkeit eine Vergütung, die 3 300 Euro jährlich nicht übersteigt" | Annual remuneration in cents (0 = unpaid). Threshold `le 330000` (Abs. 1 Satz 1, referenced by Abs. 2). |
| `vorsatz_grob` | BOOL | "wenn die Vereinsmitglieder den Schaden vorsätzlich oder grob fahrlässig verursacht haben" | Exception: the damage was caused intentionally or by gross negligence. |

## Verdict rule

- **`Silent`:** the trigger (`vereinsmitglied` and `ersatzpflicht`) is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`satzungsgemaesse_aufgabe` and `verguetung_cent` ≤ 330000 and not `vorsatz_grob`) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `holds_requires_each_condition`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `boundary_witness` shows that moving `verguetung_cent` from 330000 to 330001, with all other elements equal, turns `Holds` into `Negated`. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 9 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/person.json` (Association member) and `seats/verein.json` (Association) map the same 5 core fields.

## Scope limits

- Only Abs. 2 is modelled; Abs. 1 is out of scope.
- Unpaid activity is modelled as remuneration 0.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
