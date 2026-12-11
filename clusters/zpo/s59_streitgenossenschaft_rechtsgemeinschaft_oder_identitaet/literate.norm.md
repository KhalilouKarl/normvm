# ZPO § 59 — Streitgenossenschaft bei Rechtsgemeinschaft oder Identität des Grundes

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 59, 183686, 183975, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Mehrere Personen können als Streitgenossen gemeinschaftlich klagen oder verklagt werden, wenn sie hinsichtlich des Streitgegenstandes in Rechtsgemeinschaft stehen oder wenn sie aus demselben tatsächlichen und rechtlichen Grund berechtigt oder verpflichtet sind.</P></Content>
```## Tatbestand → elements

Modelled subsection: **§ 59** first alternative sentence (`Mehrere Personen können als Streitgenossen gemeinschaftlich klagen oder verklagt werden, wenn …`). The slice has one rule sentence with two alternative bases joined by `oder`. The only subsection of § 59 is modelled; no other subsection exists in the pinned slice.

Out of scope: the consequence (`können als Streitgenossen gemeinschaftlich klagen oder verklagt werden`) is not an input element. `Holds` means that the joinder conditions of § 59 are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `several_persons` (trigger) | BOOL | `Mehrere Personen` | `severalPersons` |
| `legal_community` | BOOL | `wenn sie hinsichtlich des Streitgegenstandes in Rechtsgemeinschaft stehen` (first basis) | `legalCommunity` |
| `same_factual_legal_ground` | BOOL | `wenn sie aus demselben tatsächlichen und rechtlichen Grund berechtigt oder verpflichtet sind` (second basis) | `sameFactualLegalGround` |

No element is an integer: the slice states no amount, period or count. The two bases are modelled as separate elements because the statute gives them as alternatives (`oder`).

## Verdict rule

- **`Holds`:** `several_persons` holds and at least one basis holds (`all` of `several_persons` and `any` of `legal_community`, `same_factual_legal_ground`).
- **`Negated`:** `several_persons` holds but neither basis holds.
- **`Silent`:** `several_persons` does not hold. The rule is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS59`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `Holds` with only `legal_community` present, versus `Negated` with that element absent. Only `legal_community` differs.
- `holds_requires_all_elements`: `Holds` forces `several_persons` and at least one basis.
- `silent_requires_no_persons`: `Silent` is reached only when `several_persons` fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds six distinct input vectors: `Holds` with only the first basis, `Holds` with only the second basis, `Holds` with both bases, `Negated` (no basis), `Silent` (no co-party joinder), and `Silent` with no conditions at all. The isolated flip of `several_persons` from a `Holds` vector gives `Silent`. The isolated removal of the single true basis from a `Holds` vector gives the same `Negated` vector for both bases, so that vector is listed once.

## Scope and limits

The verdict only states whether the joinder conditions of § 59 are met in the input facts. It does not model how the facts are established, the content of the legal community or of the shared ground, or the procedural consequences of joinder.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
