# PatG § 1 — Patentfähigkeit (Formal Specification)

Formal specification of `PatG § 1 Abs. 1` in the three-valued `StatutoryVerdict::{Silent, Holds, Negated}`. The kernel decides one scope gate (E1) and three cumulative grant criteria (E2 to E4). `core.lean` proves non-empty Silent, Negated and Holds witnesses and a boundary transition at 2 versus 3 satisfied criteria.

## Official Statutory Text (`§ 5 UrhG`)

### § 1 PatG — Patentfähigkeit (Absatz 1)
<!-- @ref(patg, § 1 Abs. 1, 3489, 3667, c6503f7fea18b652a582c7426a2e6b6d9855e71f9dff07307ec9cb33e5222bae) -->
```xml-slice
<P>(1) Patente werden für Erfindungen auf allen Gebieten der Technik erteilt, sofern sie neu sind, auf einer erfinderischen Tätigkeit beruhen und gewerblich anwendbar sind.</P>
```

## Elements and Inputs

| Element | Statutory anchor | Lean field |
|---|---|---|
| E1 | Erfindungen auf allen Gebieten der Technik (§ 1 Abs. 1, scope gate) | `technicalField` |
| E2 | sie sind neu (§ 1 Abs. 1) | `novel` |
| E3 | auf einer erfinderischen Tätigkeit beruhen (§ 1 Abs. 1) | `inventiveStep` |
| E4 | gewerblich anwendbar sind (§ 1 Abs. 1) | `industriallyApplicable` |

The pinned slice does not define the terms *Erfindung*, *Gebiet der Technik*, *neu*, *erfinderische Tätigkeit* or *gewerblich anwendbar*. Each enters the kernel as a Boolean input supplied for one subject matter. The kernel does not decide any of them.

## Three-Valued Verdict

- **`Holds`:** E1 to E4 all hold. The slice's grant conditions are met.
- **`Negated`:** E1 holds but at least one of E2 to E4 fails. Example: a subject matter that is novel and industrially applicable but lacks an inventive step (E3 fails, 2 of 3 criteria).
- **`Silent`:** E1 fails. The slice grants patents for inventions in fields of technology, so for subject matter outside that field this sentence is not engaged.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: 2 of 3 criteria (no inventive step, `Negated`) versus 3 of 3 criteria (`Holds`), with the count rising by exactly one.
- `holds_requires_all_criteria` and `silent_requires_no_technical_field` as general lemmas.

## Scope of the Slice

The pinned slice quotes `§ 1 Abs. 1` only. The exclusions in `§ 1 Abs. 2` and `§ 1 Abs. 3` are not part of it and are not modelled here. A cluster that covers those exclusions needs its own pinned slice. The sinneinheit label of this bounty mentions a software gate; that gate is not in the slice, so this cluster does not decide it.

## Contested Doctrine (*Streitstand*)

The slice does not say how the grant criteria are to be assessed, for example the standard for an inventive step or the reach of *Gebiete der Technik*. This cluster takes E1 to E4 as Boolean inputs and does not decide them. Recording any recognized doctrinal split in `registers/forks.json` is left to a follow-up, because that file is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
