# MiLoG § 1 — Gesetzlicher Mindestlohn (Formal Specification)

Formal specification of `MiLoG § 1 Abs. 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides whether an Arbeitnehmer is paid by the employer at least the statutory minimum wage. `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition where the hourly wage moves from 999 to 1000 cents against a minimum of 1000 cents.

## Official Statutory Text (`§ 5 UrhG`)

### § 1 MiLoG — Mindestlohn (Absatz 1)
<!-- @ref(milog, § 1, 7669, 7829, f9133387b010444d85b54e6473e3f5d57aab3553cc2125422aa2da49cbde51f3) -->
```xml-slice
<P>(1) Jede Arbeitnehmerin und jeder Arbeitnehmer hat Anspruch auf Zahlung eines Arbeitsentgelts mindestens in Höhe des Mindestlohns durch den Arbeitgeber.</P>
```

## Inputs

| Element | Statutory anchor | Lean field | Type |
|---|---|---|---|
| Scope gate: Arbeitnehmerin oder Arbeitnehmer | § 1 Abs. 1 (Anspruch des Arbeitnehmers) | `isEmployee` | `Bool` |
| E1: Zahlung des Arbeitsentgelts durch den Arbeitgeber | § 1 Abs. 1 | `employerPaysWage` | `Bool` |
| Arbeitsentgelt, gezahlt (EUR cents) | § 1 Abs. 1 (Arbeitsentgelt) | `hourlyWageCents` | `Int` |
| Mindestlohn, vom Aufrufer geliefert (EUR cents) | § 1 Abs. 1 (Mindestlohn) | `minimumWageCents` | `Int` |

E2 ("Arbeitsentgelt mindestens in Höhe des Mindestlohns") is not a separate Boolean. It is the comparison `minimumWageCents ≤ hourlyWageCents`, evaluated in `core.lean` with `decide`.

The slice states the entitlement without a euro amount. The Mindestlohn is therefore supplied by the caller as `minimumWageCents`, because the amount is set outside this slice. This cluster does not contain a statutory amount.

Test values in this cluster: `minimumWageCents := 1000` is an **arbitrary illustrative test value, not the statutory amount**. It appears only in the witnesses and the boundary example. Any real evaluation must pass the amount in force for the relevant period.

## Three-Valued Verdict

- **`Holds`:** `isEmployee` is true, `employerPaysWage` is true, and `minimumWageCents ≤ hourlyWageCents`. The § 1 Abs. 1 entitlement is satisfied.
- **`Negated`:** `isEmployee` is true, and either `employerPaysWage` is false or `hourlyWageCents < minimumWageCents`. Example: the employer pays 999 cents against a minimum of 1000 cents.
- **`Silent`:** `isEmployee` is false. § 1 Abs. 1 is not engaged. The wage inputs are not read.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`), with `minimumWageCents := 1000` as an illustrative test value:
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation). Negated uses 999 cents; Holds uses 1000 cents.
- `boundary_witness`: adjacent hourly wages 999 and 1000 cents, with the minimum fixed at 1000 cents. The verdict flips from `Negated` to `Holds`.
- `holds_requires_all_elements` and `silent_requires_not_employee` as general lemmas.

`export.lean`: `evalVerdict` takes the same four inputs in the same order and restates the same rule. It has `export_holds_witness`, `export_negated_witness`, `export_negated_unpaid_witness` and `export_silent_witness`.

## Scope Note

The slice quoted here is § 1 Abs. 1 only. The sinneinheit label also refers to the voidness of contract waivers. That rule is not in this slice, so it is not modelled and no statement is made about it here. The dependencies `bgb` and `sgb_4` are not quoted in this slice either.

## Contested Doctrine (*Streitstand*)

The slice does not define the Arbeitsentgelt that counts toward the minimum wage, nor how it is measured (for example per hour, per month, or which components count). This cluster takes `hourlyWageCents` as an already-measured input and does not decide that question. No appellate split is recorded here.

## Limits

- The Mindestlohn amount is not in this slice. `minimumWageCents` is a caller-supplied `Int`. The model contains no statutory amount, and `1000` appears only as an illustrative test value.
- The slice does not say how the wage is measured or which pay components count. The model compares the two supplied amounts and makes no claim about the measurement itself.
- The model has no period, no working-time, and no exemption or transition rules, because none are in this slice.
- Amounts are integers in EUR cents. Fractional cents and currency conversion are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
