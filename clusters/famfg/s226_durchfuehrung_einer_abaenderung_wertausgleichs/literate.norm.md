# FamFG § 226 — Durchführung einer Abänderung des Wertausgleichs bei der Scheidung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 226, 397146, 398288, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Antragsberechtigt sind die Ehegatten, ihre Hinterbliebenen und die von der Abänderung betroffenen Versorgungsträger.</P><P>(2) Der Antrag ist frühestens zwölf Monate vor dem Zeitpunkt zulässig, ab dem ein Ehegatte voraussichtlich eine laufende Versorgung aus dem abzuändernden Anrecht bezieht oder dies auf Grund der Abänderung zu erwarten ist.</P><P>(3) § 27 des Versorgungsausgleichsgesetzes gilt entsprechend.</P><P>(4) Die Abänderung wirkt ab dem ersten Tag des Monats, der auf den Monat der Antragstellung folgt.</P><P>(5) Stirbt der Ehegatte, der den Abänderungsantrag gestellt hat, vor Rechtskraft der Endentscheidung, hat das Gericht die übrigen antragsberechtigten Beteiligten darauf hinzuweisen, dass das Verfahren nur fortgesetzt wird, wenn ein antragsberechtigter Beteiligter innerhalb einer Frist von einem Monat dies durch Erklärung gegenüber dem Gericht verlangt. Verlangt kein antragsberechtigter Beteiligter innerhalb der Frist die Fortsetzung des Verfahrens, gilt dieses als in der Hauptsache erledigt. Stirbt der andere Ehegatte, wird das Verfahren gegen dessen Erben fortgesetzt.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 226 Abs. 5** (Verfahren nach dem Tod des Ehegatten, der den Abänderungsantrag gestellt hat). Sentence 1 carries the trigger (`Stirbt der Ehegatte, der den Abänderungsantrag gestellt hat, vor Rechtskraft der Endentscheidung`). Sentence 2 carries the continuation rule (`das Verfahren nur fortgesetzt wird, wenn ein antragsberechtigter Beteiligter innerhalb einer Frist von einem Monat dies durch Erklärung gegenüber dem Gericht verlangt`) and its consequence (`gilt dieses als in der Hauptsache erledigt`), which is the `Holds` verdict and not an input.

Out of scope: Abs. 1 (who may apply; a definition list), Abs. 2 (earliest admissible filing date), Abs. 3 (cross-reference to § 27 VersAusglG), Abs. 4 (effective date of the amendment). Also out of scope: the last sentence of Abs. 5 (`Stirbt der andere Ehegatte, wird das Verfahren gegen dessen Erben fortgesetzt.`), a separate case with a different trigger.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `applicant_spouse_died_before_final` (trigger) | BOOL | `Stirbt der Ehegatte, der den Abänderungsantrag gestellt hat, vor Rechtskraft der Endentscheidung` (Satz 1) | `applicantSpouseDiedBeforeFinal` |
| `continuation_demanded` | BOOL | `ein antragsberechtigter Beteiligter ... dies durch Erklärung gegenüber dem Gericht verlangt` (Satz 2) | `continuationDemanded` |
| `demand_within_one_month` | BOOL | `innerhalb einer Frist von einem Monat` (Satz 2) | `demandWithinOneMonth` |

No element is an integer: the period is stated in months, so it is modelled as the Boolean `demand_within_one_month` (`innerhalb der Frist`). The consequence (`gilt dieses als in der Hauptsache erledigt`) is not an input element. `Holds` means that the proceeding is deemed settled.

## Verdict rule

- **`Holds`:** the trigger holds and it is not the case that `continuation_demanded` and `demand_within_one_month` both hold (`holds` = `not` of `all` of the two demand elements). Proceeding is deemed settled in the main matter.
- **`Negated`:** the trigger holds and a continuation demand by an entitled party is made within the one-month period. The proceeding continues.
- **`Silent`:** the trigger fails. The applicant spouse did not die before the final decision, so Abs. 5 is not engaged.

Because `Holds` is defined as the consequence applying, the Negated vector is the reference point for the isolated boundary cases. Flipping the trigger from it gives `Silent`. Flipping either demand element from it gives `Holds`, because the continuation rule requires both demand elements together.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS226`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same proceeding with a timely continuation demand, `Negated`, versus the same proceeding with the demand outside the one-month period, `Holds`. Only `demand_within_one_month` differs.
- `holds_requires_no_timely_demand`: `Holds` forces the trigger and the absence of a timely continuation demand.
- `silent_requires_no_death`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/fortsetzungsbegehrender.json` (Fortsetzungsbegehrender Beteiligter) and `seats/gegenbeteiligter.json` (Gegenbeteiligter). The continuation questions in both seats name every entitled party listed in Abs. 1 (Ehegatten, Hinterbliebene, betroffene Versorgungsträger). `tests/mirror_cases.json` holds eight cases, one for each Boolean vector: `Negated` (timely demand), `Holds` (no demand; late demand; demand without timeliness element), and `Silent` (trigger absent, with each demand pattern). The isolated boundary cases are the trigger flip (`Silent`) and the two demand flips (`Holds`) from the Negated vector.

## Scope and limits

The verdict only states whether the conditions of Abs. 5 Satz 1 and 2 are met in the input facts. It does not model how the facts are established, whether a party is entitled under Abs. 1, the notice duty of the court, the earliest filing date under Abs. 2, or the effective date under Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
