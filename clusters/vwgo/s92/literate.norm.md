# VwGO § 92 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 92, 136454, 137660, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Der Kläger kann bis zur Rechtskraft des Urteils seine Klage zurücknehmen. Die Zurücknahme nach Stellung der Anträge in der mündlichen Verhandlung setzt die Einwilligung des Beklagten und, wenn ein Vertreter des öffentlichen Interesses an der mündlichen Verhandlung teilgenommen hat, auch seine Einwilligung voraus. Die Einwilligung gilt als erteilt, wenn der Klagerücknahme nicht innerhalb von zwei Wochen seit Zustellung des die Rücknahme enthaltenden Schriftsatzes widersprochen wird; das Gericht hat auf diese Folge hinzuweisen.</P><P>(2) Die Klage gilt als zurückgenommen, wenn der Kläger das Verfahren trotz Aufforderung des Gerichts länger als zwei Monate nicht betreibt. Absatz 1 Satz 2 und 3 gilt entsprechend. Der Kläger ist in der Aufforderung auf die sich aus Satz 1 und § 155 Abs. 2 ergebenden Rechtsfolgen hinzuweisen. Das Gericht stellt durch Beschluß fest, daß die Klage als zurückgenommen gilt.</P><P>(3) Ist die Klage zurückgenommen oder gilt sie als zurückgenommen, so stellt das Gericht das Verfahren durch Beschluß ein und spricht die sich nach diesem Gesetz ergebenden Rechtsfolgen der Zurücknahme aus. Der Beschluß ist unanfechtbar.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 92 Abs. 2 Satz 1** (Klage gilt als zurückgenommen, wenn der Kläger das Verfahren trotz Aufforderung des Gerichts länger als zwei Monate nicht betreibt). Abs. 1 (Klagerücknahme), the Einwilligungsregeln of Abs. 1 Satz 2 and 3, the cross-reference in Abs. 2 Satz 2, the Hinweispflicht in Abs. 2 Satz 3 and the Beschluss in Abs. 2 Satz 4 are out of scope. Abs. 3 (Einstellung durch Beschluss and Unanfechtbarkeit) is also out of scope. The reference `§ 155 Abs. 2` in Abs. 2 Satz 3 is a cross-reference and is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `court_request_issued` (trigger) | BOOL | `trotz Aufforderung des Gerichts` | `courtRequestIssued` |
| `proceedings_not_pursued` | BOOL | `der Kläger das Verfahren ... nicht betreibt` | `proceedingsNotPursued` |
| `longer_than_two_months` | BOOL | `länger als zwei Monate` | `longerThanTwoMonths` |

No element is an integer. The period is stated in months, and the protocol treats a period in months as a BOOL element (`länger als zwei Monate`), so no ENUM or DAYS kind is used. The consequence (`gilt als zurückgenommen`) is not an input element. `Holds` means that the consequence of Abs. 2 Satz 1 applies to the facts given.

## Verdict rule

- **`Holds`:** the trigger holds, `proceedings_not_pursued` holds and `longer_than_two_months` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the non-pursuit or its duration is not established. Example: `Negated` when the plaintiff pursues the proceedings after the request (`factsMultiFail`).
- **`Silent`:** the trigger fails. No court request was issued, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS92`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same case with the request and the non-pursuit present, `Holds` when the duration is longer than two months, versus `Negated` when it is not. Only `longer_than_two_months` differs.
- `holds_requires_all_elements`: `Holds` forces every condition of Abs. 2 Satz 1.
- `silent_requires_no_request`: `Silent` is reached only when no court request was issued.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). `tests/mirror_cases.json` holds seven cases: `Holds` (all conditions), one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`), `Negated` with the non-pursuit absent, `Silent` with all inputs false, and `Silent` with only the duration condition true.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts. It does not model how the non-pursuit or the duration is established, the content of the court's request, or the procedural consequences of the Beschluss under Abs. 2 Satz 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
