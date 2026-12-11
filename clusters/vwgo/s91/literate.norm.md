# VwGO § 91 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 91, 135743, 136265, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Eine Änderung der Klage ist zulässig, wenn die übrigen Beteiligten einwilligen oder das Gericht die Änderung für sachdienlich hält.</P><P>(2) Die Einwilligung des Beklagten in die Änderung der Klage ist anzunehmen, wenn er sich, ohne ihr zu widersprechen, in einem Schriftsatz oder in einer mündlichen Verhandlung auf die geänderte Klage eingelassen hat.</P><P>(3) Die Entscheidung, daß eine Änderung der Klage nicht vorliegt oder zuzulassen sei, ist nicht selbständig anfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 91 Abs. 1** (Zulässigkeit der Änderung der Klage). Abs. 2 (Einwilligung des Beklagten wird angenommen) and Abs. 3 (nicht selbständige Anfechtbarkeit) are out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `klage_aenderung_vorliegt` (trigger) | BOOL | `Eine Änderung der Klage` (Abs. 1 subject) | `klageAenderungVorliegt` |
| `einwilligung_uebrige_beteiligte` | BOOL | `wenn die übrigen Beteiligten einwilligen` (first alternative) | `einwilligungUebrigeBeteiligte` |
| `sachdienlichkeit_gericht` | BOOL | `oder das Gericht die Änderung für sachdienlich hält` (second alternative) | `sachdienlichkeitGericht` |

No element is an integer: the slice states no amount, period or count. The consequence (`ist zulässig`) is not an input element. `Holds` means that the amendment is permitted under Abs. 1.

## Verdict rule

- **`Holds`:** the trigger holds and at least one alternative holds (`all` of the trigger and `any` of the two alternatives).
- **`Negated`:** the trigger holds but neither the consent of the other parties nor the expedience finding holds.
- **`Silent`:** the trigger fails. No amendment of the action is at issue, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS91`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same amendment with consent present (`Holds`) versus the trigger absent (`Silent`). Only `klage_aenderung_vorliegt` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and at least one of the two alternatives.
- `silent_requires_no_amendment`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Each seat asks about the consent of the other parties and about the expedience finding as separate questions, so both statutory alternatives are covered.

`tests/mirror_cases.json` holds all eight distinct input vectors. The isolated flips are: from the `Holds` vector with consent only, flipping the trigger gives `Silent`; from the `Holds` vector with expedience only, flipping the trigger gives `Silent`; flipping consent or expedience from the consent-only vector gives `Negated`, and the same vector is reached by flipping expedience from the expedience-only vector (one case, not two, since the input vectors must be distinct).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. Whether the consent of the other parties exists under the deeming rule of Abs. 2, whether the amendment is expedient, and the non-appealability under Abs. 3 are not modelled. Each alternative is a Boolean fact; the reasons for the court's view are not represented.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
