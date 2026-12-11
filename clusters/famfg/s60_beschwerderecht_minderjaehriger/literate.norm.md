# FamFG § 60 — Beschwerderecht Minderjähriger

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 60, 189702, 190229, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>Ein Kind, für das die elterliche Sorge besteht, oder ein unter Vormundschaft stehender Mündel kann in allen seine Person betreffenden Angelegenheiten ohne Mitwirkung seines gesetzlichen Vertreters das Beschwerderecht ausüben. Das Gleiche gilt in sonstigen Angelegenheiten, in denen das Kind oder der Mündel vor einer Entscheidung des Gerichts gehört werden soll. Dies gilt nicht für Personen, die geschäftsunfähig sind oder bei Erlass der Entscheidung das 14. Lebensjahr nicht vollendet haben.</P></Content>
```

## Tatbestand → elements

Modelled provision: **FamFG § 60**, the whole slice (Satz 1 to Satz 3). The slice contains no further subsection, so nothing is out of scope within § 60 itself. The rule modelled is the complaint right (Beschwerderecht) of a child for whom parental custody exists, or of a ward, without the participation of the legal representative. The consequence (`das Beschwerderecht ausüben`) is not an input element: `Holds` means that the consequence applies.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `minor_or_ward` (trigger) | BOOL | `Ein Kind, für das die elterliche Sorge besteht, oder ein unter Vormundschaft stehender Mündel` (Satz 1) | `minorOrWard` |
| `matter_in_scope` | BOOL | `in allen seine Person betreffenden Angelegenheiten` (Satz 1) or `in sonstigen Angelegenheiten, in denen das Kind oder der Mündel vor einer Entscheidung des Gerichts gehört werden soll` (Satz 2) | `matterInScope` |
| `geschaeftsunfaehig` | BOOL | `Personen, die geschäftsunfähig sind` (Satz 3, exception) | `geschaeftsunfaehig` |
| `has_completed_14_years` | BOOL | `bei Erlass der Entscheidung das 14. Lebensjahr nicht vollendet haben` (Satz 3, exception; the element is true when the 14th year is completed) | `completed14Years` |

Design notes:

- `matter_in_scope` combines the two alternatives of Satz 1 and Satz 2 (the second begins with `Das Gleiche gilt`). Either alternative suffices, so they form one condition. The seat questions name both alternatives.
- Satz 3 gives two alternative exception facts (geschäftsunfähig, or under 14 years at the time of the decision). Each is a separate Boolean, because each independently blocks `Holds`.
- The age threshold is a BOOL (`has_completed_14_years`), not an integer, because the slice states the age only as a yes/no boundary and no unit kind fits a person's age.
- No integer element: the slice states no amount, count or day period.

## Verdict rule

- **`Holds`:** `minor_or_ward` holds, `matter_in_scope` holds, `geschaeftsunfaehig` does not hold, and `has_completed_14_years` holds. (`holds` = `all` of the trigger, the scope element, `not geschaeftsunfaehig` and `has_completed_14_years`.)
- **`Negated`:** the trigger holds but the scope fails, or the Satz 3 exception applies (`geschaeftsunfaehig` holds, or `has_completed_14_years` does not hold).
- **`Silent`:** the trigger fails. The person is neither a child for whom parental custody exists nor a ward, so § 60 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS60`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same minor in scope, not geschäftsunfähig, with the 14th year completed (`Holds`) versus not completed (`Negated`). Only `has_completed_14_years` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the scope element, the absence of geschäftsunfähigkeit and the completed 14th year.
- `silent_requires_no_minor_or_ward`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/minderjaehriger.json` (Kind oder Mündel) and `seats/gesetzlicher_vertreter.json` (gesetzlicher Vertreter). `tests/mirror_cases.json` holds eight cases: `Holds`, `Silent` (trigger absent, two variants), `Negated` (multiple failures), and one isolated flip per element from the `Holds` vector: the trigger flip gives `Silent`, and the scope, geschäftsunfähigkeit and 14-year flips give `Negated`.

## Scope and limits

The verdict only states whether the conditions of § 60 are met in the input facts. It does not model how the facts are established, the age or capacity assessment in a given case, the court's hearing duty as a procedural act, or the procedural consequences of a complaint.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
