# FamFG § 185 — Wiederaufnahme des Verfahrens

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 185, 358408, 359385, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Der Restitutionsantrag gegen einen rechtskräftigen Beschluss, in dem über die Abstammung entschieden ist, ist auch statthaft, wenn ein Beteiligter ein neues Gutachten über die Abstammung vorlegt, das allein oder in Verbindung mit den im früheren Verfahren erhobenen Beweisen eine andere Entscheidung herbeigeführt haben würde.</P><P>(2) Der Antrag auf Wiederaufnahme kann auch von dem Beteiligten erhoben werden, der in dem früheren Verfahren obsiegt hat.</P><P>(3) Für den Antrag ist das Gericht ausschließlich zuständig, das im ersten Rechtszug entschieden hat; ist der angefochtene Beschluss von dem Beschwerdegericht oder dem Rechtsbeschwerdegericht erlassen, ist das Beschwerdegericht zuständig. Wird der Antrag mit einem Nichtigkeitsantrag oder mit einem Restitutionsantrag nach § 580 der Zivilprozessordnung verbunden, ist § 584 der Zivilprozessordnung anzuwenden.</P><P>(4) § 586 der Zivilprozessordnung ist nicht anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 185 Abs. 1 Satz 1** (Statthaftigkeit des Restitutionsantrags gegen einen rechtskräftigen Beschluss über die Abstammung, wenn ein neues Abstammungsgutachten eine andere Entscheidung herbeigeführt hätte). The consequence (`ist auch statthaft`) is not an input element; `Holds` means that the conditions of Abs. 1 Satz 1 are met.

Out of scope: Abs. 2 (who may apply, `der Beteiligte, der in dem früheren Verfahren obsiegt hat`), Abs. 3 (exclusive jurisdiction and the cross-references to § 580 and § 584 ZPO), and Abs. 4 (non-application of § 586 ZPO). These subsections are not modelled and no element is derived from them.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `new_paternity_opinion` (trigger) | BOOL | `wenn ein Beteiligter ein neues Gutachten über die Abstammung vorlegt` | `newPaternityOpinion` |
| `final_paternity_decision` | BOOL | `einen rechtskräftigen Beschluss, in dem über die Abstammung entschieden ist` | `finalPaternityDecision` |
| `different_outcome` | BOOL | `das allein oder in Verbindung mit den im früheren Verfahren erhobenen Beweisen eine andere Entscheidung herbeigeführt haben würde` | `differentOutcome` |

No element is an integer: the slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** the trigger `new_paternity_opinion` holds, `final_paternity_decision` holds and `different_outcome` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the other two conditions fails. Example: `Negated` with `final_paternity_decision` absent (`factsMultiFail`).
- **`Silent`:** the trigger fails. No new paternity opinion is submitted, so Abs. 1 Satz 1 is not engaged.

The element `different_outcome` carries the two statutory alternatives `allein` and `in Verbindung mit den im früheren Verfahren erhobenen Beweisen` in one Boolean. The seat questions name both alternatives.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS185`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application with all conditions met, `Holds`, versus the same application where `different_outcome` is absent, `Negated`. Only `different_outcome` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_opinion`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/gegenbeteiligter.json` (Gegenbeteiligter). `tests/mirror_cases.json` holds six distinct input vectors: `Holds`; `Silent` with no new opinion; `Negated` with the decision not final; `Negated` with no different outcome; `Negated` with multiple failures; and `Silent` with all elements absent. The isolated flips from the `Holds` vector are: trigger flip gives `Silent`, the other two flips give `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the counterfactual `different_outcome` is established, whether the application is timely, who may apply under Abs. 2, the jurisdiction under Abs. 3, or the procedural consequences of a decision.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
