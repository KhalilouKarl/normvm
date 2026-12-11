# BetrVG § 75 — Grundsätze für die Behandlung der Betriebsangehörigen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 75, 124149, 124987, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>(1) Arbeitgeber und Betriebsrat haben darüber zu wachen, dass alle im Betrieb tätigen Personen nach den Grundsätzen von Recht und Billigkeit behandelt werden, insbesondere, dass jede Benachteiligung von Personen aus Gründen ihrer Rasse oder wegen ihrer ethnischen Herkunft, ihrer Abstammung oder sonstigen Herkunft, ihrer Nationalität, ihrer Religion oder Weltanschauung, ihrer Behinderung, ihres Alters, ihrer politischen oder gewerkschaftlichen Betätigung oder Einstellung oder wegen ihres Geschlechts oder ihrer sexuellen Identität unterbleibt.</P><P>(2) Arbeitgeber und Betriebsrat haben die freie Entfaltung der Persönlichkeit der im Betrieb beschäftigten Arbeitnehmer zu schützen und zu fördern. Sie haben die Selbständigkeit und Eigeninitiative der Arbeitnehmer und Arbeitsgruppen zu fördern.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 75 Abs. 1** of the slice, the Benachteiligungsverbot ("insbesondere, dass jede Benachteiligung ... unterbleibt"). The Wachpflicht and the "Grundsätze von Recht und Billigkeit" in the first half of Abs. 1 are not modelled, and Abs. 2 (Persönlichkeitsschutz, Förderung der Selbständigkeit) is out of scope.

| Element | Statutory words (verbatim from the slice) | Kind | Lean argument |
|---|---|---|---|
| `im_betrieb_taetig` (E1) | "alle im Betrieb tätigen Personen" | BOOL | `imBetriebTaetig` |
| `benachteiligung` (E2) | "jede Benachteiligung von Personen" | BOOL | `benachteiligung` |
| `geschuetzter_grund` (E3) | "aus Gründen ihrer Rasse oder wegen ihrer ethnischen Herkunft, ihrer Abstammung oder sonstigen Herkunft, ihrer Nationalität, ihrer Religion oder Weltanschauung, ihrer Behinderung, ihres Alters, ihrer politischen oder gewerkschaftlichen Betätigung oder Einstellung oder wegen ihres Geschlechts oder ihrer sexuellen Identität" | BOOL | `geschuetzterGrund` |

The statute states no numbers in Abs. 1, so all three elements are BOOL. E3 covers every listed alternative of the statutory ground list.

## Verdict rule

- **trigger** = E1. If E1 is false, the verdict is **Silent** (the norm is not engaged).
- **holds** = E2 and E3. The verdict is **Holds** when the disadvantage is present and based on a listed ground.
- Otherwise (E1 true, and E2 or E3 false) the verdict is **Negated**.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: person outside the establishment, Silent.
- `negated_witness`: person in the establishment, disadvantage without a listed ground, Negated.
- `holds_witness`: person in the establishment, disadvantage on a listed ground, Holds.
- `boundary_witness`: 2 of 3 elements (Negated) versus 3 of 3 elements (Holds), the count rising by one.
- `holds_requires_all_elements` and `silent_requires_no_establishment` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json`: six distinct vectors. C1 is the Holds vector. C2, C3 and C4 flip one element of it (E3, E2, E1). C5 and C6 are further Negated and Silent vectors.

## Opposing seats

`seats/arbeitgeber.json` and `seats/betroffene_person.json` map the same three core fields. Both seats cover every listed ground alternative in E3.

## Scope limits

- The verdict does not decide whether a given conduct is a Benachteiligung in the sense of the AGG or of case law. E2 is taken as a Boolean input.
- The words "nach den Grundsätzen von Recht und Billigkeit" and the duty to "wachen" are not modelled. No consequence is an input element.
- Abs. 2 is not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
