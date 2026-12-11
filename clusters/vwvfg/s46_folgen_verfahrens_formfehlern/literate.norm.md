# VwVfG § 46 — Folgen von Verfahrens- und Formfehlern

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 46, 125456, 125826, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>Die Aufhebung eines Verwaltungsaktes, der nicht nach § 44 nichtig ist, kann nicht allein deshalb beansprucht werden, weil er unter Verletzung von Vorschriften über das Verfahren, die Form oder die örtliche Zuständigkeit zustande gekommen ist, wenn offensichtlich ist, dass die Verletzung die Entscheidung in der Sache nicht beeinflusst hat.</P></Content>
```

## Tatbestand → elements

Modelled provision: the whole of `VwVfG § 46` as quoted in the slice above. The slice carries a single sentence without an Absatz number, so no subsection is split out and nothing is out of scope within the slice.

| Element | Statutory words (from the slice) | Kind | Lean field |
|---|---|---|---|
| `procedural_or_formal_defect` (E1, trigger) | „Verletzung von Vorschriften über das Verfahren, die Form oder die örtliche Zuständigkeit" | BOOL | `proceduralDefect` |
| `not_void_under_44` (E2) | „der nicht nach § 44 nichtig ist" | BOOL | `notVoid44` |
| `claim_rests_only_on_defect` (E3) | „kann nicht allein deshalb beansprucht werden, weil er … zustande gekommen ist" | BOOL | `claimSolelyOnDefect` |
| `no_influence_evident` (E4) | „wenn offensichtlich ist, dass die Verletzung die Entscheidung in der Sache nicht beeinflusst hat" | BOOL | `noInfluenceEvident` |

All four elements are conditions. The consequence in the slice (the annulment cannot be claimed) is not an element; `Holds` records that the consequence applies.

No element is numeric: the slice states no amount, period, count or rate, so every element is BOOL and no threshold is modelled.

## Verdict rule

- **`Silent`:** E1 (trigger) is false. No procedural, form or jurisdiction defect is present, so § 46 is not engaged.
- **`Holds`:** E1 to E4 all hold (`all` of the four elements).
- **`Negated`:** E1 holds but at least one of E2 to E4 fails.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: all four elements false.
- `negated_witness`: E1 true, E2 to E4 false.
- `holds_witness`: all four elements true.
- `boundary_witness`: the same vector with E4 flipped, Holds versus Negated.
- `holds_requires_all_elements` and `silent_requires_no_defect` as general lemmas.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures: one Holds, two Silent, four Negated. Each element has one isolated flip from the Holds vector (E1 gives Silent, E2 to E4 give Negated).

## Seats

`seats/behoerde.json` (issuing authority) and `seats/adressat.json` (addressee) both map the four core fields. The E1 questions name all three statutory alternatives (Verfahren, Form, örtliche Zuständigkeit).

## Scope limits

- Only the four conditions of the single sentence in § 46 are modelled.
- Whether the act is void under § 44 (E2) and whether the defect is evidently harmless (E4) are taken as Boolean inputs; the cluster does not decide them.
- The cluster does not model § 45 (subsequent cure of defects) or any other provision.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
