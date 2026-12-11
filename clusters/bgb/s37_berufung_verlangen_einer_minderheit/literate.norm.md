# BGB § 37 — Berufung auf Verlangen einer Minderheit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 37, 66308, 67010, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Die Mitgliederversammlung ist zu berufen, wenn der durch die Satzung bestimmte Teil oder in Ermangelung einer Bestimmung der zehnte Teil der Mitglieder die Berufung schriftlich unter Angabe des Zweckes und der Gründe verlangt.</P><P>(2) Wird dem Verlangen nicht entsprochen, so kann das Amtsgericht die Mitglieder, die das Verlangen gestellt haben, zur Berufung der Versammlung ermächtigen; es kann Anordnungen über die Führung des Vorsitzes in der Versammlung treffen. Zuständig ist das Amtsgericht, das für den Bezirk, in dem der Verein seinen Sitz hat, das Vereinsregister führt. Auf die Ermächtigung muss bei der Berufung der Versammlung Bezug genommen werden.</P></Content>
```

## Modelled subsection

This cluster models **§ 37 Abs. 1** only: the members' meeting must be convened when the statutory or, absent that, one tenth share of members demands it in writing stating purpose and reasons. The court authorisation of Abs. 2 is left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("Die Mitgliederversammlung ist zu berufen") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `verlangen_gestellt` (trigger) | BOOL | "die Berufung" | Members demand a meeting. If false the verdict is `Silent`. |
| `satzung_teil_bestimmt` | BOOL | "der durch die Satzung bestimmte Teil" | The statutes fix the required share. |
| `satzung_teil_bps` | BPS (0 to 10000) | "der durch die Satzung bestimmte Teil" | Required share in basis points. |
| `verlangende_bps` | BPS (0 to 10000) | "der zehnte Teil der Mitglieder" | Demanding members as share of all members, basis points; default threshold `ge 1000`. |
| `schriftlich` | BOOL | "schriftlich" | The demand is in writing. |
| `zweck_gruende` | BOOL | "unter Angabe des Zweckes und der Gründe" | Both purpose and reasons are stated. |

## Verdict rule

- **`Silent`:** the trigger `verlangen_gestellt` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (((`satzung_teil_bestimmt` and `verlangende_bps` ≥ `satzung_teil_bps`) or (not `satzung_teil_bestimmt` and `verlangende_bps` ≥ 1000)) and `schriftlich` and `zweck_gruende`) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `holds_requires_each_condition`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `boundary_witness` shows that moving `satzung_teil_bps` from 1000 to 1001, with all other elements equal, turns `Holds` into `Negated`. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 12 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/verein.json` (Association (board)) and `seats/minderheit.json` (Member minority) map the same 6 core fields.

## Scope limits

- Only Abs. 1 is modelled; Abs. 2 is out of scope.
- The verdict does not decide whether the demanding members are in fact members.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
