# ZVG § 17 — Zulässigkeit der Anordnung der Zwangsversteigerung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zvg, § 17, 17675, 18206, 110d2037c571f5ce3fe1fde1b1328e3ed4c809d89cb3967b09a18acc0fe2f167) -->
```xml-slice
<Content><P>(1) Die Zwangsversteigerung darf nur angeordnet werden, wenn der Schuldner als Eigentümer des Grundstücks eingetragen oder wenn er Erbe des eingetragenen Eigentümers ist.</P><P>(2) Die Eintragung ist durch ein Zeugnis des Grundbuchamts nachzuweisen. Gehören Vollstreckungsgericht und Grundbuchamt demselben Amtsgericht an, so genügt statt des Zeugnisses die Bezugnahme auf das Grundbuch.</P><P>(3) Die Erbfolge ist durch Urkunden glaubhaft zu machen, sofern sie nicht bei dem Gericht offenkundig ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 17 Abs. 1** (the rule that a compulsory auction may be ordered only if the debtor is entered as owner of the property or is heir of the registered owner). Abs. 1 has one sentence with two alternatives joined by *oder*; both are modelled as separate BOOL elements.

Out of scope: Abs. 2 (proof of the entry by a certificate of the land register office, and the reference to the land register where both courts belong to the same local court) and Abs. 3 (proof of succession by documents, unless the court knows it). These are evidentiary rules and are not modelled.

| Element id | Kind | Words of the slice | Lean parameter |
|---|---|---|---|
| `auction_order_requested` (trigger) | BOOL | `Die Zwangsversteigerung darf nur angeordnet werden` (the order is the object of the restriction) | `auctionOrderRequested` |
| `debtor_registered_owner` | BOOL | `wenn der Schuldner als Eigentümer des Grundstücks eingetragen` (first alternative) | `debtorRegisteredOwner` |
| `debtor_heir_of_registered_owner` | BOOL | `wenn er Erbe des eingetragenen Eigentümers ist` (second alternative) | `debtorHeirOfRegisteredOwner` |

No element is an integer: the slice states no amount, period or count. The consequence (that the order may be made) is not an input element; `Holds` means that the condition of Abs. 1 is met.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `debtor_registered_owner` and `debtor_heir_of_registered_owner` holds (`holds` = `all` of the trigger and `any` of the two alternatives).
- **`Negated`:** the trigger holds but neither alternative holds.
- **`Silent`:** the trigger fails. No compulsory auction order is requested, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZvgS17`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the request with the registered-owner alternative present (`Holds`) versus the same request with neither alternative (`Negated`). Only `debtor_registered_owner` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger.json` (Gläubiger) and `seats/schuldner.json` (Schuldner). Each alternative of Abs. 1 has its own seat question in both seats.

`tests/mirror_cases.json` holds seven cases with distinct input vectors: two `Holds` cases (one per alternative), one `Holds` case with both alternatives, one `Negated` case, and `Silent` cases including the trigger flips of the two `Holds` vectors. The isolated flip of the heir element from the heir-alternative `Holds` vector gives the same input as the isolated flip of the registered-owner element from the registered-owner `Holds` vector, so this vector is listed once (`ZVG17-C4`). Flipping the heir element alone from the registered-owner `Holds` vector would leave the verdict at `Holds` because the other alternative still applies; that is why the heir alternative is tested from its own `Holds` vector.

## Scope and limits

The verdict only states whether the condition of Abs. 1 is met in the input facts. It does not model how the entry in the land register or the succession is established (Abs. 2 and Abs. 3), the court's decision on the order, or the procedural consequences of an order or refusal under the Zwangsversteigerungsgesetz.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
