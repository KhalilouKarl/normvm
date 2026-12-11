# VwGO § 94 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 94, 140112, 140550, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>Das Gericht kann, wenn die Entscheidung des Rechtsstreits ganz oder zum Teil von dem Bestehen oder Nichtbestehen eines Rechtsverhältnisses abhängt, das den Gegenstand eines anderen anhängigen Rechtsstreits bildet oder von einer Verwaltungsbehörde festzustellen ist, anordnen, daß die Verhandlung bis zur Erledigung des anderen Rechtsstreits oder bis zur Entscheidung der Verwaltungsbehörde auszusetzen sei.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 94** (the statute has no Absatz; the modelled rule is its single sentence, which is the only operative rule of the section). The sentence contains the Ermessensnorm `Das Gericht kann ... anordnen, daß die Verhandlung ... auszusetzen sei`. Its conditions are the dependency of the decision on a legal relationship and the place where that relationship is resolved.

Out of scope: the consequence (`anordnen, daß die Verhandlung ... auszusetzen sei`) and the duration of the suspension (`bis zur Erledigung des anderen Rechtsstreits oder bis zur Entscheidung der Verwaltungsbehörde`), which is the consequence, not an input. No other subsection exists in the slice.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `decision_depends_on_relation` (trigger) | BOOL | `wenn die Entscheidung des Rechtsstreits ganz oder zum Teil von dem Bestehen oder Nichtbestehen eines Rechtsverhältnisses abhängt` | `decisionDependsOnRelation` |
| `relation_in_other_pending_case` | BOOL | `das den Gegenstand eines anderen anhängigen Rechtsstreits bildet` | `relationInOtherPendingCase` |
| `relation_determined_by_authority` | BOOL | `oder von einer Verwaltungsbehörde festzustellen ist` | `relationDeterminedByAuthority` |

The two last elements are the two alternatives joined by `oder` in the slice (a pending dispute on the relationship, or a determination by an administrative authority). They are kept as separate Boolean elements so that each alternative can be tested on its own. No element is an integer: the slice states no amount, period or count.

## Verdict rule

- **`Holds`:** `decision_depends_on_relation` holds and at least one of `relation_in_other_pending_case` and `relation_determined_by_authority` holds (`holds` = `all` of the trigger and an `any` of the two alternatives).
- **`Negated`:** the trigger holds but neither alternative holds.
- **`Silent`:** the trigger fails. The decision does not depend on the legal relationship, so § 94 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS94`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the dependency is present and the pending-case alternative is present (`Holds`), versus the same dependency with that alternative absent and no authority alternative (`Negated`). Only `relation_in_other_pending_case` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_dependency`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Each seat asks one question per element, so both statutory alternatives are covered by their own seat question.

`tests/mirror_cases.json` holds seven pairwise distinct input vectors: three `Holds` (one per alternative and both together), one `Negated` (neither alternative), two `Silent` with the trigger absent, and two trigger-flip cases taken from `Holds` vectors. The isolated flip of `relation_determined_by_authority` from a `Holds` vector would reproduce the same input as the `Negated` case, so no separate case is listed for it.

## Scope and limits

The verdict only states whether the conditions of § 94 are met in the input facts. It does not model whether a dependency is in fact present, how a court assesses the dependency, the discretion (`kann`) exercised by the court, or the duration and procedural effects of a suspension.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
