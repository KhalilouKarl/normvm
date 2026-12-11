# ZPO § 257 — Klage auf künftige Zahlung oder Räumung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 257, 391876, 392223, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>Ist die Geltendmachung einer nicht von einer Gegenleistung abhängigen Geldforderung oder die Geltendmachung des Anspruchs auf Räumung eines Grundstücks oder eines Raumes, der anderen als Wohnzwecken dient, an den Eintritt eines Kalendertages geknüpft, so kann Klage auf künftige Zahlung oder Räumung erhoben werden.</P></Content>
```

## Tatbestand → elements

Modelled: the single operative sentence of § 257 (the slice is the whole section). The rule is modelled as a condition set: a calendar-day condition (trigger) and, as the alternative, either a money claim not dependent on a counter-performance or an eviction claim for a property or room not used for residential purposes.

The two claim kinds are kept as separate elements, because they are separate statutory alternatives (`… oder …`). The consequence (`kann Klage … erhoben werden`) is not an input element. `Holds` means that the consequence applies.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `calendar_day_tied` (trigger) | BOOL | `an den Eintritt eines Kalendertages geknüpft` | `calendarDayTied` |
| `money_claim_no_counter_performance` | BOOL | `einer nicht von einer Gegenleistung abhängigen Geldforderung` | `moneyClaimNoCounterPerformance` |
| `eviction_non_residential` | BOOL | `des Anspruchs auf Räumung eines Grundstücks oder eines Raumes, der anderen als Wohnzwecken dient` | `evictionNonResidential` |

No element is an integer: the slice states no amount, period or count. The `holds` expression is `all` of the trigger and `any` of the two claim kinds.

## Verdict rule

- **`Holds`:** `calendar_day_tied` holds and at least one of `money_claim_no_counter_performance` and `eviction_non_residential` holds.
- **`Negated`:** `calendar_day_tied` holds but neither claim kind holds.
- **`Silent`:** `calendar_day_tied` does not hold. § 257 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS257`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the assertion tied to a calendar day with a money claim (`Holds`), versus the same assertion with the money claim absent (`Negated`). Only `money_claim_no_counter_performance` differs.
- `holds_requires_trigger_and_claim`: `Holds` forces the calendar-day condition and at least one claim kind.
- `silent_requires_no_calendar_day`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Each seat asks about the calendar-day condition and about both claim kinds.

`tests/mirror_cases.json` holds six cases: `Holds` with money claim only, `Holds` with eviction only, `Holds` with both, `Negated` (no claim kind), `Silent` (trigger flip from the money-claim `Holds` vector), and `Silent` (all false). The eviction alternative has no separate `Negated` vector: flipping it from its `Holds` vector gives the same input as flipping the money claim, so one case covers both.

## Scope and limits

The verdict only states whether the conditions of § 257 are met in the input facts. It does not model how the calendar day or the counter-performance is established, the amount claimed, the time of the claim, or the procedural requirements for a claim under § 257 beyond the cited sentence. Other sections of the ZPO are out of scope.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
