# FamFG § 58 — Statthaftigkeit der Beschwerde

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 58, 188396, 188797, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Die Beschwerde findet gegen die im ersten Rechtszug ergangenen Endentscheidungen der Amtsgerichte und Landgerichte in Angelegenheiten nach diesem Gesetz statt, sofern durch Gesetz nichts anderes bestimmt ist.</P><P>(2) Der Beurteilung des Beschwerdegerichts unterliegen auch die nicht selbständig anfechtbaren Entscheidungen, die der Endentscheidung vorausgegangen sind.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 58 Abs. 1** (Beschwerde gegen im ersten Rechtszug ergangene Endentscheidungen der Amtsgerichte und Landgerichte in Angelegenheiten nach diesem Gesetz, sofern durch Gesetz nichts anderes bestimmt ist). **Abs. 2** (Beurteilung nicht selbständig anfechtbarer Entscheidungen durch das Beschwerdegericht) is out of scope for this cluster and is not modelled.

| Element id | Statutory words (Abs. 1) | Kind | Role |
|---|---|---|---|
| `angelegenheit_nach_famfg` | "in Angelegenheiten nach diesem Gesetz" | BOOL | trigger (false → Silent) |
| `endentscheidung` | "Endentscheidungen" | BOOL | holds |
| `erster_rechtszug` | "im ersten Rechtszug ergangenen" | BOOL | holds |
| `ag_oder_lg` | "der Amtsgerichte und Landgerichte" (both alternatives in one BOOL: a decision of a Amtsgericht or of a Landgericht) | BOOL | holds |
| `keine_andere_gesetzliche_bestimmung` | "sofern durch Gesetz nichts anderes bestimmt ist" (true when no other statute determines otherwise) | BOOL | holds |

Only conditions are elements. The consequence (that the Beschwerde is available) is not an input: `Holds` means that the conditions of Abs. 1 are met.

### Verdict rule

- **Silent:** `angelegenheit_nach_famfg` is false. Abs. 1 is not engaged.
- **Holds:** the trigger is true and `endentscheidung`, `erster_rechtszug`, `ag_oder_lg` and `keine_andere_gesetzliche_bestimmung` are all true.
- **Negated:** the trigger is true and at least one of the four other elements is false.

No integer element is used: the slice states no number.

### Witnesses (`core.lean`, `export.lean`)

- `holds_witness`: all five elements true.
- `negated_witness`: all elements true except `endentscheidung` (an interim decision, not a final decision).
- `silent_witness`: all elements true except the trigger `angelegenheit_nach_famfg`.
- `boundary_witness`: the two Holds and Negated vectors differ in exactly one element (`endentscheidung`) and yield different verdicts.
- `holds_requires_all_elements` and `silent_requires_angelegenheit_false` as structural theorems.

### Scope limits

- Abs. 2 and the question which decisions are non-selbständig anfechtbar are not modelled.
- Specific statutes that determine otherwise are not enumerated. The element `keine_andere_gesetzliche_bestimmung` takes that question as a Boolean input and does not decide it.
- No Streitstand is recorded here; the Boolean inputs carry the factual or legal finding.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
