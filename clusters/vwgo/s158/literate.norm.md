# VwGO § 158 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 158, 210837, 211138, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Die Anfechtung der Entscheidung über die Kosten ist unzulässig, wenn nicht gegen die Entscheidung in der Hauptsache ein Rechtsmittel eingelegt wird.</P><P>(2) Ist eine Entscheidung in der Hauptsache nicht ergangen, so ist die Entscheidung über die Kosten unanfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled provisions: **§ 158 Abs. 1 and Abs. 2** together, as one rule on the admissibility of challenging a decision on costs (`Die Anfechtung der Entscheidung über die Kosten ist unzulässig, wenn nicht gegen die Entscheidung in der Hauptsache ein Rechtsmittel eingelegt wird.` and `Ist eine Entscheidung in der Hauptsache nicht ergangen, so ist die Entscheidung über die Kosten unanfechtbar.`). Both paragraphs are needed: each paragraph alone has only two conditions, which yields fewer than six distinct test vectors. The consequences (`unzulässig`, `unanfechtbar`) are not input elements; `Holds` means that the consequence applies.

Out of scope: the other provisions of § 158 are not in the pinned slice and are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `cost_challenged` (trigger) | BOOL | `Die Anfechtung der Entscheidung über die Kosten` (Abs. 1) | `costChallenged` |
| `main_decision_issued` | BOOL | `Ist eine Entscheidung in der Hauptsache nicht ergangen` (Abs. 2; the element is the positive form of this condition) | `mainDecisionIssued` |
| `main_appeal_filed` | BOOL | `gegen die Entscheidung in der Hauptsache ein Rechtsmittel eingelegt wird` (Abs. 1) | `mainAppealFiled` |

No element is an integer: the slice states no amount, period or count.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of the following holds: no decision in the main proceedings has been issued (Abs. 2), or no appeal has been filed against the decision in the main proceedings (Abs. 1). `holds` = `any` of `not main_decision_issued` and `not main_appeal_filed`.
- **`Negated`:** the trigger holds, a decision in the main proceedings has been issued, and an appeal has been filed against it.
- **`Silent`:** the trigger fails. No challenge of the decision on costs is in issue, so § 158 is not engaged.

Caveat on the element `main_decision_issued`: the flip from the `Holds` vector `(T,T,F)` to `(T,F,F)` gives `Holds`, not `Negated`. This is correct for the text, because with no main decision Abs. 2 applies regardless of any appeal. No choice of `Holds` base vector can give `Negated` for both non-trigger elements, since `Holds` requires that not both of them hold.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS158`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same challenge with a main decision and no appeal (`Holds`) versus the same challenge with a main decision and an appeal filed (`Negated`). Only `main_appeal_filed` differs.
- `holds_requires_trigger`: `Holds` forces `cost_challenged`.
- `holds_requires_not_both`: `Holds` forces that not both `main_decision_issued` and `main_appeal_filed` hold.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds seven cases with pairwise distinct inputs: `Holds` (no main decision; main decision without appeal; main decision with appeal filed), `Negated` (main decision and appeal filed), `Silent` (no challenge, with each combination of the other two elements).

## Scope and limits

The verdict only states whether the conditions of § 158 Abs. 1 and 2 are met in the input facts. It does not model when a decision in the main proceedings is issued, when a Rechtsmittel is filed or its timeliness, or which decisions count as Kostenentscheidungen.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
