# StBerG § 46 — Rücknahme und Widerruf der Bestellung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stberg, § 46, 173646, 177129, 90fca87d08696e54c5b5b39f6dc961b890220f051ace6f66d314d3c91e266d37) -->
```xml-slice
<Content><P>(1) Die Bestellung ist mit Wirkung für die Zukunft zurückzunehmen, wenn Tatsachen nachträglich bekannt werden, bei deren Kenntnis die Bestellung hätte versagt werden müssen. Von der Rücknahme der Bestellung kann abgesehen werden, wenn die Gründe, aus denen die Bestellung hätte versagt werden müssen, nicht mehr bestehen.</P><P>(2) Die Bestellung ist zu widerrufen, wenn der Steuerberater oder Steuerbevollmächtigte <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">eine gewerbliche Tätigkeit oder eine Tätigkeit als Arbeitnehmer ausübt, die mit seinem Beruf nicht vereinbar ist (§ 57 Abs. 4);</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">infolge strafgerichtlicher Verurteilung die Fähigkeit zur Bekleidung öffentlicher Ämter verloren hat;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">nicht die vorgeschriebene Haftpflichtversicherung gegen die Haftpflichtgefahren aus seiner Berufstätigkeit unterhält;</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">in Vermögensverfall geraten ist, es sei denn, daß dadurch die Interessen der Auftraggeber nicht gefährdet sind; ein Vermögensverfall wird vermutet, wenn ein Insolvenzverfahren über das Vermögen des Steuerberaters oder Steuerbevollmächtigten eröffnet oder der Steuerberater oder Steuerbevollmächtigte in das Schuldnerverzeichnis (§ 882b der Zivilprozessordnung) eingetragen ist;</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">seine berufliche Niederlassung in das Ausland verlegt, ohne daß ein Zustellungsbevollmächtigter mit Wohnsitz im Inland benannt worden ist. Name und Anschrift sowie jede Änderung der Person oder der Anschrift des Zustellungsbevollmächtigten sind der zuständigen Steuerberaterkammer unverzüglich mitzuteilen. Der Steuerberater oder Steuerbevollmächtigte bleibt Mitglied der Steuerberaterkammer, der er bisher angehört hat;</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">eine berufliche Niederlassung nicht unterhält oder</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">aus gesundheitlichen Gründen nicht nur vorübergehend unfähig ist, seinen Beruf ordnungsgemäß auszuüben.</LA></DD></DL></P><P>(3) In Verfahren wegen des Widerrufs der Bestellung nach Absatz 2 Nr. 7 ist § 40 Abs. 4 entsprechend anzuwenden. Wird das Gutachten ohne zureichenden Grund nicht innerhalb der von der zuständigen Steuerberaterkammer gesetzten Frist vorgelegt, so wird vermutet, dass der Steuerberater oder Steuerbevollmächtigte aus einem Grund des Absatzes 2 Nr. 7, der durch das Gutachten geklärt werden soll, nicht nur vorübergehend unfähig ist, seinen Beruf ordnungsgemäß auszuüben.</P><P>(4) Die Bestellung als Steuerberater und als Steuerbevollmächtigter wird durch die Steuerberaterkammer zurückgenommen oder widerrufen. Die örtliche Zuständigkeit richtet sich nach der beruflichen Niederlassung, in den Fällen des Absatzes 2 Nr. 6 nach der beabsichtigten beruflichen Niederlassung gemäß § 40 Abs. 1 Satz 2. § 40 Abs. 1 Satz 3 gilt entsprechend. Bei beruflicher Niederlassung im Ausland richtet sich die örtliche Zuständigkeit nach der letzten beruflichen Niederlassung im Geltungsbereich dieses Gesetzes; ist eine solche nicht vorhanden, so ist die Steuerberaterkammer zuständig, in deren Bezirk der Steuerberater oder Steuerbevollmächtigte bestellt wurde. Vor der Rücknahme oder dem Widerruf ist der Betroffene zu hören.</P><P>(5) (weggefallen)</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 46 Abs. 1** (Rücknahme der Bestellung mit Wirkung für die Zukunft). Satz 1 carries the rule (`Die Bestellung ist mit Wirkung für die Zukunft zurückzunehmen, wenn Tatsachen nachträglich bekannt werden, bei deren Kenntnis die Bestellung hätte versagt werden müssen.`). Satz 2 (`Von der Rücknahme der Bestellung kann abgesehen werden, wenn die Gründe, aus denen die Bestellung hätte versagt werden müssen, nicht mehr bestehen.`) is modelled as one Boolean condition that removes the mandatory consequence.

Out of scope: Abs. 2 (Widerruf grounds Nr. 1 to 7), Abs. 3 (procedure for Nr. 7), Abs. 4 (competent chamber, hearing). The grounds of Abs. 2 are not modelled and the official text of § 57 Abs. 4 and § 40 is not quoted.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `later_known_facts` (trigger) | BOOL | `wenn Tatsachen nachträglich bekannt werden` | `laterKnownFacts` |
| `would_have_barred_appointment` | BOOL | `bei deren Kenntnis die Bestellung hätte versagt werden müssen` | `wouldHaveBarredAppointment` |
| `barring_grounds_no_longer_exist` | BOOL | `wenn die Gründe, aus denen die Bestellung hätte versagt werden müssen, nicht mehr bestehen` (Satz 2) | `barringGroundsNoLongerExist` |

No element is an integer: the slice states no period, amount or count for this subsection. The consequence (`zurückzunehmen`, `kann abgesehen werden`) is not an input element. `Holds` means that the mandatory withdrawal applies.

## Verdict rule

- **`Holds`:** `later_known_facts` holds, `would_have_barred_appointment` holds and `barring_grounds_no_longer_exist` does not hold (`holds` = `all` of the two positive elements and `not` of the third).
- **`Negated`:** the trigger holds but the counterfactual fails, or the barring grounds no longer exist. In the second case Satz 2 makes withdrawal discretionary (`kann abgesehen werden`); this cluster maps that discretionary case to `Negated`, which records that the mandatory consequence does not apply. This is a modelling choice and is listed under uncertainties below.
- **`Silent`:** the trigger fails. No facts become known afterwards, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.StbergS46`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsHolds` (`Holds`) versus `factsGroundsGone` (`Negated`), where the only difference is `barringGroundsNoLongerExist`, which is false in the first and true in the second.
- `holds_requires_all_elements`: `Holds` forces the trigger, the counterfactual and the absence of the no-longer-existing grounds.
- `silent_requires_no_later_facts`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/steuerberaterkammer.json` (the competent Steuerberaterkammer) and `seats/steuerberater.json` (the affected Steuerberater or Steuerbevollmächtigter). `tests/mirror_cases.json` holds seven cases: `Holds`, `Silent` (trigger flip, and all facts absent), `Negated` (refusal-counterfactual flip, grounds-gone flip, and multiple failures) and one case with the trigger absent while the grounds are gone.

## Uncertainties

- The three conditions are read from one sentence of Abs. 1. The first condition (later-known facts) and the second (the counterfactual on those facts) are kept as separate Boolean inputs because they are checked separately in practice; this split is a modelling choice.
- Satz 2 is discretionary. Mapping its use to `Negated` is a simplification of the verdict labels.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, the grounds of Abs. 2, the procedure, or the chamber's discretion.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
