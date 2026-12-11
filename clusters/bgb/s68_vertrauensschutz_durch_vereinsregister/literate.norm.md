# BGB § 68 — Vertrauensschutz durch Vereinsregister

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 68, 87919, 88412, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>Wird zwischen den bisherigen Mitgliedern des Vorstands und einem Dritten ein Rechtsgeschäft vorgenommen, so kann die Änderung des Vorstands dem Dritten nur entgegengesetzt werden, wenn sie zur Zeit der Vornahme des Rechtsgeschäfts im Vereinsregister eingetragen oder dem Dritten bekannt ist. Ist die Änderung eingetragen, so braucht der Dritte sie nicht gegen sich gelten zu lassen, wenn er sie nicht kennt, seine Unkenntnis auch nicht auf Fahrlässigkeit beruht.</P></Content>
```

## Modelled subsection

This cluster models **§ 68 Satz 1 und 2** together: a change of the board can be set up against a third party who transacted with the former board members only if it was registered or known at the time of the transaction (Satz 1), and a registered change does not bind a third party whose unawareness is not negligent (Satz 2).

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("kann die Änderung des Vorstands dem Dritten nur entgegengesetzt werden") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `geschaeft_mit_bisherigem_vorstand` (trigger) | BOOL | "Wird zwischen den bisherigen Mitgliedern des Vorstands und einem Dritten ein Rechtsgeschäft vorgenommen" | If false the verdict is `Silent`. |
| `eingetragen` | BOOL | "zur Zeit der Vornahme des Rechtsgeschäfts im Vereinsregister eingetragen" | Change registered at the time of the transaction |
| `dem_dritten_bekannt` | BOOL | "dem Dritten bekannt ist" | Change known to the third party at the time of the transaction |
| `unkenntnis_fahrlaessig` | BOOL | "seine Unkenntnis auch nicht auf Fahrlässigkeit beruht" | Satz 2: a registered change does not bind an unaware third party whose unawareness is not negligent. Holds therefore needs knowledge, or registration plus negligent unawareness. |

## Verdict rule

- **`Silent`:** the trigger `geschaeft_mit_bisherigem_vorstand` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`dem_dritten_bekannt` or (`eingetragen` and `unkenntnis_fahrlaessig`)) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 7 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/dritter.json` (Third party) and `seats/verein.json` (Association) map the same 4 core fields.

## Scope limits

- Only Satz 1 is modelled; Satz 2 is out of scope.
- The verdict does not decide whether the board change itself was valid.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
