# StBerG § 3f — Untersagung des partiellen Zugangs

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 3f, 67497, 68521, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>Die zuständige Stelle kann einer partiell zugelassenen Person die weitere Hilfeleistung in Steuersachen untersagen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Person im Herkunftsmitgliedstaat die Ausübung der Tätigkeit untersagt wurde,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Person im Einzelfall nicht über die für die konkrete Ausübung der Berufstätigkeit im Inland erforderlichen deutschen Sprachkenntnisse verfügt,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Person wiederholt eine unrichtige Berufsbezeichnung führt,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die Person die Befugnis zu beschränkter geschäftsmäßiger Hilfeleistung in Steuersachen nach § 3e Absatz 1 Satz 1 und 2 überschreitet oder</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">die Person besonders schwerwiegend oder wiederholt gegen die Pflichten nach § 3e Absatz 1 Satz 3 bis 6 verstößt.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 3f Abs. 1** (Untersagung der weiteren Hilfeleistung in Steuersachen gegenüber einer partiell zugelassenen Person). The slice contains only this one provision, so no other subsection is in scope. The chapeau (`Die zuständige Stelle kann einer partiell zugelassenen Person die weitere Hilfeleistung in Steuersachen untersagen, wenn`) gives the trigger. The five numbered grounds are joined by `oder` before Nr. 5, so they are alternatives and enter the verdict as `any`.

| Element id | Kind | Words of the slice | Lean parameter |
|---|---|---|---|
| `partially_licensed` (trigger) | BOOL | `einer partiell zugelassenen Person` | `partiallyLicensed` |
| `banned_in_home_member_state` | BOOL | `der Person im Herkunftsmitgliedstaat die Ausübung der Tätigkeit untersagt wurde` (Nr. 1) | `bannedInHomeMemberState` |
| `lacks_german_language_skills` | BOOL | `die Person im Einzelfall nicht über die für die konkrete Ausübung der Berufstätigkeit im Inland erforderlichen deutschen Sprachkenntnisse verfügt` (Nr. 2) | `lacksGermanLanguageSkills` |
| `repeated_incorrect_title` | BOOL | `die Person wiederholt eine unrichtige Berufsbezeichnung führt` (Nr. 3) | `repeatedIncorrectTitle` |
| `exceeds_limited_scope` | BOOL | `die Person die Befugnis zu beschränkter geschäftsmäßiger Hilfeleistung in Steuersachen nach § 3e Absatz 1 Satz 1 und 2 überschreitet` (Nr. 4) | `exceedsLimitedScope` |
| `grave_or_repeated_3e_breach` | BOOL | `die Person besonders schwerwiegend oder wiederholt gegen die Pflichten nach § 3e Absatz 1 Satz 3 bis 6 verstößt` (Nr. 5) | `grave3eBreach` |

All elements are BOOL. The slice states no amount, period or count, so no integer element is used. The consequence (`untersagen`) is not an input element: `Holds` means that the conditions of Abs. 1 are met. The authority's discretion (`kann`) is not modelled.

## Verdict rule

- **`Holds`:** `partially_licensed` holds and at least one of the five grounds holds (`holds` = `all` of the trigger and `any` of the five grounds).
- **`Negated`:** `partially_licensed` holds but none of the five grounds holds.
- **`Silent`:** `partially_licensed` does not hold. § 3f is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS3f`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same person with only Nr. 1 present (`Holds`) versus with Nr. 1 absent (`Negated`). Only `banned_in_home_member_state` differs.
- `holds_requires_trigger_and_ground`: `Holds` forces the trigger and at least one of the five grounds.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same six core fields: `seats/zustaendige_stelle.json` (Zuständige Stelle) and `seats/partiell_zugelassene_person.json` (Partiell zugelassene Person). Each element is asked from both sides, and every ground is covered: Nr. 5 covers both alternatives (`besonders schwerwiegend` and `wiederholt`) in one question.

`tests/mirror_cases.json` holds ten cases:
- `Holds`: one case per ground (Nr. 1 to Nr. 5) with the trigger, plus one case with all five grounds.
- `Negated`: the trigger with no ground. This vector is also the isolated flip of `banned_in_home_member_state` from the Nr. 1 `Holds` case.
- `Silent`: no trigger with no ground; the isolated flip of the trigger from the Nr. 1 `Holds` case; and no trigger with all grounds.

Because the grounds are alternatives, flipping a single ground in a `Holds` vector with several grounds would still give `Holds`. Each ground therefore starts from its own single-ground `Holds` case (C1 to C5), and its flip gives the same `Negated` vector (C7). That vector is stored once.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met by the input facts. It does not model the authority's discretion (`kann`), how the facts are established, the § 3e duties and limits themselves (cross-referenced in Nr. 4 and Nr. 5 only), or any procedure before the competent authority.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
