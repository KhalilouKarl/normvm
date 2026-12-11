# AGG § 7 — Benachteiligungsverbot

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(agg, § 7, 11186, 11700, 28f399667634fbf6e99cf0640fc286ef3c3e5d32ab1b57b45c657c7b35e322b1) -->
```xml-slice
<Content><P>(1) Beschäftigte dürfen nicht wegen eines in § 1 genannten Grundes benachteiligt werden; dies gilt auch, wenn die Person, die die Benachteiligung begeht, das Vorliegen eines in § 1 genannten Grundes bei der Benachteiligung nur annimmt.</P><P>(2) Bestimmungen in Vereinbarungen, die gegen das Benachteiligungsverbot des Absatzes 1 verstoßen, sind unwirksam.</P><P>(3) Eine Benachteiligung nach Absatz 1 durch Arbeitgeber oder Beschäftigte ist eine Verletzung vertraglicher Pflichten.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 7 Abs. 1** (Benachteiligungsverbot). Abs. 2 (Unwirksamkeit von Vereinbarungen) and Abs. 3 (Verletzung vertraglicher Pflichten) are out of scope of this cluster: both state legal consequences, not conditions.

| Element id | Kind | Words of the slice (Abs. 1) | Role |
|---|---|---|---|
| `employee_disadvantaged` (E1) | BOOL | „Beschäftigte dürfen nicht … benachteiligt werden“ | trigger; Silent when false |
| `ground_actual` (E2) | BOOL | „wegen eines in § 1 genannten Grundes“ | alternative 1 of the ground condition |
| `ground_assumed` (E3) | BOOL | „dies gilt auch, wenn die Person, die die Benachteiligung begeht, das Vorliegen eines in § 1 genannten Grundes … nur annimmt“ | alternative 2 of the ground condition |

No integer element is used: the slice states no number.

## Verdict rule

- `trigger` = E1. If E1 is false the verdict is **Silent** (§ 7 Abs. 1 is not engaged).
- `holds` = `all[E1, any[E2, E3]]`. If it is true the verdict is **Holds**.
- Otherwise (E1 true, neither E2 nor E3) the verdict is **Negated**.

The two ground alternatives are read from the two clauses of Abs. 1: the actual ground (E2) and the ground that is only assumed by the disadvantaging person (E3). The model does not decide any doctrinal question on how the two clauses relate to each other beyond this disjunction.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no disadvantage (`factsSilent`).
- `negated_witness`: disadvantage without any ground (`factsNoGround`).
- `holds_witness`: disadvantage because of an actual ground (`factsActualGround`).
- `boundary_witness`: the pair `factsNoGround` / `factsActualGround` differs in E2 only, and the verdict flips from Negated to Holds.
- `holds_requires_disadvantage_and_ground` and `silent_requires_no_disadvantage` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds six cases. They cover Holds (actual ground, assumed ground, both), Negated (no ground), and Silent (no disadvantage, all false). Each element is flipped in isolation from a Holds vector: E1 gives Silent, E2 and E3 give Negated.

## Opposing seats

- `seats/beschaeftigte.json` (benachteiligte Person) and `seats/arbeitgeber.json` (benachteiligende Stelle) map the same three core fields. Seat questions cover both the actual-ground and the assumed-ground alternative.

## Scope limits

- Only § 7 Abs. 1 is modelled. The grounds listed in § 1 are not enumerated here; the cluster takes E2 and E3 as Boolean inputs.
- The notion of „Benachteiligung“ is not defined in the pinned slice; E1 is an input and is not decided by this cluster.
- No Abs. 2 or Abs. 3 consequence (unwirksam, Verletzung vertraglicher Pflichten) is a condition or an output of this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
