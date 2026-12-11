# ZVG § 44 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zvg, § 44, 48495, 49079, 110d2037c571f5ce3fe1fde1b1328e3ed4c809d89cb3967b09a18acc0fe2f167) -->
```xml-slice
<Content><P>(1) Bei der Versteigerung wird nur ein solches Gebot zugelassen, durch welches die dem Anspruch des Gläubigers vorgehenden Rechte sowie die aus dem Versteigerungserlös zu entnehmenden Kosten des Verfahrens gedeckt werden (geringstes Gebot).</P><P>(2) Wird das Verfahren wegen mehrerer Ansprüche von verschiedenem Rang betrieben, so darf der vorgehende Anspruch der Feststellung des geringsten Gebots nur dann zugrunde gelegt werden, wenn der wegen dieses Anspruchs ergangene Beschluß dem Schuldner vier Wochen vor dem Versteigerungstermin zugestellt ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 44 Abs. 1** (geringstes Gebot). Sentence 1 carries the conditions: `Bei der Versteigerung wird nur ein solches Gebot zugelassen, durch welches die dem Anspruch des Gläubigers vorgehenden Rechte sowie die aus dem Versteigerungserlös zu entnehmenden Kosten des Verfahrens gedeckt werden (geringstes Gebot).` The admission of the bid (`wird ... zugelassen`) is the legal consequence and is not an input element.

Out of scope: Abs. 2 (Verfahren wegen mehrerer Ansprüche von verschiedenem Rang; Zustellung des Beschlusses vier Wochen vor dem Versteigerungstermin). Abs. 2 is not modelled, and the Abs. 1 verdict does not depend on it.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `auction_in_progress` (trigger) | BOOL | `Bei der Versteigerung` | `auctionInProgress` |
| `bid_covers_prior_rights` | BOOL | `die dem Anspruch des Gläubigers vorgehenden Rechte ... gedeckt werden` | `bidCoversPriorRights` |
| `bid_covers_procedure_costs` | BOOL | `die aus dem Versteigerungserlös zu entnehmenden Kosten des Verfahrens ... gedeckt werden` | `bidCoversProcedureCosts` |

The two coverage conditions are separate elements because the slice names two different groups of items (`Rechte` and `Kosten des Verfahrens`), joined by `sowie`. No element is an integer: the slice states no amount, period or count. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, and both `bid_covers_prior_rights` and `bid_covers_procedure_costs` hold (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one coverage condition fails.
- **`Silent`:** the trigger fails. No bid is made at the auction, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZvgS44`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same auction with both coverage conditions met, `Holds`, versus the same auction with the procedure-cost coverage absent, `Negated`. Only `bid_covers_procedure_costs` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both coverage conditions.
- `silent_requires_no_auction`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/bieter.json` (Bieter) and `seats/glaeubiger.json` (Gläubiger). Each seat question covers both coverage conditions. `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (both coverage conditions fail), `Silent` (no auction, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`; each coverage flip gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the bid is established, the order of the auction, the content of the Abs. 2 rule, or the procedural consequences of a bid under § 44.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
