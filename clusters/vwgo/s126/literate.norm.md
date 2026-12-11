# VwGO § 126 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 126, 177035, 177930, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Die Berufung kann bis zur Rechtskraft des Urteils zurückgenommen werden. Die Zurücknahme nach Stellung der Anträge in der mündlichen Verhandlung setzt die Einwilligung des Beklagten und, wenn ein Vertreter des öffentlichen Interesses an der mündlichen Verhandlung teilgenommen hat, auch seine Einwilligung voraus.</P><P>(2) Die Berufung gilt als zurückgenommen, wenn der Berufungskläger das Verfahren trotz Aufforderung des Gerichts länger als drei Monate nicht betreibt. Absatz 1 Satz 2 gilt entsprechend. Der Berufungskläger ist in der Aufforderung auf die sich aus Satz 1 und § 155 Abs. 2 ergebenden Rechtsfolgen hinzuweisen. Das Gericht stellt durch Beschluß fest, daß die Berufung als zurückgenommen gilt.</P><P>(3) Die Zurücknahme bewirkt den Verlust des eingelegten Rechtsmittels. Das Gericht entscheidet durch Beschluß über die Kostenfolge.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 126 Abs. 2 Satz 1** (Berufung gilt als zurückgenommen, wenn der Berufungskläger das Verfahren trotz Aufforderung des Gerichts länger als drei Monate nicht betreibt). The consequence (`gilt als zurückgenommen`) is not an input element.

Out of scope: Abs. 1 (Zurücknahme der Berufung bis zur Rechtskraft, Einwilligungserfordernisse), Abs. 2 Satz 2 (Verweis auf Abs. 1 Satz 2), Abs. 2 Satz 3 (Hinweispflicht in der Aufforderung), Abs. 2 Satz 4 (Feststellung durch Beschluß), and Abs. 3 (Verlust des Rechtsmittels, Kostenentscheidung). The reference to § 155 Abs. 2 is a cross-reference and is not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `court_request_issued` (trigger) | BOOL | `trotz Aufforderung des Gerichts` | `courtRequestIssued` |
| `appellant_not_pursuing` | BOOL | `der Berufungskläger das Verfahren … nicht betreibt` | `appellantNotPursuing` |
| `not_pursued_beyond_three_months` | BOOL | `länger als drei Monate` | `notPursuedBeyondThreeMonths` |

The duration is a period stated in months, so it is modelled as a BOOL (`innerhalb`/`länger als` the period) and not as an integer. No amount, day count or rate is used.

## Verdict rule

- **`Holds`:** the trigger holds, the appellant does not pursue the proceedings, and this has lasted longer than three months (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but at least one of the two conditions fails.
- **`Silent`:** the trigger fails. No court request was issued, so Abs. 2 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS126`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same request and non-pursuit, with the three-month condition met, `Holds`, versus the same facts with the three-month condition not met, `Negated`. Only `notPursuedBeyondThreeMonths` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_request`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/berufungsklaeger.json` (Berufungskläger) and `seats/berufungsbeklagter.json` (Berufungsbeklagter). `tests/mirror_cases.json` holds seven cases with distinct input vectors: `Holds`, `Negated` (multiple failures), `Silent` (no request), a trigger-absent case, and isolated flips of each element from the `Holds` vector (trigger flip gives `Silent`, the other two give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts. It does not model how the period is calculated, how the court request is served, or the procedural consequences of a finding under Abs. 2 Satz 4 or Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
