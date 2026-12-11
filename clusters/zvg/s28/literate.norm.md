# ZVG § 28 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zvg, § 28, 25660, 26322, 110d2037c571f5ce3fe1fde1b1328e3ed4c809d89cb3967b09a18acc0fe2f167) -->
```xml-slice
<Content><P>(1) Wird dem Vollstreckungsgericht ein aus dem Grundbuch ersichtliches Recht bekannt, welches der Zwangsversteigerung oder der Fortsetzung des Verfahrens entgegensteht, so hat das Gericht das Verfahren entweder sofort aufzuheben oder unter Bestimmung einer Frist, binnen welcher der Gläubiger die Hebung des Hindernisses nachzuweisen hat, einstweilen einzustellen. Im letzteren Fall ist das Verfahren nach dem Ablauf der Frist aufzuheben, wenn nicht inzwischen der Nachweis erbracht ist.</P><P>(2) Wird dem Vollstreckungsgericht eine Verfügungsbeschränkung oder ein Vollstreckungsmangel bekannt, ist Absatz 1 entsprechend anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 28 Abs. 1 Satz 1** (Hindernis durch ein aus dem Grundbuch ersichtliches Recht). The consequence in Satz 1 (`so hat das Gericht das Verfahren entweder sofort aufzuheben oder ... einstweilen einzustellen`) is not an input element; `Holds` means that the conditions of Satz 1 are met.

Out of scope: Abs. 1 Satz 2 (`Im letzteren Fall ist das Verfahren nach dem Ablauf der Frist aufzuheben, ...`), which concerns the later stage after a stay, and Abs. 2 (`Verfügungsbeschränkung oder ein Vollstreckungsmangel`), which is only referred to by `entsprechend anzuwenden`.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `right_becomes_known` (trigger) | BOOL | `Wird dem Vollstreckungsgericht ein ... Recht bekannt` | `rightBecomesKnown` |
| `right_in_grundbuch` | BOOL | `ein aus dem Grundbuch ersichtliches Recht` | `rightInGrundbuch` |
| `opposes_auction_or_continuation` | BOOL | `welches der Zwangsversteigerung oder der Fortsetzung des Verfahrens entgegensteht` | `opposesAuctionOrContinuation` |

No element is an integer: the slice states no amount, period in days or count for this subsection. The period (`unter Bestimmung einer Frist`) is set by the court and is not stated in the slice, so it is not modelled.

## Verdict rule

- **`Holds`:** the trigger holds, `right_in_grundbuch` holds and `opposes_auction_or_continuation` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the right is not apparent from the Grundbuch or does not oppose the auction or the continuation.
- **`Silent`:** the trigger fails. No right becomes known to the enforcement court, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZvgS28`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same known right with the Grundbuch element present, `Holds`, versus the same right without it, `Negated`. Only `right_in_grundbuch` differs.
- `holds_requires_all_elements`: `Holds` forces every element to hold.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger.json` (Gläubiger) and `seats/schuldner.json` (Schuldner). `tests/mirror_cases.json` holds six cases: `Holds`, two `Negated` cases with one failing element, `Negated` with two failing elements, `Silent` with the trigger failing, and `Silent` with all elements absent. The isolated flips from the `Holds` vector are the trigger flip (`Silent`) and the two condition flips (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the Grundbuch entry is established, how the court chooses between immediate cancellation and a stay, the period set under the stay, or the procedural consequences under Satz 2 and Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
