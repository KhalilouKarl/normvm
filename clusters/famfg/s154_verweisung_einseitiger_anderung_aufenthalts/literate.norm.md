# FamFG § 154 — Verweisung bei einseitiger Änderung des Aufenthalts des Kindes

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 154, 304239, 304713, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>Das nach § 152 Abs. 2 zuständige Gericht kann ein Verfahren an das Gericht des früheren gewöhnlichen Aufenthaltsorts des Kindes verweisen, wenn ein Elternteil den Aufenthalt des Kindes ohne vorherige Zustimmung des anderen geändert hat. Dies gilt nicht, wenn dem anderen Elternteil das Recht der Aufenthaltsbestimmung nicht zusteht oder die Änderung des Aufenthaltsorts zum Schutz des Kindes oder des betreuenden Elternteils erforderlich war.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 154 Satz 1** (Verweisung eines Verfahrens an das Gericht des früheren gewöhnlichen Aufenthaltsorts des Kindes, wenn ein Elternteil den Aufenthalt des Kindes ohne vorherige Zustimmung des anderen Elternteils geändert hat). The slice is a single paragraph with two sentences. Sentence 2 (`Dies gilt nicht, wenn …`) carries the two exception conditions, modelled as negated elements.

Out of scope: the competence of the court named in `Das nach § 152 Abs. 2 zuständige Gericht` (cited only as a cross-reference and presupposed), and the discretionary consequence `kann … verweisen`, which is not an input element. The slice contains no further paragraph of § 154.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `unilateral_relocation` (trigger) | BOOL | `wenn ein Elternteil den Aufenthalt des Kindes ohne vorherige Zustimmung des anderen Elternteils geändert hat` (Satz 1) | `unilateralRelocation` |
| `other_parent_lacks_residence_right` | BOOL | `wenn dem anderen Elternteil das Recht der Aufenthaltsbestimmung nicht zusteht` (Satz 2, Ausnahme) | `otherParentLacksResidenceRight` |
| `relocation_necessary_for_protection` | BOOL | `die Änderung des Aufenthaltsorts zum Schutz des Kindes oder des betreuenden Elternteils erforderlich war` (Satz 2, Ausnahme) | `relocationNecessaryForProtection` |

No element is an integer: the slice states no amount, period or count. The two exception elements are separate because Satz 2 joins them with `oder`; each is a distinct statutory fact, and the seat question for `relocation_necessary_for_protection` covers both protected persons (the child and the caring parent).

## Verdict rule

- **`Holds`:** `unilateral_relocation` holds, and neither `other_parent_lacks_residence_right` nor `relocation_necessary_for_protection` holds (`holds` = `all` of the trigger and two `not` terms).
- **`Negated`:** `unilateral_relocation` holds, and at least one exception holds.
- **`Silent`:** `unilateral_relocation` does not hold. § 154 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS154`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same change of residence without an exception, `Holds`, versus the same change where the other parent lacks the right of residence determination, `Negated`. Only `other_parent_lacks_residence_right` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and the absence of both exceptions.
- `silent_requires_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/verlegender_elternteil.json` (the parent who changed the residence) and `seats/anderer_elternteil.json` (the other parent). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (one exception), `Negated` (both exceptions), `Silent` (no change), `Silent` (no change with both exceptions present), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; each exception flip gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 154 Satz 1 and the Satz 2 exceptions hold in the input facts. It does not decide whether a referral is made, the competence under § 152 Abs. 2, how the facts of a change of residence are established, or the consent that was given or refused in fact.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
