# FamFG § 239 — Abänderung von Vergleichen und Urkunden

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 239, 413555, 414048, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Enthält ein Vergleich nach § 794 Abs. 1 Nr. 1 der Zivilprozessordnung oder eine vollstreckbare Urkunde eine Verpflichtung zu künftig fällig werdenden wiederkehrenden Leistungen, kann jeder Teil die Abänderung beantragen. Der Antrag ist zulässig, sofern der Antragsteller Tatsachen vorträgt, die die Abänderung rechtfertigen.</P><P>(2) Die weiteren Voraussetzungen und der Umfang der Abänderung richten sich nach den Vorschriften des bürgerlichen Rechts.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 239 Abs. 1** (Abänderung eines Vergleichs oder einer vollstreckbaren Urkunde mit wiederkehrenden Leistungen). Sentence 1 carries the instrument and the obligation condition. Sentence 2 (`Der Antrag ist zulässig, sofern …`) carries the condition on the facts presented by the applicant. Sentence 1 also contains the consequence (`kann jeder Teil die Abänderung beantragen`), which is not an input element.

Out of scope: **Abs. 2** (`Die weiteren Voraussetzungen und der Umfang der Abänderung richten sich nach den Vorschriften des bürgerlichen Rechts.`), which refers to the civil law and is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `instrument_settlement_or_deed` (trigger) | BOOL | `Enthält ein Vergleich nach § 794 Abs. 1 Nr. 1 der Zivilprozessordnung oder eine vollstreckbare Urkunde` | `instrumentSettlementOrDeed` |
| `recurring_future_obligation` | BOOL | `eine Verpflichtung zu künftig fällig werdenden wiederkehrenden Leistungen` | `recurringFutureObligation` |
| `facts_justify_change` | BOOL | `sofern der Antragsteller Tatsachen vorträgt, die die Abänderung rechtfertigen` | `factsJustifyChange` |

No element is an integer: the slice states no amount, period or count. The consequence (`kann jeder Teil die Abänderung beantragen`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `recurring_future_obligation` holds and `facts_justify_change` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the recurring obligation or the presented facts are absent.
- **`Silent`:** the trigger fails. The instrument is neither a settlement under § 794 Abs. 1 Nr. 1 ZPO nor an enforceable deed, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS239`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same instrument with the recurring obligation present and the facts presented, `Holds`, versus the same instrument without the presented facts, `Negated`. Only `facts_justify_change` differs.
- `holds_requires_all_elements`: `Holds` forces all three conditions.
- `silent_requires_no_instrument`: `Silent` is reached only when the instrument element is false.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). The instrument question in each seat names both statutory alternatives (Vergleich nach § 794 Abs. 1 Nr. 1 ZPO and vollstreckbare Urkunde).

`tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (multiple failures), `Silent` (no instrument), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, whether an application is substantively well-founded, the procedural effect of a modification, or the civil-law conditions referred to in Abs. 2.

Open point: the reading of sentence 2 (`Der Antrag ist zulässig, sofern …`) as a condition of Abs. 1 rather than as part of the consequence is modelled here as one condition. It is not resolved against case law in this artifact.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
