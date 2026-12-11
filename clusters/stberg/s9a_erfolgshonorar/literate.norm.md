# StBerG § 9a — Erfolgshonorar

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 9a, 92271, 94730, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Vereinbarungen, durch die eine Vergütung für eine Hilfeleistung in Steuersachen oder ihre Höhe vom Ausgang der Sache oder vom Erfolg der Tätigkeit abhängig gemacht wird oder nach denen der Steuerberater oder Steuerbevollmächtigte einen Teil der zu erzielenden Steuerermäßigung, Steuerersparnis oder Steuervergütung als Honorar erhält (Erfolgshonorar), sind unzulässig, soweit nachfolgend nichts anderes bestimmt ist. Vereinbarungen, durch die der Steuerberater oder Steuerbevollmächtigte sich verpflichtet, Gerichtskosten, Verwaltungskosten oder Kosten anderer Beteiligter zu tragen, sind unzulässig.</P><P>(2) Ein Erfolgshonorar darf nur für den Einzelfall und nur dann vereinbart werden, wenn der Auftraggeber bei verständiger Betrachtung ohne die Vereinbarung eines Erfolgshonorars von der Rechtsverfolgung abgehalten würde. Dabei darf für den Fall des Misserfolgs vereinbart werden, dass keine oder eine geringere als die gesetzliche Vergütung zu zahlen ist, wenn für den Erfolgsfall ein angemessener Zuschlag auf die gesetzliche Vergütung vereinbart wird.</P><P>(3) Die Vereinbarung bedarf der Textform. Sie muss als Vergütungsvereinbarung oder in vergleichbarer Weise bezeichnet werden, von anderen Vereinbarungen deutlich abgesetzt sein und darf nicht in der Vollmacht enthalten sein. Die Vereinbarung muss enthalten: <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>die voraussichtliche gesetzliche Vergütung und gegebenenfalls die erfolgsunabhängige vertragliche Vergütung, zu der der Steuerberater oder Steuerbevollmächtigte bereit wäre, den Auftrag zu übernehmen, sowie</LA></DD><DT>2.</DT><DD Font="normal"><LA>die Angabe, welche Vergütung bei Eintritt welcher Bedingungen verdient sein soll.</LA></DD></DL></P><P>(4) In der Vereinbarung sind außerdem die wesentlichen Gründe anzugeben, die für die Bemessung des Erfolgshonorars bestimmend sind. Ferner ist ein Hinweis aufzunehmen, dass die Vereinbarung keinen Einfluss auf die gegebenenfalls vom Auftraggeber zu zahlenden Gerichtskosten, Verwaltungskosten und die von ihm zu erstattenden Kosten anderer Beteiligter hat.</P><P>(5) Aus einer Vergütungsvereinbarung, die nicht den Anforderungen der Absätze 2 und 3 entspricht, kann der Steuerberater oder Steuerbevollmächtigte keine höhere als die gesetzliche Vergütung fordern. Die Vorschriften des bürgerlichen Rechts über die ungerechtfertigte Bereicherung bleiben unberührt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 9a Abs. 2 Satz 1** (Zulässigkeit eines Erfolgshonorars: nur für den Einzelfall und nur dann, wenn der Auftraggeber ohne die Vereinbarung von der Rechtsverfolgung abgehalten würde). Abs. 1 (Grundregel und Verbot), Abs. 2 Satz 2 (Vereinbarung für den Misserfolgsfall), Abs. 3 (Textform, Bezeichnung, Mindestinhalt), Abs. 4 (Begründung und Hinweis) und Abs. 5 (Rechtsfolgen bei Nichteinhaltung) are out of scope. Abs. 1 is used only to define the word `Erfolgshonorar` for the trigger.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `success_fee_agreement` (trigger) | BOOL | `Vereinbarungen, durch die eine Vergütung … vom Ausgang der Sache oder vom Erfolg der Tätigkeit abhängig gemacht wird … (Erfolgshonorar)` (Abs. 1, cross-referenced by `Ein Erfolgshonorar` in Abs. 2) | `successFeeAgreement` |
| `single_case_only` | BOOL | `Ein Erfolgshonorar darf nur für den Einzelfall … vereinbart werden` | `singleCaseOnly` |
| `client_deterred_without_fee` | BOOL | `wenn der Auftraggeber bei verständiger Betrachtung ohne die Vereinbarung eines Erfolgshonorars von der Rechtsverfolgung abgehalten würde` | `clientDeterredWithoutFee` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (a Erfolgshonorar darf nur ... vereinbart werden, i.e. the prohibition of Abs. 1 is lifted) is not an input element. `Holds` means that the conditions of Abs. 2 Satz 1 are met for the agreement; the trigger is the defining feature of a Erfolgshonorar.

## Verdict rule

- **`Holds`:** the trigger holds, `single_case_only` holds and `client_deterred_without_fee` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two conditions of Abs. 2 Satz 1 fails.
- **`Silent`:** the trigger fails. No Erfolgshonorar is agreed, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS9a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same agreement with both conditions met, `Holds`, versus the same agreement not limited to the individual case, `Negated`. Only `single_case_only` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions.
- `silent_requires_no_agreement`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/auftraggeber.json` (Auftraggeber) and `seats/steuerberater.json` (Steuerberater or Steuerbevollmächtigter). The trigger seat questions list every alternative of Abs. 1 (Ausgang der Sache, Erfolg der Tätigkeit, Anteil an der Steuerermäßigung, Steuerersparnis oder Steuervergütung). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (single failure, two variants), `Silent` (trigger absent, two variants), and `Negated` with both conditions failing. The isolated flips of each element from the `Holds` vector are covered by the single-failure and trigger-flip cases.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts. It does not model the content of the fee agreement beyond the three conditions, the formal requirements of Abs. 3, the Abs. 1 prohibition on cost assumption, the Hinweis of Abs. 4, or the consequences under Abs. 5. The concept of `Einzelfall` and the judgement `bei verständiger Betrachtung` are left to the reader of the facts and are not decided by the model.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
