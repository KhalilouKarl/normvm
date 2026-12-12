# ZPO § 148 — Aussetzung bei Vorgreiflichkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 148, 298230, 300014, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Das Gericht kann, wenn die Entscheidung des Rechtsstreits ganz oder zum Teil von dem Bestehen oder Nichtbestehen eines Rechtsverhältnisses abhängt, das den Gegenstand eines anderen anhängigen Rechtsstreits bildet oder von einer Verwaltungsbehörde festzustellen ist, anordnen, dass die Verhandlung bis zur Erledigung des anderen Rechtsstreits oder bis zur Entscheidung der Verwaltungsbehörde auszusetzen sei.</P><P>(2) Das Gericht kann ferner, wenn die Entscheidung des Rechtsstreits ganz oder zum Teil von dem Bestehen oder Nichtbestehen von Rechtsverhältnissen oder Rechtsfragen abhängt, die Gegenstand einer Verbandsklage nach dem Verbraucherrechtedurchsetzungsgesetz sind, auf Antrag des Klägers, der nicht Verbraucher oder nach diesem Gesetz einem Verbraucher gleichgestellt ist, anordnen, dass die Verhandlung bis zur rechtskräftigen Entscheidung oder sonstigen Erledigung des Verbandsklageverfahrens auszusetzen sei.</P><P>(3) Das Gericht kann, wenn eine für die Entscheidung des Rechtsstreits erhebliche Beweisfrage bereits Gegenstand einer schriftlichen Begutachtung durch einen in einem anderen Verfahren ernannten Sachverständigen ist, anordnen, dass die Verhandlung bis zur Vorlage des nach § 411a verwertbaren Gutachtens ausgesetzt wird.</P><P>(4) Das Gericht kann ferner, wenn die Entscheidung des Rechtsstreits von Rechtsfragen abhängt, die den Gegenstand eines bei dem Revisionsgericht anhängigen Leitentscheidungsverfahrens bilden, nach Anhörung der Parteien anordnen, dass die Verhandlung bis zur Erledigung des Leitentscheidungsverfahrens auszusetzen ist. Eine Aussetzung hat zu unterbleiben, wenn eine Partei der Aussetzung widerspricht und gewichtige Gründe hierfür glaubhaft macht. § 149 Absatz 2 gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 148 Abs. 1** (Aussetzung des Verfahrens bei Vorgreiflichkeit durch das Gericht). The operative sentence is the one beginning `Das Gericht kann, wenn die Entscheidung des Rechtsstreits ganz oder zum Teil von dem Bestehen oder Nichtbestehen eines Rechtsverhältnisses abhängt, …`. Its alternatives (`das den Gegenstand eines anderen anhängigen Rechtsstreits bildet` and `oder von einer Verwaltungsbehörde festzustellen ist`) are modelled as two Boolean elements.

Out of scope: Abs. 2 (Verbandsklage nach dem Verbraucherrechtedurchsetzungsgesetz, with its own party condition and application requirement), Abs. 3 (schriftliche Begutachtung nach § 411a), Abs. 4 (Leitentscheidungsverfahren, with hearing and objection rules). The consequence of Abs. 1 (`anordnen, dass die Verhandlung … auszusetzen sei`) is not an input element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `decision_depends_on_legal_relation` (trigger) | BOOL | `die Entscheidung des Rechtsstreits ganz oder zum Teil von dem Bestehen oder Nichtbestehen eines Rechtsverhältnisses abhängt` | `dependsOnLegalRelation` |
| `subject_of_other_pending_dispute` | BOOL | `das den Gegenstand eines anderen anhängigen Rechtsstreits bildet` (first alternative) | `subjectOfOtherPendingDispute` |
| `to_be_determined_by_authority` | BOOL | `oder von einer Verwaltungsbehörde festzustellen ist` (second alternative) | `toBeDeterminedByAuthority` |

No element is an integer: the operative sentence states no amount, period or count. The time limit and the phrase `bis zur Erledigung des anderen Rechtsstreits oder bis zur Entscheidung der Verwaltungsbehörde` describe the consequence and are not modelled as inputs.

## Verdict rule

`holds` = `all` of the trigger and `any` of the two alternatives.

- **`Holds`:** the trigger holds and at least one alternative holds (`subject_of_other_pending_dispute` or `to_be_determined_by_authority`).
- **`Negated`:** the trigger holds but neither alternative holds.
- **`Silent`:** the trigger fails. The decision does not depend on the legal relationship, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS148`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the first alternative flipped from present to absent, with the trigger held: `factsHoldsPending` (Holds) versus `factsNegated` (Negated).
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_dependence`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Each seat has one question per element, and both alternatives of Abs. 1 are covered by their own question.

`tests/mirror_cases.json` holds six cases: `Holds` with both alternatives, `Holds` with only the first, `Holds` with only the second, `Negated` (no alternative), `Silent` (trigger flipped from the first-alternative `Holds` vector), and `Silent` with nothing present. The isolated flip of `subject_of_other_pending_dispute` from its `Holds` vector and the isolated flip of `to_be_determined_by_authority` from its `Holds` vector both give the vector `Negated` (no alternative); that vector is listed once as `ZPO148-C4`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model whether a court grants a suspension (the `kann` is discretionary and is not an element), the other subsections of § 148, or the procedural effect of a suspension.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
