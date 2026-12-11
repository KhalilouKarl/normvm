# ZPO § 817a — Mindestgebot

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 817a, 931744, 932768, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Der Zuschlag darf nur auf ein Gebot erteilt werden, das mindestens die Hälfte des gewöhnlichen Verkaufswertes der Sache erreicht (Mindestgebot). Der gewöhnliche Verkaufswert und das Mindestgebot sollen bei dem Ausbieten bekannt gegeben werden.</P><P>(2) Wird der Zuschlag nicht erteilt, weil ein das Mindestgebot erreichendes Gebot nicht abgegeben ist, so bleibt das Pfandrecht des Gläubigers bestehen. Er kann jederzeit die Anberaumung eines neuen Versteigerungstermins oder die Anordnung anderweitiger Verwertung der gepfändeten Sache nach § 825 beantragen. Wird die anderweitige Verwertung angeordnet, so gilt Absatz 1 entsprechend.</P><P>(3) Gold- und Silbersachen dürfen auch nicht unter ihrem Gold- oder Silberwert zugeschlagen werden. Wird ein den Zuschlag gestattendes Gebot nicht abgegeben, so kann der Gerichtsvollzieher den Verkauf aus freier Hand zu dem Preise bewirken, der den Gold- oder Silberwert erreicht, jedoch nicht unter der Hälfte des gewöhnlichen Verkaufswertes.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 817a Abs. 1 Satz 1** (Zuschlag nur auf ein Mindestgebot). The first sentence of Abs. 1 is the operative rule: `Der Zuschlag darf nur auf ein Gebot erteilt werden, das mindestens die Hälfte des gewöhnlichen Verkaufswertes der Sache erreicht (Mindestgebot).` The second sentence of Abs. 1 (`Der gewöhnliche Verkaufswert und das Mindestgebot sollen bei dem Ausbieten bekannt gegeben werden.`) is a soll-provision about announcing the figures and is out of scope. Abs. 2 (Pfandrecht bei nicht erteiltem Zuschlag) and Abs. 3 (Gold- und Silbersachen) are out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `bid_placed` (trigger) | BOOL | `ein Gebot` (Abs. 1 Satz 1) | `bidPlaced` |
| `bid_cents` | EUR_CENTS (0 to 100000000) | `ein Gebot, das` (the amount of the bid, in cents) | `bidCents` |
| `market_value_cents` | EUR_CENTS (0 to 100000000) | `der gewöhnlichen Verkaufswertes der Sache` | `marketValueCents` |

The threshold `die Hälfte des gewöhnlichen Verkaufswertes` is encoded without any invented number as `2 * bid_cents >= market_value_cents`. For integer cents this is exactly `bid >= value / 2`. The consequence (Zuschlag erteilt) is not an input element. `Holds` means that the bid reaches the half-value threshold.

## Verdict rule

- **`Holds`:** `bid_placed` holds and `2 * bid_cents >= market_value_cents`.
- **`Negated`:** `bid_placed` holds and `2 * bid_cents < market_value_cents` (bid below half the usual sale value).
- **`Silent`:** `bid_placed` fails. No bid is present, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS817a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: a bid of exactly half the usual sale value (50000 cents of 100000 cents) gives `Holds`, while a bid one cent lower (49999 cents) gives `Negated`. Only `bid_cents` differs.
- `holds_requires_all_elements`: `Holds` forces a bid present and `2 * bid_cents >= market_value_cents`.
- `silent_requires_no_bid`: `Silent` is reached only when no bid is present.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger.json` (Gläubiger) and `seats/schuldner.json` (Schuldner). `tests/mirror_cases.json` holds eight cases: `Holds` (base, exact-threshold and over-bid), `Negated` (one cent below threshold, isolated bid flip, isolated value flip), and `Silent` (isolated trigger flip from the `Holds` vector, and an all-zero no-bid vector).

## Scope and limits

The verdict only states whether the Mindestgebot condition of Abs. 1 Satz 1 is met in the input facts. It does not model how the usual sale value is determined, the announcement under Abs. 1 Satz 2, the Pfandrecht and re-auction procedure under Abs. 2, or the rules for Gold- und Silbersachen under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
