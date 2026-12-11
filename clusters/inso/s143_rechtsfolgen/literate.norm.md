# InsO § 143 — Rechtsfolgen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(inso, § 143, 200570, 202082, 0d9d8900a42f7a597979a82f32652bf8ffb6f2c5c52ad03c0f3c75ac8582e9e7) -->
```xml-slice
<Content><P>(1) Was durch die anfechtbare Handlung aus dem Vermögen des Schuldners veräußert, weggegeben oder aufgegeben ist, muß zur Insolvenzmasse zurückgewährt werden. Die Vorschriften über die Rechtsfolgen einer ungerechtfertigten Bereicherung, bei der dem Empfänger der Mangel des rechtlichen Grundes bekannt ist, gelten entsprechend. Eine Geldschuld ist nur zu verzinsen, wenn die Voraussetzungen des Schuldnerverzugs oder des § 291 des Bürgerlichen Gesetzbuchs vorliegen; ein darüber hinausgehender Anspruch auf Herausgabe von Nutzungen eines erlangten Geldbetrags ist ausgeschlossen.</P><P>(2) Der Empfänger einer unentgeltlichen Leistung hat diese nur zurückzugewähren, soweit er durch sie bereichert ist. Dies gilt nicht, sobald er weiß oder den Umständen nach wissen muß, daß die unentgeltliche Leistung die Gläubiger benachteiligt.</P><P>(3) Im Fall der Anfechtung nach § 135 Abs. 2 hat der Gesellschafter, der die Sicherheit bestellt hatte oder als Bürge haftete, die dem Dritten gewährte Leistung zur Insolvenzmasse zu erstatten. Die Verpflichtung besteht nur bis zur Höhe des Betrags, mit dem der Gesellschafter als Bürge haftete oder der dem Wert der von ihm bestellten Sicherheit im Zeitpunkt der Rückgewähr des Darlehens oder der Leistung auf die gleichgestellte Forderung entspricht. Der Gesellschafter wird von der Verpflichtung frei, wenn er die Gegenstände, die dem Gläubiger als Sicherheit gedient hatten, der Insolvenzmasse zur Verfügung stellt.</P></Content>
```

## Modelled subsection and scope

Modelled: **Abs. 2** (Rückgewähr bei unentgeltlicher Leistung), Satz 1 and Satz 2. Out of scope: Abs. 1 (anfechtbare Handlung, Vermögensveräußerung), Abs. 1 Satz 3 (Zinsen und Nutzungen), and Abs. 3 (Gesellschafter, § 135 Abs. 2). The "soweit" limit of Satz 1 is modelled only as the Boolean element `recipient_enriched`; the slice states no amount, so no numeric element is used.

## Tatbestand → elements

| Element id | Statutory words (Abs. 2) | Kind | Role |
|---|---|---|---|
| `gratuitous_performance` | „Der Empfänger einer unentgeltlichen Leistung“ (Satz 1) | BOOL | trigger; false gives Silent |
| `recipient_enriched` | „soweit er durch sie bereichert ist“ (Satz 1) | BOOL | required by `holds` |
| `recipient_knew_or_should_know` | „Dies gilt nicht, sobald er weiß oder den Umständen nach wissen muß, daß die unentgeltliche Leistung die Gläubiger benachteiligt“ (Satz 2) | BOOL | exception; `holds` requires its negation |

## Verdict rule

- `Silent`: `gratuitous_performance` is false. Abs. 2 is not engaged.
- `Holds`: `gratuitous_performance` and `recipient_enriched` are true, and `recipient_knew_or_should_know` is false. The return obligation of Satz 1 applies.
- `Negated`: `gratuitous_performance` is true but `recipient_enriched` is false, or the Satz 2 exception applies.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by evaluation).
- `not_enriched_witness`: a second Negated witness through the enrichment element.
- `boundary_witness`: flipping only the knowledge element `recipient_knew_or_should_know` turns Holds into Negated, all other elements fixed.
- `holds_requires_all_elements` and `silent_requires_no_gratuitous` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Tests and seats

`tests/mirror_cases.json` holds six fixtures, including one isolated flip per element from the Holds vector (trigger, enrichment, knowledge). `seats/insolvenzverwalter.json` and `seats/empfaenger.json` map the same three core fields. The knowledge seat questions cover both statutory alternatives, „weiß“ and „den Umständen nach wissen muß“.

## Scope and open points

- The Satz 1 limit "soweit er bereichert ist" is a condition here, not an amount. How much is returned is not decided by this model.
- The terms "unentgeltlich", "bereichert" and "Gläubiger benachteiligt" are not defined in this slice and are taken as Boolean facts.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
