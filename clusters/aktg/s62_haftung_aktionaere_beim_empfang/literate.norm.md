# AktG § 62 — Haftung der Aktionäre beim Empfang verbotener Leistungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 62, 109132, 110035, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Aktionäre haben der Gesellschaft Leistungen, die sie entgegen den Vorschriften dieses Gesetzes von ihr empfangen haben, zurückzugewähren. Haben sie Beträge als Gewinnanteile bezogen, so besteht die Verpflichtung nur, wenn sie wußten oder infolge von Fahrlässigkeit nicht wußten, daß sie zum Bezug nicht berechtigt waren.</P><P>(2) Der Anspruch der Gesellschaft kann auch von den Gläubigern der Gesellschaft geltend gemacht werden, soweit sie von dieser keine Befriedigung erlangen können. Ist über das Vermögen der Gesellschaft das Insolvenzverfahren eröffnet, so übt während dessen Dauer der Insolvenzverwalter oder der Sachwalter das Recht der Gesellschaftsgläubiger gegen die Aktionäre aus.</P><P>(3) Die Ansprüche nach diesen Vorschriften verjähren in zehn Jahren seit dem Empfang der Leistung. § 54 Abs. 4 Satz 2 findet entsprechende Anwendung.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 62 Abs. 1 Satz 1 and Satz 2** (Rückgewährpflicht der Aktionäre für Leistungen, die sie entgegen den Vorschriften dieses Gesetzes von der Gesellschaft empfangen haben; Satz 2 begrenzt die Pflicht bei als Gewinnanteile bezogenen Beträgen auf Kenntnis oder fahrlässige Unkenntnis). Out of scope: Abs. 2 (Geltendmachung durch Gläubiger und Insolvenzverwalter) and Abs. 3 (Verjährung in zehn Jahren). The consequence `zurückzugewähren` is not an input element; `Holds` means that the conditions of Abs. 1 are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `received_benefit_from_company` (trigger) | BOOL | `Die Aktionäre haben der Gesellschaft Leistungen, … von ihr empfangen haben` | `receivedBenefitFromCompany` |
| `benefit_contrary_to_aktg` | BOOL | `die sie entgegen den Vorschriften dieses Gesetzes` | `benefitContraryToAktg` |
| `received_as_profit_share` | BOOL | `Haben sie Beträge als Gewinnanteile bezogen` | `receivedAsProfitShare` |
| `knew_or_negligently_unaware` | BOOL | `wußten oder infolge von Fahrlässigkeit nicht wußten, daß sie zum Bezug nicht berechtigt waren` | `knewOrNegligentlyUnaware` |

No element is an integer: the subsection states no amount, count or period that is modelled (the ten-year period in Abs. 3 is out of scope). The consequence is not an input element.

## Verdict rule

- **`Holds`:** the trigger holds, `benefit_contrary_to_aktg` holds, and either `received_as_profit_share` does not hold or `knew_or_negligently_unaware` holds (`holds` = `all` of the trigger, the contrary element, and `any` of `not received_as_profit_share` and `knew_or_negligently_unaware`).
- **`Negated`:** the trigger holds but the benefit was not received contrary to the Act, or it was a profit share received without knowledge or negligent ignorance.
- **`Silent`:** the trigger fails. No benefit was received from the company, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS62`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same receipt, contrary to the Act and received as a profit share with knowledge, `Holds`, versus the same receipt without knowledge or negligent ignorance, `Negated`. Only `knew_or_negligently_unaware` differs.
- `holds_requires_all_elements`: `Holds` forces receipt, contrary receipt, and either no profit share or awareness.
- `silent_requires_no_receipt`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/gesellschaft.json` (Gesellschaft) and `seats/aktionaer.json` (Aktionär). `tests/mirror_cases.json` holds eight cases: `Holds` (with and without profit share), `Negated` (not contrary; profit share without awareness), `Silent` (no receipt), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, contrary flip gives `Negated`, the awareness flip gives `Negated` and is the same vector as the profit-share boundary case, the profit-share flip gives `Holds`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, how the Gesellschaft's claim is quantified, who may enforce it under Abs. 2, or the limitation period under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
