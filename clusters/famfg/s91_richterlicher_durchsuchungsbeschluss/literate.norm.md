# FamFG § 91 — Richterlicher Durchsuchungsbeschluss

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 91, 228110, 228913, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Die Wohnung des Verpflichteten darf ohne dessen Einwilligung nur auf Grund eines richterlichen Beschlusses durchsucht werden. Dies gilt nicht, wenn der Erlass des Beschlusses den Erfolg der Durchsuchung gefährden würde.</P><P>(2) Auf die Vollstreckung eines Haftbefehls nach § 94 in Verbindung mit § 802g der Zivilprozessordnung ist Absatz 1 nicht anzuwenden.</P><P>(3) Willigt der Verpflichtete in die Durchsuchung ein oder ist ein Beschluss gegen ihn nach Absatz 1 Satz 1 ergangen oder nach Absatz 1 Satz 2 entbehrlich, haben Personen, die Mitgewahrsam an der Wohnung des Verpflichteten haben, die Durchsuchung zu dulden. Unbillige Härten gegenüber Mitgewahrsamsinhabern sind zu vermeiden.</P><P>(4) Der Beschluss nach Absatz 1 ist bei der Vollstreckung vorzulegen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 91 Abs. 1** (Durchsuchung der Wohnung des Verpflichteten ohne dessen Einwilligung nur auf Grund eines richterlichen Beschlusses). Sentence 1 carries the rule (`darf ohne dessen Einwilligung nur auf Grund eines richterlichen Beschlusses durchsucht werden`). Sentence 2 (`Dies gilt nicht, wenn der Erlass des Beschlusses den Erfolg der Durchsuchung gefährden würde.`) is the alternative exception and is modelled as the second alternative.

Out of scope: Abs. 2 (exception for the enforcement of an arrest warrant under § 94 in Verbindung mit § 802g ZPO), Abs. 3 (duty of co-possessors to tolerate the search), Abs. 4 (duty to present the order during enforcement). Abs. 2 would change the trigger and is therefore not modelled; the cross-reference to § 94 and § 802g ZPO is not expanded.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `search_without_consent` (trigger) | BOOL | `Die Wohnung des Verpflichteten darf ohne dessen Einwilligung … durchsucht werden` | `searchWithoutConsent` |
| `judicial_order_issued` | BOOL | `nur auf Grund eines richterlichen Beschlusses` | `judicialOrderIssued` |
| `order_would_endanger_success` | BOOL | `Dies gilt nicht, wenn der Erlass des Beschlusses den Erfolg der Durchsuchung gefährden würde` | `orderWouldEndangerSuccess` |

No element is an integer: the slice states no period, amount or count for this subsection. The consequence (the search being permitted) is not an input element. `Holds` means that the condition of Abs. 1 is met.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `judicial_order_issued` and `order_would_endanger_success` holds (`holds` = `all` of the trigger and `any` of the two alternatives).
- **`Negated`:** the trigger holds and neither alternative holds. The statute requires one of the two.
- **`Silent`:** the trigger fails. The dwelling is searched with consent, so Abs. 1 is not engaged.

Note on the two alternatives: they are disjunctive. From a `Holds` vector, flipping the one alternative that is the only true one yields `Negated`, but flipping an alternative that is already absent keeps the verdict `Holds`. The isolated flip of each alternative is therefore tested from a different `Holds` vector (see `tests/mirror_cases.json`); both flips reach the same `Negated` vector.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS91`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the search without consent under a judicial order, `Holds`, versus the same search with the judicial order absent and no endangerment, `Negated`. Only `judicial_order_issued` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one of the two alternatives.
- `silent_requires_no_search`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/verpflichteter.json` (Verpflichteter) and `seats/glaeubiger.json` (Gläubiger). Each seat asks about the trigger, about the judicial order and about the endangerment alternative of Satz 2. `tests/mirror_cases.json` holds six cases: three `Holds` vectors covering each alternative and both together, one `Negated` vector, and two `Silent` vectors (the trigger absent, and the trigger flipped from a `Holds` vector).

## Scope and limits

The verdict only states whether the condition of Abs. 1 is met in the input facts. It does not model how the facts are established, whether the judge's order is substantively sufficient, the procedure for the order, or the consequences of a search that is not covered by Abs. 1, including the duties in Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
