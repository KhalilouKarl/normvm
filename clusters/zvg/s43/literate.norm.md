# ZVG § 43 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zvg, § 43, 47184, 47895, 110d2037c571f5ce3fe1fde1b1328e3ed4c809d89cb3967b09a18acc0fe2f167) -->
```xml-slice
<Content><P>(1) Der Versteigerungstermin ist aufzuheben und von neuem zu bestimmen, wenn die Terminsbestimmung nicht sechs Wochen vor dem Termin bekanntgemacht ist. War das Verfahren einstweilen eingestellt, so reicht es aus, daß die Bekanntmachung der Terminsbestimmung zwei Wochen vor dem Termin bewirkt ist.</P><P>(2) Das gleiche gilt, wenn nicht vier Wochen vor dem Termin dem Schuldner ein Beschluß, auf Grund dessen die Versteigerung erfolgen kann, und allen Beteiligten, die schon zur Zeit der Anberaumung des Termins dem Gericht bekannt waren, die Terminsbestimmung zugestellt ist, es sei denn, daß derjenige, in Ansehung dessen die Frist nicht eingehalten ist, das Verfahren genehmigt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 43 Abs. 1** (Aufhebung und Neubestimmung des Versteigerungstermins bei nicht rechtzeitig bekanntgemachter Terminsbestimmung). Sentence 1 carries the six-week rule. Sentence 2 carries the alternative for a temporarily stayed procedure (`War das Verfahren einstweilen eingestellt, so reicht es aus, daß die Bekanntmachung der Terminsbestimmung zwei Wochen vor dem Termin bewirkt ist.`).

Out of scope: Abs. 2 (the four-week period for the Beschluss and the service on Schuldner and known Beteiligte), which is a separate rule with its own conditions and is not modelled here.

The periods are stated in weeks. Following the protocol, no week count is an integer element; each period is a BOOL element that records whether the notice was given within the stated period.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `auction_date_set` (trigger) | BOOL | `Der Versteigerungstermin` (Satz 1, presupposed by `ist aufzuheben und von neuem zu bestimmen`) | `auctionDateSet` |
| `six_weeks_publicized` | BOOL | `die Terminsbestimmung nicht sechs Wochen vor dem Termin bekanntgemacht ist` (negated in `holds`) | `sixWeeksPublicized` |
| `proceedings_stayed` | BOOL | `War das Verfahren einstweilen eingestellt` (Satz 2) | `proceedingsStayed` |
| `two_weeks_publicized` | BOOL | `die Bekanntmachung der Terminsbestimmung zwei Wochen vor dem Termin bewirkt ist` (Satz 2) | `twoWeeksPublicized` |

The consequence (`ist aufzuheben und von neuem zu bestimmen`) is not an input element. `Holds` means that the consequence applies.

## Verdict rule

- **`Holds`:** the trigger holds, `six_weeks_publicized` does not hold, and it is not the case that both `proceedings_stayed` and `two_weeks_publicized` hold (`holds` = `all` of the trigger, `not` of the six-week element, and `not` of `all` of the two Satz 2 elements).
- **`Negated`:** the trigger holds and the notice requirement is met, either by the six-week notice or, where the procedure was stayed, by the two-week notice.
- **`Silent`:** the trigger fails. No auction date is set, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZvgS43`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same auction date with the six-week notice missing (`Holds`) versus given (`Negated`). Only `six_weeks_publicized` differs.
- `stayed_boundary_witness`: with proceedings stayed and the two-week notice missing (`Holds`) versus given (`Negated`). Only `two_weeks_publicized` differs.
- `holds_requires_all_elements`: `Holds` forces an auction date, a missing six-week notice and the absence of the Satz 2 alternative.
- `silent_requires_no_auction_date`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/glaeubiger.json` (Gläubiger) and `seats/schuldner.json` (Schuldner). `tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (six-week notice given), `Negated` (Satz 2 alternative met), `Negated` (all met), `Silent` (no auction date), and `Silent` with a trigger absent.

## Scope and limits

The verdict only states whether the notice conditions of Abs. 1 are met in the input facts. It does not model how the notice was published, the date of the notice, the Satz 2 stay decision itself, or the procedural consequences of an annulment, and it does not model Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
