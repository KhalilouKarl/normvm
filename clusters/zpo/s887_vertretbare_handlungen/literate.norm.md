# ZPO § 887 — Vertretbare Handlungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 887, 1059139, 1059879, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Erfüllt der Schuldner die Verpflichtung nicht, eine Handlung vorzunehmen, deren Vornahme durch einen Dritten erfolgen kann, so ist der Gläubiger von dem Prozessgericht des ersten Rechtszuges auf Antrag zu ermächtigen, auf Kosten des Schuldners die Handlung vornehmen zu lassen.</P><P>(2) Der Gläubiger kann zugleich beantragen, den Schuldner zur Vorauszahlung der Kosten zu verurteilen, die durch die Vornahme der Handlung entstehen werden, unbeschadet des Rechts auf eine Nachforderung, wenn die Vornahme der Handlung einen größeren Kostenaufwand verursacht.</P><P>(3) Auf die Zwangsvollstreckung zur Erwirkung der Herausgabe oder Leistung von Sachen sind die vorstehenden Vorschriften nicht anzuwenden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 887 Abs. 1 Satz 1** (Vornahme einer Handlung durch den Gläubiger auf Kosten des Schuldners, nach Ermächtigung durch das Prozessgericht des ersten Rechtszuges). Abs. 1 Satz 1 carries the conditions of the rule (`Erfüllt der Schuldner die Verpflichtung nicht, eine Handlung vorzunehmen, deren Vornahme durch einen Dritten erfolgen kann, so ist der Gläubiger ... auf Antrag zu ermächtigen`). The consequence (`ist ... zu ermächtigen`, `auf Kosten des Schuldners ... vornehmen zu lassen`) is not an input element.

Out of scope: Abs. 2 (advance payment of costs, `Vorauszahlung der Kosten`), and Abs. 3 (exclusion of enforcement for the surrender or delivery of things). Abs. 1 Satz 1 names the competent court only; the court's competence is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `obligation_to_act_not_fulfilled` (trigger) | BOOL | `Erfüllt der Schuldner die Verpflichtung nicht, eine Handlung vorzunehmen` | `obligationToActNotFulfilled` |
| `act_performable_by_third` | BOOL | `deren Vornahme durch einen Dritten erfolgen kann` | `actPerformableByThird` |
| `authorization_applied_for` | BOOL | `auf Antrag` | `authorizationAppliedFor` |

No element is an integer: Abs. 1 Satz 1 states no amount, period or count. The word `Kosten` appears only in the consequence and is therefore not modelled.

## Verdict rule

- **`Holds`:** the trigger holds, `act_performable_by_third` holds and `authorization_applied_for` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two further conditions fails.
- **`Silent`:** the trigger fails. The debtor has fulfilled the obligation, so Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS887`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with all conditions met, `Holds`, versus the same case without an application for authorization, `Negated`. Only `authorization_applied_for` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/glaeubiger.json` (Gläubiger) and `seats/schuldner.json` (Schuldner). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (no application), `Negated` (act not performable by a third party), `Negated` (two failures), `Silent` (obligation fulfilled, with the other two conditions true), and `Silent` (all false). The isolated flips of the `Holds` vector are covered: the trigger flip gives `Silent`, the two further flips give `Negated`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the non-performance is established, the competence of the court, the amount of the advance payment under Abs. 2, or the exclusion under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
