# ZPO § 91 Abs. 1 Satz 1 — Kostenerstattung der unterliegenden Partei (Formal Specification)

Formal specification of `ZPO § 91 Abs. 1 Satz 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides one scope gate and two operative conditions of the loser-pays cost rule. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at 1 versus 2 satisfied operative inputs.

## Official Statutory Text (`§ 5 UrhG`)

### § 91 ZPO — Grundsatz der Kostenpflicht (Abs. 1 Satz 1)
<!-- @ref(zpo, § 91 Abs. 1, 214206, 214709, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<P>(1) Die unterliegende Partei hat die Kosten des Rechtsstreits zu tragen, insbesondere die dem Gegner erwachsenen Kosten zu erstatten, soweit sie zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendig waren. Die Kostenerstattung umfasst auch die Entschädigung des Gegners für die durch notwendige Reisen oder durch die notwendige Wahrnehmung von Terminen entstandene Zeitversäumnis; die für die Entschädigung von Zeugen geltenden Vorschriften sind entsprechend anzuwenden.</P>
```

## Inputs

| Input | Statutory anchor | Lean field |
|---|---|---|
| Scope gate: Rechtsstreit, in dem dem Gegner Kosten erwachsen sind | § 91 Abs. 1 Satz 1 ("dem Gegner erwachsenen Kosten") | `rechtsstreitWithOpponentCosts` |
| Die Partei ist die unterliegende Partei | § 91 Abs. 1 Satz 1 ("Die unterliegende Partei") | `losingParty` |
| Die Kosten waren zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendig | § 91 Abs. 1 Satz 1 ("soweit sie ... notwendig waren") | `costsNecessary` |

## Three-Valued Verdict

- **`Holds`:** the scope gate holds, the party is the unterliegende Partei, and the opponent's costs were necessary. The party bears the costs and must reimburse the necessary costs of the opponent.
- **`Negated`:** the scope gate holds, but the party is not the unterliegende Partei, or the opponent's costs were not necessary. Examples: `factsLosingUnnecessary` (1 of 2 operative inputs) and `factsWinning`.
- **`Silent`:** the scope gate fails (no Rechtsstreit with opponent costs). § 91 Abs. 1 Satz 1 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 1 of 2 operative inputs (`Negated`, unnecessary costs) versus 2 of 2 operative inputs (`Holds`, necessary costs), with the count rising by exactly one.
- `holds_requires_losing_party` and `silent_requires_no_gate` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope Limits of This Slice

- The slice states no numeric threshold and no fee amount. The fee boundaries mentioned in the bounty description are not in this slice, so they are not modelled and no figures from them are used.
- The second sentence of the slice (compensation for time lost through necessary travel or attendance at hearings, and the provisions on witness compensation applied by reference) is not modelled as a separate input. It is covered only by the necessity input.
- The cluster models the norm-level duty. It does not model the court's own cost decision (Kostenentscheidung) in a particular case, and it cites no decisions.

## Contested Doctrine (*Streitstand*)

What counts as necessary in *zweckentsprechende Rechtsverfolgung oder Rechtsverteidigung*, and how partial success is apportioned, are areas of doctrinal discussion. This cluster takes necessity as a Boolean input and does not decide it. Recording the split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
