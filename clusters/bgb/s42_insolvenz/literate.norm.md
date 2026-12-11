# BGB § 42 — Insolvenz

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 42, 69595, 70686, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Der Verein wird durch die Eröffnung des Insolvenzverfahrens und mit Rechtskraft des Beschlusses, durch den die Eröffnung des Insolvenzverfahrens mangels Masse abgewiesen worden ist, aufgelöst. Wird das Verfahren auf Antrag des Schuldners eingestellt oder nach der Bestätigung eines Insolvenzplans, der den Fortbestand des Vereins vorsieht, aufgehoben, so kann die Mitgliederversammlung die Fortsetzung des Vereins beschließen. Durch die Satzung kann bestimmt werden, dass der Verein im Falle der Eröffnung des Insolvenzverfahrens als nicht rechtsfähiger Verein fortbesteht; auch in diesem Falle kann unter den Voraussetzungen des Satzes 2 die Fortsetzung als rechtsfähiger Verein beschlossen werden.</P><P>(2) Der Vorstand hat im Falle der Zahlungsunfähigkeit oder der Überschuldung die Eröffnung des Insolvenzverfahrens zu beantragen. Wird die Stellung des Antrags verzögert, so sind die Vorstandsmitglieder, denen ein Verschulden zur Last fällt, den Gläubigern für den daraus entstehenden Schaden verantwortlich; sie haften als Gesamtschuldner.</P></Content>
```

## Modelled subsection

This cluster models **§ 42 Abs. 2 Satz 1 and 2**: where the association is insolvent or over-indebted and the filing is delayed, board members at fault are liable to creditors. Abs. 1 is left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("so sind die Vorstandsmitglieder, denen ein Verschulden zur Last fällt, den Gläubigern für den daraus entstehenden Schaden verantwortlich") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `zahlungsunfaehig` (trigger) | BOOL | "im Falle der Zahlungsunfähigkeit" | The association is unable to pay. If neither this nor over-indebtedness holds the verdict is `Silent`. |
| `ueberschuldet` (trigger) | BOOL | "der Überschuldung" | The association is over-indebted. |
| `antrag_verzoegert` | BOOL | "Wird die Stellung des Antrags verzögert" | The filing is delayed. If false the verdict is `Silent`. |
| `verschulden` | BOOL | "denen ein Verschulden zur Last fällt" | The board member is at fault. |

## Verdict rule

- **`Silent`:** the trigger (`zahlungsunfaehig` or `ueberschuldet`) is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`antrag_verzoegert` and `verschulden`) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_all_elements`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/glaeubiger.json` (Creditors) and `seats/vorstand.json` (Board member) map the same 4 core fields.

## Scope limits

- Only Satz 2 is modelled; Satz 1 and Abs. 1 are out of scope.
- The verdict does not quantify the damage.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
