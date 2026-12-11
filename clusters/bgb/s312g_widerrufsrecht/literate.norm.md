# BGB § 312g Abs. 1 — Widerrufsrecht bei außerhalb von Geschäftsräumen geschlossenen Verträgen und Fernabsatzverträgen (Formal Specification)

Formal specification of `BGB § 312g Abs. 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides whether one of the two named contract types is present and whether the party is a Verbraucher. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at 1 versus 2 satisfied inputs.

## Official Statutory Text (`§ 5 UrhG`)

### § 312g BGB — Widerrufsrecht (Abs. 1)
<!-- @ref(bgb, § 312g Abs. 1, 368639, 368800, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<P>(1) Dem Verbraucher steht bei außerhalb von Geschäftsräumen geschlossenen Verträgen und bei Fernabsatzverträgen ein Widerrufsrecht gemäß § 355 zu.</P>
```

## Inputs

| Input | Statutory anchor | Lean field |
|---|---|---|
| Verbraucher, on whose side the withdrawal right arises | § 312g Abs. 1 ("Dem Verbraucher steht") | `consumerParty` |
| Vertrag außerhalb von Geschäftsräumen geschlossen | § 312g Abs. 1 | `outsideBusinessPremises` |
| Fernabsatzvertrag | § 312g Abs. 1 | `distanceContract` |

The definitions of Verbraucher and Fernabsatzvertrag are in provisions outside this slice. The inputs are Boolean facts supplied by the caller and are not derived here.

## Three-Valued Verdict

- **`Holds`:** one of the two named contract types holds (outside business premises or distance contract) and the party is the Verbraucher.
- **`Negated`:** one of the two named contract types holds, but the party is not the Verbraucher. Example: an off-premises contract with a party who is not a Verbraucher (1 of 3 inputs, `factsNoConsumer`).
- **`Silent`:** neither named contract type holds. § 312g Abs. 1 is not engaged, for example a purchase in a shop (`factsSilent`).

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 1 of 3 inputs (`Negated`) versus 2 of 3 inputs (`Holds`), with the count rising by exactly one when the Verbraucher element is added.
- `holds_requires_consumer` and `silent_requires_no_contract_type` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope Limits of This Slice

- The slice names no numeric period. The withdrawal period is not stated in this slice and is not modelled. The cluster has no day count and uses no figure from outside the slice.
- The exceptions to the withdrawal right in § 312g Abs. 2 and the consequences under § 355 are not part of this slice. They are not modelled. A `Holds` result means only that the § 312g Abs. 1 grant applies to the inputs given. It says nothing about whether an exception applies.

## Contested Doctrine (*Streitstand*)

The scope of the term Verbraucher and the boundary between off-premises contracts and distance contracts are areas of doctrinal discussion. This cluster takes both as Boolean inputs and does not decide them. Recording the split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
