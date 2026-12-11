# MiLoG § 1 — Gesetzlicher Mindestlohn (Formal Specification)

Formal specification of `MiLoG § 1 Abs. 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides whether an Arbeitnehmer is paid by the employer at least the statutory minimum wage. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at 1 versus 2 satisfied elements.

## Official Statutory Text (`§ 5 UrhG`)

### § 1 MiLoG — Mindestlohn (Absatz 1)
<!-- @ref(milog, § 1, 7669, 7829, f9133387b010444d85b54e6473e3f5d57aab3553cc2125422aa2da49cbde51f3) -->
```xml-slice
<P>(1) Jede Arbeitnehmerin und jeder Arbeitnehmer hat Anspruch auf Zahlung eines Arbeitsentgelts mindestens in Höhe des Mindestlohns durch den Arbeitgeber.</P>
```

## Inputs

| Element | Statutory anchor | Lean field |
|---|---|---|
| Scope gate: Arbeitnehmerin oder Arbeitnehmer | § 1 Abs. 1 (Anspruch des Arbeitnehmers) | `isEmployee` |
| E1: Zahlung des Arbeitsentgelts durch den Arbeitgeber | § 1 Abs. 1 | `employerPaysWage` |
| E2: Arbeitsentgelt mindestens in Höhe des Mindestlohns | § 1 Abs. 1 | `wageAtLeastMinimum` |

The slice states the entitlement without a euro amount. No numeric minimum is therefore an input of this cluster. The threshold is the count of satisfied operative elements (E1 and E2).

## Three-Valued Verdict

- **`Holds`:** `isEmployee` is true, and both E1 and E2 hold. The § 1 Abs. 1 entitlement is satisfied.
- **`Negated`:** `isEmployee` is true, and at least one of E1 or E2 fails. Example: the employer pays, but below the minimum wage (1 of 2 elements).
- **`Silent`:** `isEmployee` is false. § 1 Abs. 1 is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 1 of 2 elements (below the minimum, `Negated`) versus 2 of 2 elements (at least the minimum, `Holds`), with the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_not_employee` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope Note

The slice quoted here is § 1 Abs. 1 only. The sinneinheit label also refers to the voidness of contract waivers. That rule is not in this slice, so it is not modelled and no statement is made about it here. The dependencies `bgb` and `sgb_4` are not quoted in this slice either.

## Contested Doctrine (*Streitstand*)

The slice does not define the Arbeitsentgelt that counts toward the minimum wage, nor how it is measured. This cluster takes E2 as a Boolean input and does not decide that question. No appellate split is recorded here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
