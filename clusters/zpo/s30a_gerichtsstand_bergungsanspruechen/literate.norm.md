# ZPO § 30a — Gerichtsstand bei Bergungsansprüchen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 30a, 155791, 156084, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Für Klagen wegen Ansprüchen aus Bergung von Schiffen oder sonstigen Vermögensgegenständen in einem Gewässer gegen eine Person, die im Inland keinen Gerichtsstand hat, ist das Gericht zuständig, bei dem der Kläger im Inland seinen allgemeinen Gerichtsstand hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 30a** (single sentence). The whole section is one sentence with one rule: for claims from salvage (Bergung) against a person without a domestic forum, the court of the plaintiff's domestic general forum is competent. Every condition of that sentence is modelled; there are no other subsections.

Out of scope: nothing else, since § 30a has a single sentence. Consequence wording (`ist das Gericht zuständig`) is not an input element. `Holds` means that the consequence of the sentence applies.

| Element id | Kind | Words of the slice | Lean argument |
|---|---|---|---|
| `salvage_claim` (trigger) | BOOL | `Für Klagen wegen Ansprüchen aus Bergung von Schiffen oder sonstigen Vermögensgegenständen in einem Gewässer` | `salvage_claim` |
| `defendant_lacks_domestic_forum` | BOOL | `gegen eine Person, die im Inland keinen Gerichtsstand hat` | `defendant_lacks_domestic_forum` |
| `plaintiff_has_domestic_general_forum` | BOOL | `bei dem der Kläger im Inland seinen allgemeinen Gerichtsstand hat` | `plaintiff_has_domestic_general_forum` |

No element is an integer: the slice states no amount, period or count.

## Verdict rule

- **`Holds`:** the trigger holds, `defendant_lacks_domestic_forum` holds and `plaintiff_has_domestic_general_forum` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two forum conditions fails.
- **`Silent`:** the trigger fails. The action is not a salvage claim of § 30a, so the sentence is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS30a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same salvage claim against a defendant without domestic forum, with the plaintiff's general forum in Germany (`Holds`) versus without it (`Negated`). Only `plaintiff_has_domestic_general_forum` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both forum conditions.
- `silent_requires_no_salvage_claim`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds seven cases with seven distinct input vectors: `Holds` (all true), `Silent` (trigger absent, in two variants), `Negated` (defendant forum present, plaintiff forum absent, and both failing), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; the two forum flips give `Negated`).

## Scope and limits

The verdict only states whether the conditions of § 30a are met in the input facts. It does not model the concept of Gewässer, what counts as Bergung, how the domestic forum of a person is determined under the other provisions of the ZPO, or the procedural consequences of the competence.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.

