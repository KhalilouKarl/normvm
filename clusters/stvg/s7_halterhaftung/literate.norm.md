# StVG § 7 — Halterhaftung (Formal Specification)

Formal specification of `StVG § 7 Abs. 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides one scope gate (E1, operation of a motor vehicle) and two cumulative elements (E2, a protected harm; E3, the person is the Halter). `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at 2 versus 3 satisfied elements.

## Official Statutory Text (`§ 5 UrhG`)

### § 7 StVG — Halterhaftung (Absatz 1)
<!-- @ref(stvg, § 7 Abs. 1, 153512, 153762, 9a48cadb30ae28793d7f0658422bedaeba03788517a90807d23977439c51e7c2) -->
```xml-slice
<P>(1) Wird bei dem Betrieb eines Kraftfahrzeugs ein Mensch getötet, der Körper oder die Gesundheit eines Menschen verletzt oder eine Sache beschädigt, so ist der Halter verpflichtet, dem Verletzten den daraus entstehenden Schaden zu ersetzen.</P>
```

## Elements and Inputs

| Element | Statutory anchor | Lean field |
|---|---|---|
| E1 | bei dem Betrieb eines Kraftfahrzeugs (scope gate) | `vehicleOperation` |
| E2 | ein Mensch wird getötet, der Körper oder die Gesundheit eines Menschen wird verletzt oder eine Sache wird beschädigt | `protectedHarm` |
| E3 | der Halter ist verpflichtet (the obligor is the Halter) | `isHalter` |

The pinned slice does not define *Betrieb*, *Kraftfahrzeug*, *Halter* or *daraus entstehender Schaden*. Each enters the kernel as a Boolean input for one case. The kernel does not decide any of them.

## Three-Valued Verdict

- **`Holds`:** E1 to E3 all hold. The obligation to compensate under § 7 Abs. 1 is engaged for the Halter.
- **`Negated`:** E1 holds but E2 or E3 fails. Example: a vehicle operation that causes property damage, where the person concerned is not the Halter (E3 fails, 2 of 3 elements).
- **`Silent`:** E1 fails. Without the operation of a Kraftfahrzeug, § 7 Abs. 1 is not engaged.

`Holds` means the § 7 Abs. 1 obligation element set is met. It is not a determination that compensation is owed, because the exemption in § 7 Abs. 2 and any other defence are outside the pinned slice.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness` (no vehicle operation), `negated_witness` (operation and harm, but not the Halter), `holds_witness` (operation, harm and Halter), non-empty and decided by kernel evaluation.
- `boundary_witness`: 2 of 3 elements (`Negated`) versus 3 of 3 elements (`Holds`), with the count rising by exactly one.
- `export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope of the Slice

The pinned slice quotes `§ 7 Abs. 1` only. The sinneinheit label of this bounty mentions a force-majeure exemption in `§ 7 Abs. 2`. That text is not in the slice, so this cluster does not model it and makes no claim about it. The exemption would need its own pinned slice.

## Contested Doctrine (*Streitstand*)

The slice does not say how *Betrieb* is to be read at the edges of the vehicle-use concept, or how the Halter is identified. This cluster takes E1 to E3 as Boolean inputs and does not decide them. Recording any recognized doctrinal split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
